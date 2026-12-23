"use client";

// Holds the visitor's language for every client component: useT(), useLocale(), useI18n().
// The server picks the first language (cookie, else the browser's Accept-Language) and passes it in,
// so the first paint is already in the right language.

import { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import { usePathname, useRouter } from 'next/navigation';
import { DEFAULT_LOCALE, LOCALE_COOKIE, isLocale } from './config';
import { createTranslator, formatDate, formatNumber, setClientLocale } from './translate';

const LanguageContext = createContext(null);

const ONE_YEAR = 60 * 60 * 24 * 365;

export function LanguageProvider({ initialLocale = DEFAULT_LOCALE, children }) {
  const [locale, setLocaleState] = useState(isLocale(initialLocale) ? initialLocale : DEFAULT_LOCALE);
  const router = useRouter();
  const pathname = usePathname();

  // Plain helpers (lib/api.js errorMessage, formatDate) read this; only ever set in the browser.
  if (typeof window !== 'undefined') setClientLocale(locale);

  useEffect(() => {
    // The admin panel is English-only.
    document.documentElement.lang = pathname?.startsWith('/admin') ? 'en' : locale;
  }, [locale, pathname]);

  const setLocale = useCallback(
    (next) => {
      if (!isLocale(next)) return;
      document.cookie = `${LOCALE_COOKIE}=${next}; path=/; max-age=${ONE_YEAR}; samesite=lax`;
      setClientLocale(next);
      setLocaleState(next);
      // Server-rendered parts (page titles, the vendor page) re-render in the new language.
      router.refresh();
    },
    [router]
  );

  const value = useMemo(
    () => ({
      locale,
      setLocale,
      t: createTranslator(locale),
      formatDate: (iso, opts) => formatDate(iso, locale, opts),
      formatNumber: (n, opts) => formatNumber(n, locale, opts),
    }),
    [locale, setLocale]
  );

  return <LanguageContext.Provider value={value}>{children}</LanguageContext.Provider>;
}

export function useI18n() {
  const ctx = useContext(LanguageContext);
  if (!ctx) throw new Error('useI18n must be used inside <LanguageProvider>');
  return ctx;
}

export const useT = () => useI18n().t;
export const useLocale = () => useI18n().locale;
