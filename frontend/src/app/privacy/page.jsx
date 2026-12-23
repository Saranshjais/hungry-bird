import Link from 'next/link';
import SupportEmail from '../../components/SupportEmail';
import { LEGAL_LAST_UPDATED } from '../../lib/site';
import { getT } from '../../i18n/server';

export async function generateMetadata() {
  const t = await getT();
  return {
    title: t('legal.meta.privacy.title'),
    alternates: { canonical: '/privacy' },
  };
}

// The policy text stays in English (see docs/TRANSLATIONS.md); only the title and the note are translated.
export default async function PrivacyPage() {
  const t = await getT();
  return (
    <div className="min-h-screen bg-stone-50 pt-28 pb-20 px-4">
      <div className="max-w-3xl mx-auto bg-white p-6 sm:p-8 md:p-12 rounded-3xl shadow-sm border border-stone-100">
        {t.locale !== 'en' && (
          <p lang={t.locale} className="mb-6 rounded-xl border border-brand-100 bg-brand-50 px-4 py-3 text-sm font-medium text-brand-700">
            {t('legal.englishOnly')}
          </p>
        )}
        <h1 className="text-3xl md:text-4xl font-black text-stone-900 mb-2">{t('legal.privacy.title')}</h1>
        <p className="text-stone-500 mb-8 font-medium">{t('legal.lastUpdated', { date: LEGAL_LAST_UPDATED })}</p>

        <div lang="en" className="prose prose-stone max-w-none text-stone-600 space-y-6 leading-relaxed">
          <section>
            <h2 className="text-xl font-bold text-stone-900 mb-3">1. Information We Collect</h2>
            <p>
              When you create an account, submit a street food vendor or leave a review, we may ask you to provide certain
              personally identifiable information that can be used to contact or identify you, such as your name, email address and
              (optionally) phone number. If you add photos or videos to a review, we collect those files too. We also automatically collect information like your IP address when you interact with our
              platform.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-bold text-stone-900 mb-3">2. How We Use Your Information</h2>
            <p>
              We use the information we collect to:
            </p>
            <ul className="list-disc pl-5 mt-2 space-y-2">
              <li>Provide, maintain, and improve our Service</li>
              <li>Send one-time codes by email to verify your email address or reset your password</li>
              <li>Verify the authenticity of submitted vendors and reviews</li>
              <li>Communicate with you regarding your submissions</li>
              <li>Monitor the usage of our Service</li>
            </ul>
          </section>

          <section>
            <h2 className="text-xl font-bold text-stone-900 mb-3">3. Review Photos and Videos</h2>
            <p>
              Photos and videos you add to a review are shown publicly with your review and name. They are stored and resized for
              us by Cloudinary, a media hosting provider. You can remove a photo or video, or delete the whole review, on the
              stall&apos;s page while you are logged in. Please don&apos;t upload pictures of people who haven&apos;t agreed to it.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-bold text-stone-900 mb-3">4. Location</h2>
            <p>
              If you use &ldquo;Near me&rdquo; or &ldquo;Detect location&rdquo;, your browser shares your location with the page so we can sort
              stalls by distance or pick your nearest city. On the website this happens in your browser and is not stored on our
              servers. When you add a stall, the map pin you place for the stall is saved with your submission.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-bold text-stone-900 mb-3">5. Payments</h2>
            <p>
              If you buy Street Zaika Premium, the payment is processed by Razorpay. We receive the payment status, amount and
              Razorpay&apos;s order and payment IDs so we can activate your pass. We never see or store your UPI PIN, card or bank
              details.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-bold text-stone-900 mb-3">6. Data Sharing</h2>
            <p>
              We do not sell, trade, or rent your personal identification information to others. We share data only with the
              service providers we need to run Street Zaika (for example hosting, photo and video storage, email delivery and payment processing), and only
              for that purpose.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-bold text-stone-900 mb-3">7. Security</h2>
            <p>
              The security of your Personal Information is important to us, but remember that no method of transmission over the
              Internet, or method of electronic storage, is 100% secure. While we strive to use commercially acceptable means to
              protect your Personal Information, we cannot guarantee its absolute security.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-bold text-stone-900 mb-3">8. Deleting Your Account</h2>
            <p>
              You can delete your account and the personal data linked to it at any time on our{' '}
              <Link href="/account/delete" className="font-bold text-brand-600">account deletion page</Link>, which also explains
              what is removed and what is kept.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-bold text-stone-900 mb-3">9. Contact Us</h2>
            <p>
              If you have any questions about this Privacy Policy, please contact us at <SupportEmail fallbackText="our contact page" />.
            </p>
          </section>
        </div>
      </div>
    </div>
  );
}
