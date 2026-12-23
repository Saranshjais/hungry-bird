import VendorDetailClient from './VendorDetailClient';
import { serverGet } from '../../../lib/server-api';
import { vendorImage, vendorRating } from '../../../lib/vendors';
import { getT } from '../../../i18n/server';

export async function generateMetadata({ params }) {
  const { id } = await params;
  const t = await getT();
  const data = await serverGet(`/api/vendors/${encodeURIComponent(id)}`, { revalidate: 300, timeout: 5000 });
  const v = data && (data.vendor || (data.id ? data : null));
  if (!v) {
    return {
      title: t('vendor.meta.fallbackTitle'),
      description: t('vendor.meta.fallbackDescription'),
    };
  }

  const cityName = (v.city && v.city.name) || v.city_name || null;
  const where = v.area || cityName || t('vendor.meta.india');
  const cuisine = v.cuisine_type || v.food_category || null;

  if (v.locked) {
    const title = cuisine ? t('vendor.meta.lockedTitleCuisine', { cuisine, where }) : t('vendor.meta.lockedTitle', { where });
    return {
      title,
      description: cuisine ? t('vendor.meta.lockedDescriptionCuisine', { cuisine, where }) : t('vendor.meta.lockedDescription', { where }),
      robots: { index: false, follow: true },
    };
  }

  const vars = { name: v.name, cuisine, city: cityName, where };
  const title = cuisine
    ? (cityName ? t('vendor.meta.titleCuisineCity', vars) : t('vendor.meta.titleCuisine', vars))
    : (cityName ? t('vendor.meta.titleCity', vars) : t('vendor.meta.title', vars));
  const rating = vendorRating(v);
  const description = v.description
    ? String(v.description).slice(0, 155)
    : rating
      ? (cuisine
        ? t('vendor.meta.descriptionCuisineRated', { ...vars, rating: rating.toFixed(1) })
        : t('vendor.meta.descriptionRated', { ...vars, rating: rating.toFixed(1) }))
      : (cuisine ? t('vendor.meta.descriptionCuisine', vars) : t('vendor.meta.description', vars));
  const image = vendorImage(v) || '/vendor-placeholder.png';
  const canonical = `/vendor/${v.id}`;

  return {
    title,
    description,
    alternates: { canonical },
    openGraph: {
      title,
      description,
      url: canonical,
      images: [{ url: image }],
      type: 'website',
    },
    twitter: {
      card: 'summary_large_image',
      title,
      description,
      images: [image],
    },
  };
}

export default function VendorDetailPage() {
  return <VendorDetailClient />;
}
