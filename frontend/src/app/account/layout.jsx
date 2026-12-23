import { getT } from '../../i18n/server';

export async function generateMetadata() {
  const t = await getT();
  return {
    title: t('account.meta.title'),
    robots: { index: false },
  };
}

export default function AccountLayout({ children }) {
  return children;
}
