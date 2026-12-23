"use client";

// The support address from the admin config; falls back to the contact page when it isn't set.

import Link from 'next/link';
import { useConfig } from '../context/ConfigContext';
import { useT } from '../i18n/LanguageProvider';

// `fallbackText` overrides the link text shown when no address is set (the English-only legal pages pass
// their own wording so the sentence around it stays in one language).
export default function SupportEmail({ className = 'font-bold text-brand-600 break-all', fallbackText }) {
  const { supportEmail } = useConfig();
  const t = useT();
  if (supportEmail) {
    return <a href={`mailto:${supportEmail}`} className={className}>{supportEmail}</a>;
  }
  return <Link href="/contact" className={className}>{fallbackText ?? t('contact.supportEmailFallback')}</Link>;
}
