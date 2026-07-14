import nodemailer from 'nodemailer';

const requiredMailConfig = ['SMTP_HOST', 'SMTP_PORT', 'SMTP_USER', 'SMTP_PASS'];

const hasMailConfig = () => requiredMailConfig.every((key) => Boolean(process.env[key]));

const createTransporter = () => {
    if (!hasMailConfig()) {
        return null;
    }

    return nodemailer.createTransport({
        host: process.env.SMTP_HOST,
        port: Number(process.env.SMTP_PORT),
        secure: process.env.SMTP_SECURE === 'true',
        auth: {
            user: process.env.SMTP_USER,
            pass: process.env.SMTP_PASS
        },
        connectionTimeout: 5000,
        socketTimeout: 5000
    });
};

export const sendEmail = async ({ to, subject, html, text }) => {
    const transporter = createTransporter();

    if (!transporter) {
        console.warn(`Email not sent to ${to}: SMTP environment variables are missing.`);
        return { skipped: true };
    }

    try {
        return await transporter.sendMail({
            from: process.env.MAIL_FROM || process.env.SMTP_USER,
            to,
            subject,
            html,
            text
        });
    } catch (err) {
        console.warn(`Email send failed to ${to}: ${err.message}`);
        return { skipped: true };
    }
};

export const sendPasswordResetEmail = async (email, resetUrl) => {
    return sendEmail({
        to: email,
        subject: 'Reset your password',
        text: `Reset your password using this link: ${resetUrl}`,
        html: `<p>Use the link below to reset your password.</p><p><a href="${resetUrl}">Reset password</a></p>`
    });
};

export const sendVerificationEmail = async (email, verificationUrl) => {
    return sendEmail({
        to: email,
        subject: 'Verify your email address',
        text: `Verify your email using this link: ${verificationUrl}`,
        html: `<p>Use the link below to verify your email address.</p><p><a href="${verificationUrl}">Verify email</a></p>`
    });
};

export const sendOtpEmail = async (email, username, otp) => {
    return sendEmail({
        to: email,
        subject: 'Your verification code - FilmMosaic',
        text: `Hi ${username},\n\nYour verification code is: ${otp}\n\nThis code expires in 5 minutes.\n\nIf you didn't request this, please ignore this email.`,
        html: `
            <div style="font-family: Arial, sans-serif; max-width: 480px; margin: 0 auto;">
                <h2 style="color: #333;">Verify your email</h2>
                <p>Hi ${username},</p>
                <p>Your verification code is:</p>
                <div style="text-align: center; margin: 24px 0;">
                    <span style="font-size: 32px; font-weight: bold; letter-spacing: 8px; color: #1a1a2e; background: #f5f5f5; padding: 12px 24px; border-radius: 8px;">${otp}</span>
                </div>
                <p style="color: #666;">This code expires in <strong>5 minutes</strong>.</p>
                <p style="color: #999; font-size: 12px;">If you didn't request this, please ignore this email.</p>
            </div>
        `
    });
};
