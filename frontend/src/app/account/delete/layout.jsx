import { getT } from '../../../i18n/server';

export async function generateMetadata() {
  const t = await getT();
  return {
    title: t('account.meta.delete.title'),
    description: t('account.meta.delete.description'),
    robots: { index: true, follow: true },
    alternates: { canonical: '/account/delete' },
  };
}

export default function DeleteAccountLayout({ children }) {
  return children;
}
