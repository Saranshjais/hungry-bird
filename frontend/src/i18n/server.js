// Language for server components, layouts and generateMetadata():
//
//   const t = await getT();
//   export async function generateMetadata() { const t = await getT(); return { title: t('meta.login.title') }; }

import { cookies, headers } from 'next/headers';
import { LOCALE_COOKIE, isLocale, localeFromAcceptLanguage } from './config';
import { createTranslator } from './translate';

/** The visitor's chosen language (cookie), else the best match for their browser's languages. */
export async function getLocale() {
  const chosen = (await cookies()).get(LOCALE_COOKIE)?.value;
  if (isLocale(chosen)) return chosen;
  return localeFromAcceptLanguage((await headers()).get('accept-language'));
}

export async function getT() {
  return createTranslator(await getLocale());
}
