// Languages of the public website. The admin panel (/admin) stays in English.
// Adding a language: see docs/TRANSLATIONS.md.

export const LOCALES = ['en', 'hi'];
export const DEFAULT_LOCALE = 'en';

// Remembers the visitor's choice (read on the server so pages render in that language).
export const LOCALE_COOKIE = 'sz_lang';

// Each language named in its own script, so people can always find theirs.
export const LOCALE_NAMES = { en: 'English', hi: 'हिंदी' };

// For dates and numbers (Intl): Indian English and Hindi.
export const INTL_LOCALES = { en: 'en-IN', hi: 'hi-IN' };

// Open Graph locale tags.
export const OG_LOCALES = { en: 'en_IN', hi: 'hi_IN' };

export const isLocale = (value) => LOCALES.includes(value);

/** The best supported language for an Accept-Language header ("hi-IN,hi;q=0.9,en;q=0.8"). */
export function localeFromAcceptLanguage(header) {
  if (!header) return DEFAULT_LOCALE;
  const ranked = header
    .split(',')
    .map((part) => {
      const [tag, ...params] = part.trim().split(';');
      const q = params.map((p) => p.trim()).find((p) => p.startsWith('q='));
      return { base: tag.trim().toLowerCase().split('-')[0], q: q ? Number(q.slice(2)) || 0 : 1 };
    })
    .filter((entry) => entry.base && entry.q > 0)
    .sort((a, b) => b.q - a.q);
  return ranked.find((entry) => isLocale(entry.base))?.base || DEFAULT_LOCALE;
}
