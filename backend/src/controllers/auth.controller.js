import { prisma } from '../lib/prisma.js';
import { hashPassword, comparePassword } from '../utils/hash.js';
import { generateToken, generateRefreshToken } from '../utils/jwt.js';
import { asyncController } from '../utils/asyncController.js';
import { ApiError } from '../utils/apiError.js';
import {
    registerSchema,
    loginSchema,
    forgotPasswordSchema,
    resetPasswordSchema,
    verifyOtpSchema,
    resendOtpSchema
} from '../validators/auth.validator.js';
import { sendPasswordResetEmail, sendVerificationEmail, sendOtpEmail } from '../utils/email.js';
import { createSecureToken, getExpiryDate, hashToken } from '../utils/tokens.js';
import { z } from 'zod';
import logger from '../utils/logger.js';
import { OAuth2Client } from 'google-auth-library';
import {
    generateOtp,
    hashOtp,
    storeOtp,
    verifyStoredOtp,
    canResendOtp,
    resendOtp,
    completeRegistration
} from '../utils/otp.js';

const publicUserFields = (user) => ({
    id: user.id,
    username: user.username,
    email: user.email,
    role: user.role,
    avatarUrl: user.avatar_url,
    isEmailVerified: user.is_email_verified,
    createdAt: user.created_at,
    genrePreferences: user.genrePreferences || []
});

const validationErrors = (error) => error.issues || error.errors || [];

const buildUrl = (path, token) => {
    const baseUrl = process.env.CLIENT_URL || process.env.API_URL || `http://localhost:${process.env.PORT || 3000}`;
    return `${baseUrl.replace(/\/$/, '')}${path}?token=${token}`;
};

const publicUserSelect = {
    id: true,
    username: true,
    email: true,
    role: true,
    avatar_url: true,
    is_email_verified: true,
    created_at: true,
    genrePreferences: true
};

const systemListsForUser = (userId) => ({
    data: [
        { userId, name: 'Watchlist', isSystem: true, systemType: 'watchlist' },
        { userId, name: 'Liked Movies', isSystem: true, systemType: 'liked' },
        { userId, name: 'Watched', isSystem: true, systemType: 'watched' }
    ],
    skipDuplicates: true
});

const findExistingAuthIdentity = (username, email) => prisma.user.findFirst({
    where: {
        OR: [
            { email },
            { username }
        ]
    },
    select: {
        id: true,
        email: true,
        username: true
    }
});

const handleExistingAuthIdentity = (res, existingUser, { username, email }) => {
    if (!existingUser) {
        return false;
    }

    const message = existingUser.email === email
        ? 'User with this email already exists'
        : `Username "${username}" is already taken`;

    res.status(409).json({ message });
    return true;
};

const issueAuthResponse = (res, status, message, user) => {
    const token = generateToken(user);
    const refreshToken = generateRefreshToken(user);

    return res.status(status).json({
        message,
        user: publicUserFields(user),
        token,
        refreshToken
    });
};

export const registerUser = asyncController(async (req, res) => {
    let validatedData;
    try {
        validatedData = registerSchema.parse(req.body);
    } catch (error) {
        if (error instanceof z.ZodError) {
            return res.status(400).json({
                message: 'Validation error',
                errors: validationErrors(error)
            });
        }
        throw error;
    }
    const { username, email, password } = validatedData;

    const existingUser = await findExistingAuthIdentity(username, email);

    if (handleExistingAuthIdentity(res, existingUser, { username, email })) {
        return;
    }

    const passwordHash = await hashPassword(password);
    const otp = generateOtp();

    await storeOtp(email, username, passwordHash, otp);

    const emailResult = await sendOtpEmail(email, username, otp);
    if (emailResult.skipped) {
        logger.info(`[DEV MODE] OTP for ${email}: ${otp}`);
    }

    return res.status(200).json({
        message: 'Verification code sent to your email',
        email,
        requiresVerification: true
    });
});

export const verifyOtp = asyncController(async (req, res) => {
    let email, otp;
    try {
        ({ email, otp } = verifyOtpSchema.parse(req.body));
    } catch (error) {
        if (error instanceof z.ZodError) {
            return res.status(400).json({
                message: 'Validation error',
                errors: validationErrors(error)
            });
        }
        throw error;
    }

    const result = await verifyStoredOtp(email, otp);

    if (!result.success) {
        return res.status(400).json({ message: result.message });
    }

    const { success, user, message: createMessage } = await completeRegistration(email);

    if (!success || !user) {
        throw new Error(createMessage || 'Failed to create account');
    }

    const token = generateToken(user);
    const refreshToken = generateRefreshToken(user);

    return res.status(201).json({
        message: 'Email verified successfully. Account created.',
        user: publicUserFields(user),
        token,
        refreshToken
    });
});

