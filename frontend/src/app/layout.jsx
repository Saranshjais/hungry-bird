import './globals.css';
import { Plus_Jakarta_Sans, Kalam, Noto_Sans_Devanagari } from 'next/font/google';
import SiteShell from '../components/SiteShell';
import { AuthProvider } from '../context/AuthContext';
import { ConfigProvider } from '../context/ConfigContext';
import { SITE_URL } from '../lib/api';
import { LanguageProvider } from '../i18n/LanguageProvider';
import { OG_LOCALES } from '../i18n/config';
import { getLocale } from '../i18n/server';
import { createTranslator } from '../i18n/translate';

const jakarta = Plus_Jakarta_Sans({
  subsets: ['latin'],
  weight: ['300', '400', '500', '600', '700', '800'],
  variable: '--font-jakarta',
  display: 'swap',
});

const kalam = Kalam({
  subsets: ['latin', 'devanagari'],
  weight: ['400', '700'],
  variable: '--font-kalam',
  display: 'swap',
});

// Hindi letters: Plus Jakarta Sans has none, so the browser takes them from here (see the font
// stacks in globals.css and tailwind.config.js). Only downloaded when a page shows Devanagari.
const devanagari = Noto_Sans_Devanagari({
  subsets: ['devanagari'],
  variable: '--font-devanagari',
  display: 'swap',
  preload: false,
});

export async function generateMetadata() {
  const locale = await getLocale();
  const t = createTranslator(locale);
  const title = t('meta.title');
  const description = t('meta.description');
  return {
    metadataBase: new URL(SITE_URL),
    title,
    description,
    keywords: ['street food', 'indian food', 'hidden gems', 'chaat', 'food community', 'food trails'],
    authors: [{ name: 'Street Zaika Team' }],
    openGraph: {
      title,
      description,
      url: SITE_URL,
      siteName: 'Street Zaika',
      images: [
        {
          url: '/app-mockup.png',
          width: 1200,
          height: 630,
          alt: t('meta.ogAlt'),
        },
      ],
      locale: OG_LOCALES[locale],
      type: 'website',
    },
    twitter: {
      card: 'summary_large_image',
      title,
      description,
      images: ['/app-mockup.png'],
    },
  };
}

export const viewport = {
  width: 'device-width',
  initialScale: 1,
  themeColor: '#f97316',
};

export default async function RootLayout({ children }) {
  const locale = await getLocale();
  return (
    <html lang={locale} className={`${jakarta.variable} ${kalam.variable} ${devanagari.variable}`}>
      <body>
        <LanguageProvider initialLocale={locale}>
          <AuthProvider>
            <ConfigProvider>
              <SiteShell>{children}</SiteShell>
            </ConfigProvider>
          </AuthProvider>
        </LanguageProvider>
      </body>
    </html>
  );
}
