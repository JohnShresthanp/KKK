import express from 'express';
import { 
    registerUser, 
    registerSuperAdmin,
    loginUser,
    forgotPassword,
    resetPassword,
    verifyEmail,
    verifyOtp,
    resendOtpCode,
    handleOAuthCallback,
    googleMobileLogin
} from '../controllers/auth.controller.js';
import passport from '../config/passport.js';
import { verifyRefreshToken, generateToken, generateRefreshToken } from '../utils/jwt.js';
import { prisma } from '../lib/prisma.js';

import {
    getAllUsers,
    updateUserRole,
    deleteUser,
    getUsersByRole,
    getRoleAuditLog,
    getRoleStatistics
} from '../controllers/admin.controller.js';

import { authenticate } from '../middlewares/auth.middleware.js';
import { 
    isSuperAdmin, 
    isModeratorOrHigher
} from '../middlewares/role.middleware.js';
import { 
    registerRateLimiter,
    loginRateLimiter,
    verifyOtpRateLimiter,
    resendOtpRateLimiter,
    forgotPasswordRateLimiter,
    resetPasswordRateLimiter,
    authRateLimiter
} from '../middlewares/rateLimit.middleware.js';

const router = express.Router();

const requireOAuthConfig = (provider) => (req, res, next) => {
    const providerKey = provider.toUpperCase();

    if (!process.env[`${providerKey}_CLIENT_ID`] || !process.env[`${providerKey}_CLIENT_SECRET`]) {
        return res.status(503).json({
            message: `${provider} OAuth is not configured`
        });
    }

    next();
};

// ========== PUBLIC ROUTES ==========
router.post('/register', registerRateLimiter, registerUser);
router.post('/verify-otp', verifyOtpRateLimiter, verifyOtp);
router.post('/resend-otp', resendOtpRateLimiter, resendOtpCode);
router.post('/login', loginRateLimiter, loginUser);
router.post('/forgot-password', forgotPasswordRateLimiter, forgotPassword);
router.post('/reset-password', resetPasswordRateLimiter, resetPassword);
router.post('/verify-email', authRateLimiter, verifyEmail);
router.get('/verify-email', authRateLimiter, verifyEmail);

// ========== OAUTH ROUTES ==========
router.post('/google/mobile', authRateLimiter, googleMobileLogin);

// Mobile OAuth — accepts ?redirect_uri=cine:// so the callback can redirect back to Flutter
router.get('/google/mobile', authRateLimiter, requireOAuthConfig('google'), (req, res, next) => {
    const redirectUri = req.query.redirect_uri || 'cine://';
    const state = JSON.stringify({ redirect_uri: redirectUri });
    passport.authenticate('google', { scope: ['profile', 'email'], state })(req, res, next);
});

router.get('/google', authRateLimiter, requireOAuthConfig('google'), passport.authenticate('google', { scope: ['profile', 'email'] }));
router.get(
    '/google/callback',
    authRateLimiter,
    requireOAuthConfig('google'),
    passport.authenticate('google', { session: false, failureRedirect: '/api/auth/oauth/failure' }),
    handleOAuthCallback
);
router.get('/oauth-urls', (req, res) => {
    res.json({
        google: `${process.env.API_URL || 'http://localhost:3000'}/api/auth/google`,
        googleMobile: `${process.env.API_URL || 'http://localhost:3000'}/api/auth/google/mobile?redirect_uri=cine://`,
        github: `${process.env.API_URL || 'http://localhost:3000'}/api/auth/github`
    });
});


router.get('/github', authRateLimiter, requireOAuthConfig('github'), passport.authenticate('github', { scope: ['user:email'] }));
router.get(
    '/github/callback',
    authRateLimiter,
    requireOAuthConfig('github'),
    passport.authenticate('github', { session: false, failureRedirect: '/api/auth/oauth/failure' }),
    handleOAuthCallback
);

router.get('/oauth/failure', (req, res) => {
    res.status(401).json({ message: 'OAuth authentication failed' });
});

// ========== SUPER ADMIN ONLY ROUTES ==========
// Create new super admin (requires existing super admin)
router.post('/register/super-admin', authenticate, isSuperAdmin, registerSuperAdmin);

// Role management
router.put('/users/:id/role', authenticate, isSuperAdmin, updateUserRole);
router.get('/audit-log', authenticate, isSuperAdmin, getRoleAuditLog);
router.get('/statistics/roles', authenticate, isSuperAdmin, getRoleStatistics);

// Delete any user (except self)
router.delete('/users/:id', authenticate, isSuperAdmin, deleteUser);

// ========== MODERATOR + SUPER ADMIN ROUTES ==========
// View users (moderators see limited, super admins see all)
router.get('/users', authenticate, isModeratorOrHigher, getAllUsers);
router.get('/users/role/:role', authenticate, isModeratorOrHigher, getUsersByRole);

// ========== PERMISSION-BASED ROUTES ==========
// Any authenticated user can access their own profile
router.get('/profile/me', authenticate, async (req, res) => {
    res.json({ user: req.user });
});

// Refresh token endpoint
router.post('/refresh-token', async (req, res) => {
    try {
        const { refreshToken } = req.body;
        if (!refreshToken) return res.status(400).json({ message: 'Refresh token required' });
        
        const decoded = verifyRefreshToken(refreshToken);
        const user = await prisma.user.findUnique({
            where: { id: decoded.id },
            select: { id: true, username: true, email: true, role: true, avatar_url: true, isBanned: true, token_version: true }
        });
        
        if (!user || user.isBanned) return res.status(401).json({ message: 'Invalid refresh token' });
        if (user.token_version !== decoded.tokenVersion) return res.status(401).json({ message: 'Token revoked' });
        
        // Token rotation: increment version so old token can't be reused
        await prisma.user.update({
            where: { id: user.id },
            data: { token_version: { increment: 1 } }
        });
        
        const updatedUser = { ...user, token_version: user.token_version + 1 };
        const newAccessToken = generateToken(updatedUser);
        const newRefreshToken = generateRefreshToken(updatedUser);
        
        res.json({ token: newAccessToken, refreshToken: newRefreshToken });
    } catch (error) {
        res.status(401).json({ message: 'Invalid or expired refresh token' });
    }
});

// Logout endpoint - increments token_version to invalidate refresh tokens
router.post('/logout', authenticate, async (req, res) => {
    try {
        await prisma.user.update({
            where: { id: req.user.id },
            data: { token_version: { increment: 1 } }
        });
        res.json({ message: 'Logged out successfully' });
    } catch (error) {
        res.status(500).json({ message: 'Failed to logout' });
    }
});

export default router;
