import { getT } from '../../i18n/server';

export async function generateMetadata() {
  const t = await getT();
  return {
    title: t('reviewsPage.meta.title'),
    description: t('reviewsPage.meta.description'),
    alternates: { canonical: '/reviews' },
  };
}

export default function ReviewsLayout({ children }) {
  return children;
}
