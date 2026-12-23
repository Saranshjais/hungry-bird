import { getT } from '../../i18n/server';

export async function generateMetadata() {
  const t = await getT();
  return {
    title: t('auth.meta.login.title'),
    description: t('auth.meta.login.description'),
    alternates: { canonical: '/login' },
  };
}

export default function LoginLayout({ children }) {
  return children;
}
