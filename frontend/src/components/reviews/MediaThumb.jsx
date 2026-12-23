"use client";

// Square, cropped preview of one review photo or video. Fills the width it is given.
// Ready media opens the full-screen viewer; processing / failed ones are plain tiles.

import { useEffect, useState } from 'react';
import { ImageIcon, Loader2, Play, TriangleAlert, Video } from 'lucide-react';
import { formatDuration } from './reviewMedia';
import { useT } from '../../i18n/LanguageProvider';

export function ThumbContent({ media }) {
  const [broken, setBroken] = useState(false);
  const t = useT();
  useEffect(() => setBroken(false), [media.thumb_url]);
  const isVideo = media.type === 'video';

  if (media.status === 'processing') {
    return (
      <span className="absolute inset-0 flex flex-col items-center justify-center gap-1 text-stone-500">
        <Loader2 size={18} className="animate-spin text-brand-500" />
        <span className="text-[10px] font-bold leading-none">{t('reviewUi.thumb.processing')}</span>
      </span>
    );
  }
  if (media.status === 'failed') {
    return (
      <span className="absolute inset-0 flex flex-col items-center justify-center gap-1 bg-red-50 text-red-600">
        <TriangleAlert size={18} />
        <span className="text-[10px] font-bold leading-none">{t('reviewUi.thumb.failed')}</span>
      </span>
    );
  }

  const Icon = isVideo ? Video : ImageIcon;
  const duration = isVideo ? formatDuration(media.duration) : '';
  return (
    <>
      {media.thumb_url && !broken ? (
        <img
          src={media.thumb_url}
          alt=""
          loading="lazy"
          decoding="async"
          onError={() => setBroken(true)}
          className="absolute inset-0 w-full h-full object-cover"
        />
      ) : (
        !isVideo && <Icon size={20} className="absolute inset-0 m-auto text-stone-400" />
      )}
      {isVideo && (
        <>
          <span className="absolute inset-0 m-auto w-7 h-7 rounded-full bg-black/60 text-white flex items-center justify-center">
            <Play size={13} className="fill-white ml-0.5" />
          </span>
          {duration && (
            <span className="absolute bottom-1 right-1 rounded bg-black/70 px-1 py-0.5 text-[10px] font-bold leading-none text-white">
              {duration}
            </span>
          )}
        </>
      )}
    </>
  );
}

const BOX = 'relative block w-full aspect-square overflow-hidden rounded-xl bg-stone-100 border border-stone-200';

export default function MediaThumb({ media, label, onOpen }) {
  if (media.status !== 'ready' || !media.url) {
    return <div className={BOX}><ThumbContent media={media} /></div>;
  }
  return (
    <button
      type="button"
      onClick={onOpen}
      aria-label={label}
      className={`${BOX} hover:brightness-95 transition focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand-500`}
    >
      <ThumbContent media={media} />
    </button>
  );
}