export const resendOtpCode = asyncController(async (req, res) => {
    let email;
    try {
        ({ email } = resendOtpSchema.parse(req.body));
    } catch (error) {
        if (error instanceof z.ZodError) {
            return res.status(400).json({
                message: 'Validation error',
                errors: validationErrors(error)
            });
        }
        throw error;
    }

    const result = await resendOtp(email);

    if (!result.success) {
        return res.status(400).json({ message: result.message });
    }

    const emailResult = await sendOtpEmail(result.email, result.username, result.otp);
    if (emailResult.skipped) {
        logger.info(`[DEV MODE] OTP for ${result.email}: ${result.otp}`);
    }

    return res.status(200).json({
        message: 'Verification code resent to your email'
    });
});

export const registerSuperAdmin = asyncController(async (req, res) => {
    if (req.user.role !== 'super_admin') {
        return res.status(403).json({
            message: 'Only super admin can create new super admin accounts'
        });
    }

    let validatedData;
    try {
        validatedData = registerSchema.parse(req.body);
    } catch (error) {
        if (error instanceof z.ZodError) {
            return res.status(400).json({
                message: 'Validation error',
                errors: validationErrors(error)
            });
        }
        throw error;
    }
    const { username, email, password } = validatedData;

    const existingUser = await findExistingAuthIdentity(username, email);

    if (handleExistingAuthIdentity(res, existingUser, { username, email })) {
        return;
    }

    const passwordHash = await hashPassword(password);

    const newUser = await prisma.$transaction(async (tx) => {
        const user = await tx.user.create({
            data: {
                username,
                email,
                password: passwordHash,
                role: 'super_admin',
                is_email_verified: true,
                roleAuditLogs: {
                    create: {
                        changed_by: req.user.id,
                        old_role: null,
                        new_role: 'super_admin'
                    }
                }
            },
            select: publicUserSelect
        });

        await tx.list.createMany(systemListsForUser(user.id));

        return user;
    });

    res.status(201).json({
        message: 'Super admin created successfully',
        user: publicUserFields(newUser)
    });
});

export const loginUser = asyncController(async (req, res) => {
    let validatedData;
    try {
        validatedData = loginSchema.parse(req.body);
    } catch (error) {
        if (error instanceof z.ZodError) {
            return res.status(400).json({
                message: 'Validation error',
                errors: validationErrors(error)
            });
        }
        throw error;
    }
    const { email, password } = validatedData;

    const user = await prisma.user.findFirst({
        where: {
            email,
            is_active: true
        }
    });

    if (!user || !user.password) {
        return res.status(401).json({
            message: 'Invalid email or password'
        });
    }

    const isMatch = await comparePassword(password, user.password);

    if (!isMatch) {
        return res.status(401).json({
            message: 'Invalid email or password'
        });
    }

    if (!user.is_email_verified) {
        const pendingOtp = await prisma.emailOtp.findFirst({
            where: { email }
        });

        if (pendingOtp) {
            return res.status(403).json({
                message: 'Please verify your email before logging in',
                requiresVerification: true,
                email
            });
        }

        const otp = generateOtp();
        await storeOtp(email, user.username, user.password, otp);

        const emailResult = await sendOtpEmail(email, user.username, otp);
        if (emailResult.skipped) {
            logger.info(`[DEV MODE] OTP for ${email}: ${otp}`);
        }

        return res.status(403).json({
            message: 'Please verify your email before logging in. A new code has been sent.',
            requiresVerification: true,
            email
        });
    }

    await prisma.user.update({
        where: { id: user.id },
        data: { last_login_at: new Date() }
    });

    return issueAuthResponse(res, 200, 'Login successful', user);
});

export const forgotPassword = asyncController(async (req, res) => {
    let email;
    try {
        ({ email } = forgotPasswordSchema.parse(req.body));
    } catch (error) {
        if (error instanceof z.ZodError) {
            return res.status(400).json({
                message: 'Validation error',
                errors: validationErrors(error)
            });
        }
        throw error;
    }
    const user = await prisma.user.findUnique({
        where: { email },
        select: { id: true }
    });

    if (user) {
        const resetToken = createSecureToken();
        await prisma.user.update({
            where: { email },
            data: {
                reset_password_token: hashToken(resetToken),
                reset_password_expires: getExpiryDate(15)
            }
        });

        await sendPasswordResetEmail(email, buildUrl('/reset-password', resetToken));
    }

    res.status(200).json({
        message: 'If an account exists for that email, a reset link has been sent.'
    });
});

export const resetPassword = asyncController(async (req, res) => {
    let token, password;
    try {
        ({ token, password } = resetPasswordSchema.parse(req.body));
    } catch (error) {
        if (error instanceof z.ZodError) {
            return res.status(400).json({
                message: 'Validation error',
                errors: validationErrors(error)
            });
        }
        throw error;
    }
    const tokenHash = hashToken(token);

    const user = await prisma.user.findFirst({
        where: {
            reset_password_token: tokenHash,
            reset_password_expires: {
                gt: new Date()
            }
        },
        select: { id: true }
    });

    if (!user) {
        return res.status(400).json({ message: 'Invalid or expired reset token' });
    }

    await prisma.user.update({
        where: { id: user.id },
        data: {
            password: await hashPassword(password),
            reset_password_token: null,
            reset_password_expires: null
        }
    });

    res.status(200).json({ message: 'Password reset successfully' });
});

