// The translator behind useT() (client) and getT() (server).
//
//   t('nav.home')                             -> "Home" / "होम"
//   t('vendor.reviewCount', { count: 3 })     -> picks { one, other } by count, fills {count}
//   t('auth.welcome', { name: 'Asha' })       -> fills {name}
//   t.rich('auth.terms', { link: (text) => <Link href="/terms">{text}</Link> })
//                                             -> "<link>Terms</link>" tags become elements
//   t.raw('about.faq')                        -> the stored value as is (arrays, objects)
//
// A key missing in a language falls back to English, then to the key itself.

import { Fragment, createElement } from 'react';
import { DEFAULT_LOCALE, INTL_LOCALES, isLocale } from './config';
import { messages } from './messages';

function lookup(dict, key) {
  let node = dict;
  for (const part of key.split('.')) {
    if (node == null || typeof node !== 'object') return undefined;
    node = node[part];
  }
  return node;
}

const pluralRules = {};
function pluralCategory(locale, count) {
  pluralRules[locale] ||= new Intl.PluralRules(INTL_LOCALES[locale] || locale);
  return pluralRules[locale].select(count);
}

function resolve(locale, key, vars) {
  let message = lookup(messages[locale], key);
  if (message === undefined && locale !== DEFAULT_LOCALE) message = lookup(messages[DEFAULT_LOCALE], key);
  if (message === undefined) {
    if (process.env.NODE_ENV !== 'production') console.warn(`[i18n] missing message "${key}"`);
    return key;
  }
  // Plural forms: { zero?, one, other } chosen by vars.count.
  if (message && typeof message === 'object' && !Array.isArray(message) && typeof vars?.count === 'number') {
    const form = vars.count === 0 && 'zero' in message ? 'zero' : pluralCategory(locale, vars.count);
    message = message[form] ?? message.other;
  }
  return message;
}

function fill(text, vars) {
  if (!vars) return text;
  return text.replace(/\{(\w+)\}/g, (match, name) => (vars[name] === undefined || vars[name] === null ? match : String(vars[name])));
}

// "<b>bold</b> and {name}" -> ['', <b/>, ' and ', 'Asha'] using the given values.
function richParts(text, values = {}) {
  const parts = [];
  const pattern = /<(\w+)>([\s\S]*?)<\/\1>|\{(\w+)\}/g;
  let last = 0;
  let match;
  while ((match = pattern.exec(text))) {
    if (match.index > last) parts.push(text.slice(last, match.index));
    if (match[1]) {
      const render = values[match[1]];
      const inner = fill(match[2], values);
      parts.push(typeof render === 'function' ? render(inner) : inner);
    } else {
      const value = values[match[3]];
      parts.push(value === undefined || value === null ? match[0] : value);
    }
    last = pattern.lastIndex;
  }
  if (last < text.length) parts.push(text.slice(last));
  return parts.map((part, i) => createElement(Fragment, { key: i }, part));
}

export function createTranslator(locale) {
  const lang = isLocale(locale) ? locale : DEFAULT_LOCALE;
  const t = (key, vars) => {
    const message = resolve(lang, key, vars);
    return typeof message === 'string' ? fill(message, vars) : key;
  };
  t.rich = (key, values) => {
    const message = resolve(lang, key, values);
    return typeof message === 'string' ? richParts(message, values) : key;
  };
  t.raw = (key) => resolve(lang, key);
  t.has = (key) => lookup(messages[lang], key) !== undefined || lookup(messages[DEFAULT_LOCALE], key) !== undefined;
  t.locale = lang;
  return t;
}

// ---- Outside React (lib/api.js error sentences, date helpers) -----------------------------------
// The provider keeps this in step with the visitor's choice in the browser. On the server use
// getT() instead: this module-level value is shared between requests there.

let clientLocale = DEFAULT_LOCALE;

export function setClientLocale(locale) {
  if (isLocale(locale)) clientLocale = locale;
}

export function getClientLocale() {
  return clientLocale;
}

/** Translate with the browser's current language (for plain functions outside components). */
export function tClient(key, vars) {
  return createTranslator(clientLocale)(key, vars);
}

/** "12 Mar 2026" / "12 मार्च 2026". */
export function formatDate(value, locale = clientLocale, opts = { year: 'numeric', month: 'short', day: 'numeric' }) {
  if (!value) return '';
  const d = value instanceof Date ? value : new Date(value);
  if (Number.isNaN(d.getTime())) return '';
  return d.toLocaleDateString(INTL_LOCALES[locale] || INTL_LOCALES[DEFAULT_LOCALE], opts);
}

/** Grouped Indian-style numbers: 1,23,456. */
export function formatNumber(value, locale = clientLocale, opts) {
  const n = Number(value);
  if (!Number.isFinite(n)) return '';
  return n.toLocaleString(INTL_LOCALES[locale] || INTL_LOCALES[DEFAULT_LOCALE], opts);
}
