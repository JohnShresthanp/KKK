import rateLimit from 'express-rate-limit';

// Shared base: 20 req / 15 min (fallback for OAuth, verify-email, etc.)
export const authRateLimiter = rateLimit({
    windowMs: 15 * 60 * 1000,
    limit: 20,
    standardHeaders: true,
    legacyHeaders: false,
    message: {
        message: 'Too many authentication attempts. Please try again later.'
    }
});

// POST /register — prevent mass account creation
export const registerRateLimiter = rateLimit({
    windowMs: 15 * 60 * 1000,
    limit: 5,
    standardHeaders: true,
    legacyHeaders: false,
    message: {
        message: 'Too many registration attempts. Please try again later.'
    }
});

// POST /login — prevent brute-force password guessing
export const loginRateLimiter = rateLimit({
    windowMs: 15 * 60 * 1000,
    limit: 10,
    standardHeaders: true,
    legacyHeaders: false,
    message: {
        message: 'Too many login attempts. Please try again later.'
    }
});

// POST /verify-otp — prevent OTP brute-force (5 attempts enforced app-level too)
export const verifyOtpRateLimiter = rateLimit({
    windowMs: 15 * 60 * 1000,
    limit: 10,
    standardHeaders: true,
    legacyHeaders: false,
    message: {
        message: 'Too many verification attempts. Please try again later.'
    }
});

// POST /resend-otp — prevent email flooding
export const resendOtpRateLimiter = rateLimit({
    windowMs: 15 * 60 * 1000,
    limit: 3,
    standardHeaders: true,
    legacyHeaders: false,
    message: {
        message: 'Too many resend requests. Please wait before trying again.'
    }
});

// POST /forgot-password — prevent email flooding
export const forgotPasswordRateLimiter = rateLimit({
    windowMs: 15 * 60 * 1000,
    limit: 3,
    standardHeaders: true,
    legacyHeaders: false,
    message: {
        message: 'Too many password reset requests. Please try again later.'
    }
});

// POST /reset-password — prevent token brute-force
export const resetPasswordRateLimiter = rateLimit({
    windowMs: 15 * 60 * 1000,
    limit: 5,
    standardHeaders: true,
    legacyHeaders: false,
    message: {
        message: 'Too many password reset attempts. Please try again later.'
    }
});
