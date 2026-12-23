import { getT } from '../../i18n/server';

export async function generateMetadata() {
  const t = await getT();
  return {
    title: t('auth.meta.verify.title'),
    robots: { index: false },
  };
}

export default function VerifyEmailLayout({ children }) {
  return children;
}
