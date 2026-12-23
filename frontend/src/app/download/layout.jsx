import { getT } from '../../i18n/server';

export async function generateMetadata() {
  const t = await getT();
  return {
    title: t('download.meta.title'),
    description: t('download.meta.description'),
    alternates: { canonical: '/download' },
  };
}

export default function DownloadLayout({ children }) {
  return children;
}
