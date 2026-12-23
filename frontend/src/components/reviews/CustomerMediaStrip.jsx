"use client";

// "Customer photos & videos": all ready media of a vendor's reviews in one scrolling row,
// with a "View all" grid once there is more than fits comfortably.

import { useState } from 'react';
import MediaThumb from './MediaThumb';
import { useT } from '../../i18n/LanguageProvider';

const ROW_MAX = 12;
const VIEW_ALL_FROM = 6;

export default function CustomerMediaStrip({ items, onOpen }) {
  const [all, setAll] = useState(false);
  const t = useT();
  if (items.length === 0) return null;

  const expandable = items.length > VIEW_ALL_FROM;
  const grid = all && expandable;
  const shown = grid ? items : items.slice(0, ROW_MAX);

  return (
    <section aria-labelledby="customer-media" className="panel bg-white p-5 sm:p-6">
      <div className="flex items-center justify-between gap-3 mb-3">
        <h3 id="customer-media" className="font-extrabold text-stone-900 text-base">
          {t('reviewUi.strip.title')} <span className="text-stone-400 font-medium text-sm">({items.length})</span>
        </h3>
        {expandable && (
          <button
            type="button"
            onClick={() => setAll((v) => !v)}
            aria-expanded={grid}
            aria-controls="customer-media-list"
            className="flex-shrink-0 min-h-[40px] px-2 -mr-2 text-sm font-bold text-brand-600 hover:text-brand-700"
          >
            {grid ? t('reviewUi.strip.showLess') : t('reviewUi.strip.viewAll')}
          </button>
        )}
      </div>
      <ul
        id="customer-media-list"
        className={grid ? 'grid grid-cols-3 sm:grid-cols-5 gap-2' : 'flex gap-2 overflow-x-auto no-scrollbar snap-x p-1 -m-1'}
      >
        {shown.map(({ media, review }, i) => (
          <li key={media.id} className={grid ? 'min-w-0' : 'w-24 sm:w-28 flex-shrink-0 snap-start'}>
            <MediaThumb
              media={media}
              label={media.type === 'video'
                ? t('reviewUi.strip.openVideo', { n: i + 1, total: items.length, author: review.author_name || t('reviewUi.anonymous') })
                : t('reviewUi.strip.openPhoto', { n: i + 1, total: items.length, author: review.author_name || t('reviewUi.anonymous') })}
              onOpen={() => onOpen(i)}
            />
          </li>
        ))}
      </ul>
    </section>
  );
}
