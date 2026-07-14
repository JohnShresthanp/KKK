import { useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { Lock, Eye, EyeOff, ArrowLeft, CheckCircle } from 'lucide-react';
import { resetPassword } from '../services/authApi';

function ResetPassword() {
  const [searchParams] = useSearchParams();
  const token = searchParams.get('token');

  const [password, setPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirm, setShowConfirm] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [fieldErrors, setFieldErrors] = useState([]);
  const [success, setSuccess] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setFieldErrors([]);

    if (password !== confirmPassword) {
      setError('Passwords do not match');
      return;
    }

    setLoading(true);
    try {
      await resetPassword({ token, password, confirmPassword });
      setSuccess(true);
    } catch (err) {
      const data = err.response?.data;
      if (data?.errors && Array.isArray(data.errors)) {
        setFieldErrors(data.errors);
      } else {
        setError(data?.message || 'Something went wrong. Please try again.');
      }
    } finally {
      setLoading(false);
    }
  };

  if (!token) {
    return (
      <div className="min-h-screen bg-surface text-text flex items-center justify-center py-10 px-4">
        <div className="w-full max-w-[420px] space-y-6 text-center">
          <div className="space-y-2">
            <h1 className="text-3xl font-bold text-white tracking-tight">Invalid link</h1>
            <p className="text-sm text-muted">
              This password reset link is invalid or has expired.
            </p>
          </div>
          <Link
            to="/forgot-password"
            className="inline-block rounded-2xl bg-accentGold px-6 py-3 text-sm font-semibold uppercase tracking-[0.18em] text-surface transition hover:bg-yellow-400"
          >
            Request a new link
          </Link>
        </div>
      </div>
    );
  }

  if (success) {
    return (
      <div className="min-h-screen bg-surface text-text flex items-center justify-center py-10 px-4">
        <div className="w-full max-w-[420px] space-y-6">
          <div className="text-center space-y-2">
            <div className="flex justify-center">
              <div className="w-16 h-16 rounded-full bg-green-500/10 flex items-center justify-center">
                <CheckCircle className="w-8 h-8 text-green-400" />
              </div>
            </div>
            <h1 className="text-3xl font-bold text-white tracking-tight">Password reset</h1>
            <p className="text-sm text-muted">
              Your password has been reset successfully.
            </p>
          </div>

          <Link
            to="/login"
            className="block w-full rounded-2xl bg-accentGold px-4 py-3 text-center text-sm font-semibold uppercase tracking-[0.18em] text-surface transition hover:bg-yellow-400"
          >
            Sign in
          </Link>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-surface text-text flex items-center justify-center py-10 px-4">
      <div className="w-full max-w-[420px] space-y-6">
        <div className="text-center space-y-2">
          <h1 className="text-3xl font-bold text-white tracking-tight">Reset password</h1>
          <p className="text-sm text-muted">
            Enter your new password below.
          </p>
        </div>

        <div className="rounded-[32px] border border-white/10 bg-surface2 p-6 sm:p-8 space-y-6">
          <form onSubmit={handleSubmit} className="space-y-4">
            <div>
              <label className="mb-1.5 block text-xs uppercase tracking-[0.18em] text-muted" htmlFor="password">
                New Password
              </label>
              <div className="relative">
                <Lock className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted" />
                <input
                  id="password"
                  type={showPassword ? 'text' : 'password'}
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="Create a new password"
                  required
                  className="w-full rounded-2xl border border-white/10 bg-surface3/50 pl-10 pr-10 py-3 text-sm text-text outline-none transition focus:border-white/20 focus:bg-surface3"
                />
                {password && (
                  <button
                    type="button"
                    tabIndex={-1}
                    onClick={() => setShowPassword((p) => !p)}
                    className="absolute right-3 top-1/2 -translate-y-1/2 text-muted hover:text-text"
                  >
                    {showPassword ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
                  </button>
                )}
              </div>
              {fieldErrors?.filter((fe) => fe.field === 'password').map((fe) => (
                <p key={fe.field} className="mt-1 text-xs text-red-400">{fe.message}</p>
              ))}
            </div>

            <div>
              <label className="mb-1.5 block text-xs uppercase tracking-[0.18em] text-muted" htmlFor="confirmPassword">
                Confirm Password
              </label>
              <div className="relative">
                <Lock className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted" />
                <input
                  id="confirmPassword"
                  type={showConfirm ? 'text' : 'password'}
                  value={confirmPassword}
                  onChange={(e) => setConfirmPassword(e.target.value)}
                  placeholder="Repeat your password"
                  required
                  className="w-full rounded-2xl border border-white/10 bg-surface3/50 pl-10 pr-10 py-3 text-sm text-text outline-none transition focus:border-white/20 focus:bg-surface3"
                />
                {confirmPassword && (
                  <button
                    type="button"
                    tabIndex={-1}
                    onClick={() => setShowConfirm((p) => !p)}
                    className="absolute right-3 top-1/2 -translate-y-1/2 text-muted hover:text-text"
                  >
                    {showConfirm ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
                  </button>
                )}
              </div>
              {fieldErrors?.filter((fe) => fe.field === 'confirmPassword').map((fe) => (
                <p key={fe.field} className="mt-1 text-xs text-red-400">{fe.message}</p>
              ))}
            </div>

            {error && (
              <div className="rounded-2xl bg-red-500/10 px-4 py-3 text-sm text-red-200">{error}</div>
            )}

            <button
              type="submit"
              disabled={loading || !password || !confirmPassword}
              className="w-full rounded-2xl bg-accentGold px-4 py-3 text-sm font-semibold uppercase tracking-[0.18em] text-surface transition hover:bg-yellow-400 disabled:opacity-50"
            >
              {loading ? 'Resetting...' : 'Reset Password'}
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

export default ResetPassword;