export const verifyEmail = asyncController(async (req, res) => {
    const token = req.body.token || req.query.token;

    if (!token) {
        return res.status(400).json({ message: 'Verification token is required' });
    }

    const user = await prisma.user.findFirst({
        where: {
            email_verification_token: hashToken(token),
            email_verification_expires: {
                gt: new Date()
            }
        },
        select: { id: true }
    });

    if (!user) {
        return res.status(400).json({ message: 'Invalid or expired verification token' });
    }

    const result = await prisma.user.update({
        where: { id: user.id },
        data: {
            is_email_verified: true,
            email_verification_token: null,
            email_verification_expires: null
        },
        select: publicUserSelect
    });

    res.status(200).json({
        message: 'Email verified successfully',
        user: publicUserFields(result)
    });
});

export const handleOAuthCallback = asyncController((req, res) => {
    if (!req.user) {
        return res.status(401).json({ message: 'OAuth authentication failed' });
    }

    const token = generateToken(req.user);
    const refreshToken = generateRefreshToken(req.user);

    // Check if this is a mobile OAuth request (state contains redirect_uri)
    let redirectUri = null;
    try {
        const state = req.query.state;
        if (state) {
            const parsed = JSON.parse(state);
            if (parsed.redirect_uri) redirectUri = parsed.redirect_uri;
        }
    } catch (_) {}

    if (redirectUri) {
        // Mobile app — redirect to deep link scheme (only allow cine:// scheme)
        try {
            const url = new URL(redirectUri);
            if (url.protocol === 'cine:') {
                url.searchParams.set('token', token);
                url.searchParams.set('refreshToken', refreshToken);
                return res.redirect(url.toString());
            }
        } catch (_) {}
    }

    if (process.env.OAUTH_SUCCESS_REDIRECT_URL) {
        const redirectUrl = new URL(process.env.OAUTH_SUCCESS_REDIRECT_URL);
        redirectUrl.searchParams.set('token', token);
        redirectUrl.searchParams.set('refreshToken', refreshToken);
        return res.redirect(redirectUrl.toString());
    }

    return res.status(200).json({
        message: 'OAuth login successful',
        user: publicUserFields(req.user),
        token,
        refreshToken
    });
});

export const googleMobileLogin = asyncController(async (req, res) => {
    const { idToken } = req.body;
    if (!idToken) {
        return res.status(400).json({ message: 'Google ID token is required' });
    }

    const clientId = process.env.GOOGLE_CLIENT_ID;

    const client = new OAuth2Client(clientId);
    let ticket;
    try {
        ticket = await client.verifyIdToken({
            idToken,
            audience: clientId,
        });
    } catch (_) {
        throw new ApiError(401, 'Invalid Google token');
    }
    const payload = ticket.getPayload();

    const { sub: googleId, email, name, picture } = payload;

    let user = await prisma.user.findFirst({
        where: {
            OR: [
                { email },
                { AND: [{ auth_provider: 'google' }, { provider_id: googleId }] }
            ]
        }
    });

    if (user) {
        user = await prisma.user.update({
            where: { id: user.id },
            data: {
                auth_provider: 'google',
                provider_id: googleId,
                avatar_url: user.avatar_url || picture,
                is_email_verified: true,
                last_login_at: new Date()
            }
        });
    } else {
        let username = name?.replace(/\s+/g, '') || email.split('@')[0];
        const existing = await prisma.user.findFirst({ where: { username } });
        if (existing) {
            username = `${username}${Date.now().toString(36)}`;
        }

        user = await prisma.$transaction(async (tx) => {
            const newUser = await tx.user.create({
                data: {
                    username,
                    email,
                    auth_provider: 'google',
                    provider_id: googleId,
                    avatar_url: picture,
                    is_email_verified: true,
                    last_login_at: new Date()
                }
            });

            await tx.list.createMany({
                data: [
                    { userId: newUser.id, name: 'Watchlist', isSystem: true, systemType: 'watchlist' },
                    { userId: newUser.id, name: 'Liked Movies', isSystem: true, systemType: 'liked' },
                    { userId: newUser.id, name: 'Watched', isSystem: true, systemType: 'watched' }
                ],
                skipDuplicates: true
            });

            return newUser;
        });
    }

    const token = generateToken(user);
    const refreshToken = generateRefreshToken(user);

    return res.status(200).json({
        message: 'Google login successful',
        user: publicUserFields(user),
        token,
        refreshToken
    });
});
