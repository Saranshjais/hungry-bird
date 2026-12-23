import Link from 'next/link';
import { LEGAL_LAST_UPDATED } from '../../lib/site';
import { getT } from '../../i18n/server';

export async function generateMetadata() {
  const t = await getT();
  return {
    title: t('legal.meta.terms.title'),
    alternates: { canonical: '/terms' },
  };
}

// The terms stay in English (see docs/TRANSLATIONS.md); only the title and the note are translated.
export default async function TermsPage() {
  const t = await getT();
  return (
    <div className="min-h-screen bg-stone-50 pt-28 pb-20 px-4">
      <div className="max-w-3xl mx-auto bg-white p-8 md:p-12 rounded-3xl shadow-sm border border-stone-100">
        {t.locale !== 'en' && (
          <p lang={t.locale} className="mb-6 rounded-xl border border-brand-100 bg-brand-50 px-4 py-3 text-sm font-medium text-brand-700">
            {t('legal.englishOnly')}
          </p>
        )}
        <h1 className="text-3xl md:text-4xl font-black text-stone-900 mb-2">{t('legal.terms.title')}</h1>
        <p className="text-stone-500 mb-8 font-medium">{t('legal.lastUpdated', { date: LEGAL_LAST_UPDATED })}</p>
        
        <div lang="en" className="prose prose-stone max-w-none text-stone-600 space-y-6 leading-relaxed">
          <section>
            <h2 className="text-xl font-bold text-stone-900 mb-3">1. Acceptance of Terms</h2>
            <p>
              By accessing and using Street Zaika, you accept and agree to be bound by the terms and provision of this agreement. 
              In addition, when using these particular services, you shall be subject to any posted guidelines or rules applicable to such services.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-bold text-stone-900 mb-3">2. User Submissions</h2>
            <p>
              By submitting a street food vendor, or a review with or without photos and videos, to Street Zaika, you grant us the right to use, modify, publicly perform, publicly display, 
              reproduce, and distribute such content on and through the Service. You agree that the information you provide is accurate 
              to the best of your knowledge and does not infringe upon any third-party rights. Only upload photos and videos you
              took yourself or have permission to share. We may remove content that is reported or breaks these terms.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-bold text-stone-900 mb-3">3. Your Account</h2>
            <p>
              You are responsible for keeping your password safe and for activity on your account. We email you one-time codes to
              verify your email address and to reset your password; never share these codes. You can delete your account at any time on
              the <Link href="/account/delete" className="font-bold text-brand-600">account deletion page</Link>.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-bold text-stone-900 mb-3">4. Premium Passes</h2>
            <p>
              When offered, Street Zaika Premium is sold as a one-time pass for the number of days shown before you pay. Payments are
              processed by Razorpay. A pass does not renew automatically; buying another pass adds its days to your current Premium
              period. Premium is linked to your Street Zaika account and ends if the account is deleted.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-bold text-stone-900 mb-3">5. Disclaimer of Warranties</h2>
            <p>
              Street Zaika is provided on an "as is" and "as available" basis. We do not guarantee the accuracy, completeness, or usefulness 
              of any information on the site. We are not responsible for the food quality, hygiene, or business practices of any vendor 
              listed on our platform.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-bold text-stone-900 mb-3">6. Limitation of Liability</h2>
            <p>
              Street Zaika shall not be liable for any indirect, incidental, special, consequential or punitive damages, including without limitation, 
              loss of profits, data, use, goodwill, or other intangible losses, resulting from your access to or use of or inability to access 
              or use the Service.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-bold text-stone-900 mb-3">7. Changes to Terms</h2>
            <p>
              We reserve the right, at our sole discretion, to modify or replace these Terms at any time. What constitutes a material change 
              will be determined at our sole discretion.
            </p>
          </section>
        </div>
      </div>
    </div>
  );
}
