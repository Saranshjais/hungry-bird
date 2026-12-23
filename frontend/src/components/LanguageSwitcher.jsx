"use client";

// Language choice for the public site.
//   <LanguageSwitcher />                    navbar dropdown (tone="light" over dark headers)
//   <LanguageSwitcher variant="pills" />    a row of buttons (mobile menu, footer)

import { useEffect, useRef, useState } from 'react';
import { Check, ChevronDown, Languages } from 'lucide-react';
import { LOCALES, LOCALE_NAMES } from '../i18n/config';
import { useI18n } from '../i18n/LanguageProvider';

export default function LanguageSwitcher({ variant = 'menu', tone = 'dark', className = '' }) {
  const { locale, setLocale, t } = useI18n();
  const [open, setOpen] = useState(false);
  const ref = useRef(null);

  useEffect(() => {
    if (!open) return;
    const onDown = (e) => {
      if (ref.current && !ref.current.contains(e.target)) setOpen(false);
    };
    const onKey = (e) => {
      if (e.key === 'Escape') setOpen(false);
    };
    document.addEventListener('mousedown', onDown);
    document.addEventListener('keydown', onKey);
    return () => {
      document.removeEventListener('mousedown', onDown);
      document.removeEventListener('keydown', onKey);
    };
  }, [open]);

  if (variant === 'pills') {
    const dark = tone === 'onDark';
    return (
      <div role="group" aria-label={t('common.language')} className={`flex flex-wrap items-center gap-2 ${className}`}>
        <Languages size={16} className={dark ? 'text-brand-500' : 'text-stone-400'} aria-hidden="true" />
        {LOCALES.map((code) => {
          const active = code === locale;
          return (
            <button
              key={code}
              type="button"
              lang={code}
              aria-pressed={active}
              onClick={() => setLocale(code)}
              className={`px-3 py-1.5 rounded-full text-sm font-bold transition-colors border ${
                active
                  ? 'bg-brand-500 border-brand-500 text-white'
                  : dark
                    ? 'border-stone-700 text-stone-300 hover:text-white hover:border-stone-500'
                    : 'border-stone-200 text-stone-700 hover:bg-stone-50'
              }`}
            >
              {LOCALE_NAMES[code]}
            </button>
          );
        })}
      </div>
    );
  }

  const buttonTone =
    tone === 'light' ? 'text-white/80 hover:bg-white/10 hover:text-white' : 'text-stone-600 hover:bg-stone-100 hover:text-brand-500';

  return (
    <div className={`relative ${className}`} ref={ref}>
      <button
        type="button"
        onClick={() => setOpen((o) => !o)}
        aria-haspopup="listbox"
        aria-expanded={open}
        aria-label={`${t('common.language')}: ${LOCALE_NAMES[locale]}`}
        className={`h-9 px-2.5 flex items-center gap-1.5 rounded-full text-[13px] font-bold transition-colors ${buttonTone}`}
      >
        <Languages size={16} />
        <span lang={locale}>{LOCALE_NAMES[locale]}</span>
        <ChevronDown size={13} />
      </button>
      {open && (
        <ul
          role="listbox"
          aria-label={t('common.chooseLanguage')}
          className="absolute top-full right-0 mt-2 w-40 bg-white rounded-2xl shadow-xl border border-stone-100 overflow-hidden py-2 z-50"
        >
          {LOCALES.map((code) => {
            const active = code === locale;
            return (
              <li key={code} role="option" aria-selected={active}>
                <button
                  type="button"
                  lang={code}
                  onClick={() => {
                    setOpen(false);
                    setLocale(code);
                  }}
                  className={`w-full flex items-center justify-between gap-2 px-4 py-2.5 text-sm transition-colors hover:bg-stone-50 ${
                    active ? 'font-bold text-brand-600' : 'font-medium text-stone-700 hover:text-brand-500'
                  }`}
                >
                  {LOCALE_NAMES[code]}
                  {active && <Check size={15} />}
                </button>
              </li>
            );
          })}
        </ul>
      )}
    </div>
  );
}
