import { getT } from '../../i18n/server';

export async function generateMetadata() {
  const t = await getT();
  return {
    title: t('search.meta.title'),
    description: t('search.meta.description'),
    robots: { index: false },
  };
}

export default function SearchLayout({ children }) {
  return children;
}
