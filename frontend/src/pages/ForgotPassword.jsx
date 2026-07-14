import { useState } from 'react';
import { Link } from 'react-router-dom';
import { Mail, ArrowLeft, CheckCircle } from 'lucide-react';
import { forgotPassword } from '../services/authApi';

function ForgotPassword() {
  const [email, setEmail] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [sent, setSent] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setLoading(true);

    try {
      await forgotPassword(email);
      setSent(true);
    } catch (err) {
      const message = err.response?.data?.message || 'Something went wrong. Please try again.';
      setError(message);
    } finally {
      setLoading(false);
    }
  };

  if (sent) {
    return (
      <div className="min-h-screen bg-surface text-text flex items-center justify-center py-10 px-4">
        <div className="w-full max-w-[420px] space-y-6">
          <div className="text-center space-y-2">
            <div className="flex justify-center">
              <div className="w-16 h-16 rounded-full bg-green-500/10 flex items-center justify-center">
                <CheckCircle className="w-8 h-8 text-green-400" />
              </div>
            </div>
            <h1 className="text-3xl font-bold text-white tracking-tight">Check your email</h1>
            <p className="text-sm text-muted">
              If an account exists for <span className="text-text font-medium">{email}</span>, we&apos;ve sent a password reset link.
            </p>
          </div>

          <div className="rounded-[32px] border border-white/10 bg-surface2 p-6 sm:p-8 space-y-4">
            <p className="text-sm text-muted text-center">
              Didn&apos;t receive the email? Check your spam folder or try again in a few minutes.
            </p>

            <button
              onClick={() => {
                setSent(false);
                setEmail('');
              }}
              className="w-full rounded-2xl border border-white/10 bg-surface3 px-4 py-3 text-sm font-medium text-text transition hover:border-white/20"
            >
              Try a different email
            </button>
          </div>

          <Link
            to="/login"
            className="flex items-center justify-center gap-2 text-sm text-muted hover:text-text transition"
          >
            <ArrowLeft className="w-4 h-4" />
            Back to login
          </Link>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-surface text-text flex items-center justify-center py-10 px-4">
      <div className="w-full max-w-[420px] space-y-6">
        <div className="text-center space-y-2">
          <h1 className="text-3xl font-bold text-white tracking-tight">Forgot password?</h1>
          <p className="text-sm text-muted">
            Enter your email address and we&apos;ll send you a link to reset your password.
          </p>
        </div>

        <div className="rounded-[32px] border border-white/10 bg-surface2 p-6 sm:p-8 space-y-6">
          <form onSubmit={handleSubmit} className="space-y-4">
            <div>
              <label className="mb-1.5 block text-xs uppercase tracking-[0.18em] text-muted" htmlFor="email">
                Email
              </label>
              <div className="relative">
                <Mail className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted" />
                <input
                  id="email"
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="your@email.com"
                  required
                  className="w-full rounded-2xl border border-white/10 bg-surface3/50 pl-10 pr-4 py-3 text-sm text-text outline-none transition focus:border-white/20 focus:bg-surface3"
                />
              </div>
            </div>

            {error && (
              <div className="rounded-2xl bg-red-500/10 px-4 py-3 text-sm text-red-200">{error}</div>
            )}

            <button
              type="submit"
              disabled={loading || !email}
              className="w-full rounded-2xl bg-accentGold px-4 py-3 text-sm font-semibold uppercase tracking-[0.18em] text-surface transition hover:bg-yellow-400 disabled:opacity-50"
            >
              {loading ? 'Sending...' : 'Send Reset Link'}
            </button>
          </form>
        </div>

        <Link
          to="/login"
          className="flex items-center justify-center gap-2 text-sm text-muted hover:text-text transition"
        >
          <ArrowLeft className="w-4 h-4" />
          Back to login
        </Link>
      </div>
    </div>
  );
}

export default ForgotPassword;
