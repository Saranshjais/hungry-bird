"use client";

import { useState } from 'react';
import { Play } from 'lucide-react';
import { useT } from '../../i18n/LanguageProvider';

/** A YouTube video about the stall. The player loads only after a tap, so the page stays fast. */
export default function VendorVideo({ id, name }) {
  const t = useT();
  const [playing, setPlaying] = useState(false);
  if (!id) return null;
  const title = t('vendor.videoTitle', { name });
  return (
    <div className="panel bg-white p-5 sm:p-6">
      <h3 className="font-extrabold text-stone-900 text-base mb-3">{t('vendor.video')}</h3>
      <div className="relative aspect-video rounded-2xl overflow-hidden bg-stone-900">
        {playing ? (
          <iframe
            src={`https://www.youtube-nocookie.com/embed/${id}?autoplay=1&rel=0`}
            title={title}
            className="absolute inset-0 w-full h-full"
            allow="autoplay; encrypted-media; picture-in-picture; fullscreen"
            referrerPolicy="strict-origin-when-cross-origin"
            allowFullScreen
          />
        ) : (
          <button type="button" onClick={() => setPlaying(true)} aria-label={title} className="absolute inset-0 w-full h-full group">
            <img src={`https://i.ytimg.com/vi/${id}/hqdefault.jpg`} alt="" loading="lazy" className="w-full h-full object-cover" />
            <span className="absolute inset-0 flex items-center justify-center">
              <span className="w-16 h-16 rounded-full bg-brand-500 text-white flex items-center justify-center shadow-xl group-hover:scale-110 transition-transform">
                <Play size={26} className="fill-white ml-1" />
              </span>
            </span>
          </button>
        )}
      </div>
      <a href={`https://www.youtube.com/watch?v=${id}`} target="_blank" rel="noreferrer" className="inline-block mt-3 text-xs font-bold text-stone-500 hover:text-brand-600">
        {t('vendor.videoOnYoutube')}
      </a>
    </div>
  );
}
