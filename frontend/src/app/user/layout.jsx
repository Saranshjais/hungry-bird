import { getT } from '../../i18n/server';

export async function generateMetadata() {
  const t = await getT();
  return {
    title: t('account.meta.activity.title'),
    robots: { index: false },
  };
}

export default function UserLayout({ children }) {
  return children;
}
