"use client";

import { Suspense, useEffect, useState } from 'react';
import { useRouter, useSearchParams } from 'next/navigation';
import Link from 'next/link';
import { Mail, Lock, ArrowRight, RotateCw } from 'lucide-react';
import { api, errorMessage, isStrongPassword } from '../../lib/api';
import { useAuth } from '../../context/AuthContext';
import { Alert, AuthLayout, CodeInput, Field, PageSpinner, PasswordField, PasswordRules, SubmitButton } from '../../components/ui/forms';
import { useT } from '../../i18n/LanguageProvider';

function ResetPassword() {
  const params = useSearchParams();
  const router = useRouter();
  const { user, clearSession } = useAuth();
  const t = useT();
  const [email, setEmail] = useState(params.get('email') || '');
  const [code, setCode] = useState('');
  const [password, setPassword] = useState('');
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');
  const [info, setInfo] = useState('');
  const [cooldown, setCooldown] = useState(0);
  const [resending, setResending] = useState(false);

  useEffect(() => {
    if (cooldown <= 0) return undefined;
    const timer = setTimeout(() => setCooldown((c) => c - 1), 1000);
    return () => clearTimeout(timer);
  }, [cooldown]);

  const submit = async (e) => {
    e.preventDefault();
    if (!isStrongPassword(password)) {
      setError(errorMessage({ code: 'WEAK_PASSWORD' }));
      return;
    }
    setSaving(true);
    setError('');
    setInfo('');
    try {
      await api('/api/auth/password/reset', {
        method: 'POST',
        auth: false,
        body: { email: email.trim(), code, new_password: password },
      });
      // The server revokes every existing session of this account; drop ours too.
      if (user) clearSession();
      router.push(`/login?reset=1&email=${encodeURIComponent(email.trim())}`);
    } catch (err) {
      if (err.code === 'CODE_EXPIRED' || err.code === 'TOO_MANY_ATTEMPTS') setCode('');
      setError(errorMessage(err, { default: t('auth.reset.failed') }));
      setSaving(false);
    }
  };

  const resend = async () => {
    if (!email.trim()) {
      setError(t('auth.reset.enterEmailFirst'));
      return;
    }
    if (cooldown > 0 || resending) return;
    setResending(true);
    setError('');
    setInfo('');
    try {
      await api('/api/auth/password/forgot', { method: 'POST', body: { email: email.trim() }, auth: false });
      setInfo(t('auth.reset.resent', { email: email.trim() }));
      setCooldown(60);
    } catch (err) {
      if (err.code === 'RATE_LIMITED') setCooldown(Number(err.data?.resend_after) > 0 ? Number(err.data.resend_after) : 60);
      setError(errorMessage(err));
    } finally {
      setResending(false);
    }
  };

  return (
    <AuthLayout
      title={t('auth.reset.title')}
      subtitle={t('auth.reset.subtitle')}
      below={
        <Link href="/login" className="font-bold text-stone-500 hover:text-stone-800 py-2 inline-block">
          {t('auth.backToLogin')}
        </Link>
      }
    >
      <form className="space-y-6" onSubmit={submit}>
        <Alert>{error}</Alert>
        <Alert tone="success">{info}</Alert>

        <Field
          label={t('auth.fields.email')}
          icon={Mail}
          id="email"
          type="email"
          autoComplete="email"
          required
          value={email}
          onChange={(e) => setEmail(e.target.value)}
          placeholder="you@example.com"
        />

        <div>
          <CodeInput value={code} onChange={setCode} autoFocus={!!email} />
          <div className="mt-1 text-right">
            <button
              type="button"
              onClick={resend}
              disabled={cooldown > 0 || resending}
              className="inline-flex items-center gap-1 py-2 text-sm font-bold text-brand-500 hover:text-brand-600 disabled:text-stone-400 disabled:cursor-not-allowed"
            >
              <RotateCw size={13} className={resending ? 'animate-spin' : ''} />
              {cooldown > 0 ? t('auth.reset.resendIn', { seconds: cooldown }) : t('auth.reset.sendNew')}
            </button>
          </div>
        </div>

        <div>
          <PasswordField
            label={t('auth.fields.newPassword')}
            icon={Lock}
            id="new-password"
            autoComplete="new-password"
            required
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            placeholder="••••••••"
          />
          <PasswordRules value={password} />
        </div>

        <SubmitButton loading={saving} disabled={code.length !== 6 || !isStrongPassword(password) || !email.trim()}>
          {t('auth.reset.submit')} <ArrowRight className="h-4 w-4" />
        </SubmitButton>
      </form>
    </AuthLayout>
  );
}

export default function ResetPasswordPage() {
  return (
    <Suspense fallback={<PageSpinner />}>
      <ResetPassword />
    </Suspense>
  );
}
