"use client";

import { Suspense, useState } from 'react';
import { useRouter, useSearchParams } from 'next/navigation';
import Link from 'next/link';
import { useAuth } from '../../context/AuthContext';
import { Mail, Lock, User, ArrowRight, CheckCircle2 } from 'lucide-react';
import { errorMessage, isStrongPassword, safeNext } from '../../lib/api';
import { Alert, AuthLayout, Field, PageSpinner, PasswordField, PasswordRules, SubmitButton } from '../../components/ui/forms';
import EmailCodeVerifier from '../../components/EmailCodeVerifier';
import { useT } from '../../i18n/LanguageProvider';

function RegisterFlow() {
  const params = useSearchParams();
  const next = safeNext(params.get('next'), '/');
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [step, setStep] = useState('form'); // form | verify | done
  const [codeSent, setCodeSent] = useState(true);
  const { register, user, loading } = useAuth();
  const router = useRouter();
  const t = useT();

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!isStrongPassword(password)) {
      setError(errorMessage({ code: 'WEAK_PASSWORD' }));
      return;
    }
    setIsSubmitting(true);
    setError('');

    const res = await register(name.trim(), email.trim(), password);
    setIsSubmitting(false);
    if (res.success) {
      setCodeSent(res.verificationSent);
      // Older backends don't have email verification: nothing to verify.
      setStep(res.user && res.user.email_verified === false ? 'verify' : 'done');
    } else {
      setError(errorMessage(res.error, { default: t('auth.register.failed') }));
    }
  };

  const qs = next !== '/' ? `?next=${encodeURIComponent(next)}` : '';

  if (step === 'verify') {
    return (
      <AuthLayout
        title={t('auth.checkEmail')}
        subtitle={t('auth.register.verifySubtitle')}
        below={
          <button type="button" onClick={() => router.push(next)} className="font-bold text-stone-500 hover:text-stone-800 py-2">
            {t('auth.register.skip')}
          </button>
        }
      >
        {!codeSent && (
          <Alert tone="warning" className="mb-6">
            {t('auth.register.notSent')}
          </Alert>
        )}
        <EmailCodeVerifier
          email={user?.email || email}
          codeSent={codeSent}
          initialCooldown={codeSent ? 60 : 0}
          onVerified={() => setStep('done')}
        />
      </AuthLayout>
    );
  }

  if (step === 'done') {
    return (
      <AuthLayout
        title={t('auth.register.doneTitle')}
        subtitle={user?.name ? t('auth.register.welcomeName', { name: user.name.split(' ')[0] }) : t('auth.register.welcome')}
      >
        <div className="text-center space-y-6">
          <div className="w-16 h-16 rounded-full bg-emerald-50 border border-emerald-100 flex items-center justify-center mx-auto">
            <CheckCircle2 size={32} className="text-emerald-500" />
          </div>
          <p className="text-sm text-stone-600">
            {user?.email_verified ? t('auth.register.doneVerified') : t('auth.register.doneCreated')}
          </p>
          <button type="button" onClick={() => router.push(next)} className="btn-orange w-full">
            {t('auth.continue')} <ArrowRight size={16} />
          </button>
        </div>
      </AuthLayout>
    );
  }

  if (!loading && user && !isSubmitting) {
    return (
      <AuthLayout title={t('auth.register.alreadyTitle')} subtitle={user.email}>
        <div className="space-y-3">
          <Link href={next} className="btn-orange w-full">{t('auth.continue')}</Link>
          <Link href="/account" className="btn-ghost w-full">{t('auth.goToAccount')}</Link>
        </div>
      </AuthLayout>
    );
  }

  return (
    <AuthLayout
      title={t('auth.register.title')}
      subtitle={t.rich('auth.register.haveAccount', {
        link: (text) => (
          <Link href={`/login${qs}`} className="font-bold text-brand-500 hover:text-brand-600">
            {text}
          </Link>
        ),
      })}
    >
      <form className="space-y-6" onSubmit={handleSubmit}>
        <Alert>{error}</Alert>

        <Field
          label={t('auth.fields.fullName')}
          icon={User}
          id="name"
          type="text"
          autoComplete="name"
          required
          maxLength={100}
          value={name}
          onChange={(e) => setName(e.target.value)}
          placeholder={t('auth.fields.namePlaceholder')}
        />

        <Field
          label={t('auth.fields.email')}
          icon={Mail}
          id="email"
          type="email"
          autoComplete="email"
          required
          maxLength={150}
          value={email}
          onChange={(e) => setEmail(e.target.value)}
          placeholder="you@example.com"
        />

        <div>
          <PasswordField
            label={t('auth.fields.password')}
            icon={Lock}
            id="password"
            autoComplete="new-password"
            required
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            placeholder="••••••••"
          />
          <PasswordRules value={password} />
        </div>

        <SubmitButton loading={isSubmitting} disabled={!isStrongPassword(password)}>
          {t('auth.register.submit')} <ArrowRight className="h-4 w-4" />
        </SubmitButton>

        <p className="text-xs text-stone-500 text-center m-0">
          {t.rich('auth.register.agree', {
            terms: (text) => <Link href="/terms" className="font-bold text-stone-700 hover:text-brand-600">{text}</Link>,
            privacy: (text) => <Link href="/privacy" className="font-bold text-stone-700 hover:text-brand-600">{text}</Link>,
          })}
        </p>
      </form>
    </AuthLayout>
  );
}

export default function RegisterPage() {
  return (
    <Suspense fallback={<PageSpinner />}>
      <RegisterFlow />
    </Suspense>
  );
}
