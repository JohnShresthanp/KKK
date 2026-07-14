import crypto from 'crypto';
import { prisma } from '../lib/prisma.js';

const OTP_LENGTH = 6;
const OTP_EXPIRY_MINUTES = 5;
const MAX_ATTEMPTS = 5;
const RESEND_COOLDOWN_SECONDS = 60;

export const generateOtp = () => {
    const min = Math.pow(10, OTP_LENGTH - 1);
    const max = Math.pow(10, OTP_LENGTH) - 1;
    return crypto.randomInt(min, max + 1).toString();
};

export const hashOtp = (otp) => {
    return crypto.createHash('sha256').update(otp).digest('hex');
};

export const getOtpExpiry = () => {
    return new Date(Date.now() + OTP_EXPIRY_MINUTES * 60 * 1000);
};

export const storeOtp = async (email, username, passwordHash, otp) => {
    const existing = await prisma.emailOtp.findFirst({
        where: { email },
        select: { id: true }
    });

    if (existing) {
        await prisma.emailOtp.delete({ where: { id: existing.id } });
    }

    return prisma.emailOtp.create({
        data: {
            email,
            username,
            passwordHash,
            otpHash: hashOtp(otp),
            expiresAt: getOtpExpiry(),
            attempts: 0,
            maxAttempts: MAX_ATTEMPTS,
            lastSentAt: new Date()
        }
    });
};

export const verifyStoredOtp = async (email, otp) => {
    const record = await prisma.emailOtp.findFirst({
        where: { email }
    });

    if (!record) {
        return { success: false, message: 'No verification code found. Please register again.' };
    }

    if (record.expiresAt < new Date()) {
        await prisma.emailOtp.delete({ where: { id: record.id } });
        return { success: false, message: 'Verification code has expired. Please register again.' };
    }

    if (record.attempts >= record.maxAttempts) {
        await prisma.emailOtp.delete({ where: { id: record.id } });
        return { success: false, message: 'Too many failed attempts. Please register again.' };
    }

    if (record.otpHash !== hashOtp(otp)) {
        await prisma.emailOtp.update({
            where: { id: record.id },
            data: { attempts: { increment: 1 } }
        });

        const remaining = record.maxAttempts - record.attempts - 1;
        return {
            success: false,
            message: remaining > 0
                ? `Invalid code. ${remaining} attempt(s) remaining.`
                : 'Too many failed attempts. Please register again.'
        };
    }

    return { success: true, record };
};

export const canResendOtp = (lastSentAt) => {
    if (!lastSentAt) return true;
    const elapsed = (Date.now() - new Date(lastSentAt).getTime()) / 1000;
    return elapsed >= RESEND_COOLDOWN_SECONDS;
};

export const resendOtp = async (email) => {
    const existing = await prisma.emailOtp.findFirst({
        where: { email }
    });

    if (!existing) {
        return { success: false, message: 'No pending verification found. Please register again.' };
    }

    if (existing.expiresAt < new Date()) {
        await prisma.emailOtp.delete({ where: { id: existing.id } });
        return { success: false, message: 'Verification has expired. Please register again.' };
    }

    if (!canResendOtp(existing.lastSentAt)) {
        const waitSeconds = RESEND_COOLDOWN_SECONDS - Math.floor((Date.now() - new Date(existing.lastSentAt).getTime()) / 1000);
        return { success: false, message: `Please wait ${waitSeconds} seconds before requesting a new code.` };
    }

    const newOtp = generateOtp();

    await prisma.emailOtp.update({
        where: { id: existing.id },
        data: {
            otpHash: hashOtp(newOtp),
            expiresAt: getOtpExpiry(),
            attempts: 0,
            lastSentAt: new Date()
        }
    });

    return { success: true, otp: newOtp, email: existing.email, username: existing.username };
};

export const completeRegistration = async (email) => {
    const record = await prisma.emailOtp.findFirst({
        where: { email }
    });

    if (!record) {
        return { success: false, message: 'No pending verification found.' };
    }

    const newUser = await prisma.$transaction(async (tx) => {
        const user = await tx.user.create({
            data: {
                username: record.username,
                email: record.email,
                password: record.passwordHash,
                role: 'user',
                is_email_verified: true
            },
            select: {
                id: true,
                username: true,
                email: true,
                role: true,
                avatar_url: true,
                is_email_verified: true,
                created_at: true,
                genrePreferences: true
            }
        });

        await tx.list.createMany({
            data: [
                { userId: user.id, name: 'Watchlist', isSystem: true, systemType: 'watchlist' },
                { userId: user.id, name: 'Liked Movies', isSystem: true, systemType: 'liked' },
                { userId: user.id, name: 'Watched', isSystem: true, systemType: 'watched' }
            ],
            skipDuplicates: true
        });

        await tx.emailOtp.delete({ where: { id: record.id } });

        return user;
    });

    return { success: true, user: newUser };
};
