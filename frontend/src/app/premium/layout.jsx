import { getT } from '../../i18n/server';

export async function generateMetadata() {
  const t = await getT();
  return {
    title: t('premium.meta.title'),
    description: t('premium.meta.description'),
    alternates: { canonical: '/premium' },
  };
}

export default function PremiumLayout({ children }) {
  return children;
}
