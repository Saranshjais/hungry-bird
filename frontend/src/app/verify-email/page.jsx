"use client";

import { Suspense, useState } from 'react';
import { useRouter, useSearchParams } from 'next/navigation';
import { ArrowRight, CheckCircle2 } from 'lucide-react';
import { safeNext } from '../../lib/api';
import RequireAuth from '../../components/RequireAuth';
import EmailCodeVerifier from '../../components/EmailCodeVerifier';
import { AuthLayout, PageSpinner } from '../../components/ui/forms';
import { useT } from '../../i18n/LanguageProvider';

function VerifyEmail({ user }) {
  const params = useSearchParams();
  const router = useRouter();
  const t = useT();
  const next = safeNext(params.get('next'), '/account');
  const [haveCode, setHaveCode] = useState(params.get('sent') === '1');
  const [done, setDone] = useState(false);

  if (done || user.email_verified !== false) {
    return (
      <AuthLayout title={t('auth.verify.doneTitle')} subtitle={user.email}>
        <div className="text-center space-y-6">
          <div className="w-16 h-16 rounded-full bg-emerald-50 border border-emerald-100 flex items-center justify-center mx-auto">
            <CheckCircle2 size={32} className="text-emerald-500" />
          </div>
          <p className="text-sm text-stone-600">{t('auth.verify.doneText')}</p>
          <button type="button" onClick={() => router.push(next)} className="btn-orange w-full">
            {t('auth.continue')} <ArrowRight size={16} />
          </button>
        </div>
      </AuthLayout>
    );
  }

  return (
    <AuthLayout
      title={t('auth.verify.title')}
      subtitle={t('auth.verify.subtitle')}
      below={
        !haveCode && (
          <button type="button" onClick={() => setHaveCode(true)} className="font-bold text-brand-500 hover:text-brand-600 py-2">
            {t('auth.verify.haveCode')}
          </button>
        )
      }
    >
      <EmailCodeVerifier email={user.email} codeSent={haveCode} onSent={() => setHaveCode(true)} onVerified={() => setDone(true)} />
    </AuthLayout>
  );
}

export default function VerifyEmailPage() {
  return (
    <Suspense fallback={<PageSpinner />}>
      <RequireAuth>{(user) => <VerifyEmail user={user} />}</RequireAuth>
    </Suspense>
  );
}
