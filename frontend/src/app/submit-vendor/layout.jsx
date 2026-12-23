import { getT } from '../../i18n/server';

export async function generateMetadata() {
  const t = await getT();
  return {
    title: t('submit.meta.title'),
    description: t('submit.meta.description'),
    alternates: { canonical: '/submit-vendor' },
  };
}

export default function SubmitVendorLayout({ children }) {
  return children;
}
