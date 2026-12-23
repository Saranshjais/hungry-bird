import { getT } from '../../i18n/server';

export async function generateMetadata() {
  const t = await getT();
  return {
    title: t('auth.meta.reset.title'),
    robots: { index: false },
  };
}

export default function ResetPasswordLayout({ children }) {
  return children;
}
