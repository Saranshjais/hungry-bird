import { getT } from '../../i18n/server';

export async function generateMetadata() {
  const t = await getT();
  return {
    title: t('auth.meta.register.title'),
    description: t('auth.meta.register.description'),
    alternates: { canonical: '/register' },
  };
}

export default function RegisterLayout({ children }) {
  return children;
}
