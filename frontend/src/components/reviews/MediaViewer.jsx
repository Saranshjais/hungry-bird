"use client";

// Full-screen, uncropped view of review photos and videos.
// items: [{ media, review }]. `paused` = another dialog (Report) is open on top of the viewer.

import { useCallback, useEffect, useRef, useState } from 'react';
import { ChevronLeft, ChevronRight, Flag, ImageOff, Loader2, X } from 'lucide-react';
import StarRow from './StarRow';
import { useT } from '../../i18n/LanguageProvider';

const SWIPE_PX = 50;
const VIDEO_CONTROLS_PX = 72; // swipes starting on the video's own control bar belong to the seek slider

const roundBtn = 'w-11 h-11 flex items-center justify-center rounded-full bg-black/50 text-white hover:bg-white/20 focus-visible:outline focus-visible:outline-2 focus-visible:outline-white';

function Photo({ media, alt }) {
  const [state, setState] = useState('loading');
  const t = useT();
  if (state === 'error') {
    return (
      <div className="flex flex-col items-center gap-2 text-stone-300 text-sm font-semibold">
        <ImageOff size={32} /> {t('reviewUi.viewer.photoFailed')}
      </div>
    );
  }
  return (
    <>
      {state === 'loading' && <Loader2 size={28} className="absolute animate-spin text-white/70" />}
      <img
        src={media.url}
        alt={alt}
        draggable={false}
        ref={(el) => { if (el?.complete && el.naturalWidth) setState('ready'); }}
        onLoad={() => setState('ready')}
        onError={() => setState('error')}
        className="max-w-full max-h-full w-full h-full object-contain select-none"
      />
    </>
  );
}

function Clip({ media, label, paused }) {
  const ref = useRef(null);
  const [failed, setFailed] = useState(false);
  const t = useT();
  useEffect(() => {
    const video = ref.current;
    return () => video?.pause();
  }, []);
  useEffect(() => { if (paused) ref.current?.pause(); }, [paused]);
  if (failed) return <p className="text-stone-300 text-sm font-semibold">{t('reviewUi.viewer.videoFailed')}</p>;
  return (
    <video
      ref={ref}
      src={media.url}
      poster={media.thumb_url || undefined}
      controls
      playsInline
      preload="metadata"
      aria-label={label}
      onError={() => setFailed(true)}
      className="w-full h-full object-contain"
    />
  );
}

export default function MediaViewer({ items, startIndex = 0, paused = false, onReport, onClose }) {
  const [index, setIndex] = useState(startIndex);
  const rootRef = useRef(null);
  const closeRef = useRef(null);
  const reportRef = useRef(null);
  const touch = useRef(null);
  const t = useT();
  const count = items.length;
  const { media, review } = items[index];
  const author = review.author_name || t('reviewUi.anonymous');
  const isVideo = media.type === 'video';
  const go = useCallback((step) => setIndex((i) => (i + step + count) % count), [count]);

  // Lock the page behind, move focus in, and give it back to the thumbnail on close.
  useEffect(() => {
    const opener = document.activeElement;
    const overflow = document.body.style.overflow;
    document.body.style.overflow = 'hidden';
    closeRef.current?.focus();
    return () => {
      document.body.style.overflow = overflow;
      if (opener?.isConnected) opener.focus();
    };
  }, []);

  const wasPaused = useRef(false);
  useEffect(() => {
    if (wasPaused.current && !paused) (reportRef.current || closeRef.current)?.focus();
    wasPaused.current = paused;
  }, [paused]);

  useEffect(() => {
    if (paused) return undefined;
    const onKey = (e) => {
      if (e.key === 'Escape') {
        onClose();
      } else if (e.key === 'Tab') {
        const stops = [...rootRef.current.querySelectorAll('button, video')];
        const at = stops.indexOf(document.activeElement);
        // Inside the ring the browser moves focus itself (that also covers the video's own controls).
        if (at === -1 || (e.shiftKey && at === 0) || (!e.shiftKey && at === stops.length - 1)) {
          e.preventDefault();
          stops[e.shiftKey ? stops.length - 1 : 0].focus();
        }
      } else if (count > 1 && (e.key === 'ArrowLeft' || e.key === 'ArrowRight')) {
        if (e.target instanceof HTMLVideoElement) return; // seeking
        e.preventDefault();
        go(e.key === 'ArrowLeft' ? -1 : 1);
      }
    };
    document.addEventListener('keydown', onKey);
    return () => document.removeEventListener('keydown', onKey);
  }, [paused, onClose, go, count]);

  const onTouchStart = (e) => {
    touch.current = null;
    if (e.touches.length !== 1 || (window.visualViewport?.scale ?? 1) > 1.01) return; // pinch-zooming
    const { clientX: x, clientY: y, target } = e.touches[0];
    if (target instanceof HTMLVideoElement && y > target.getBoundingClientRect().bottom - VIDEO_CONTROLS_PX) return;
    touch.current = { x, y };
  };
  const onTouchEnd = (e) => {
    const start = touch.current;
    touch.current = null;
    if (!start || count < 2) return;
    const dx = e.changedTouches[0].clientX - start.x;
    const dy = e.changedTouches[0].clientY - start.y;
    if (Math.abs(dx) > SWIPE_PX && Math.abs(dx) > Math.abs(dy) * 1.5) go(dx > 0 ? -1 : 1);
  };

  const label = isVideo ? t('reviewUi.viewer.videoBy', { author }) : t('reviewUi.viewer.photoBy', { author });
  const canReport = !review.is_mine && typeof review.id === 'number';

  return (
    <div
      ref={rootRef}
      role="dialog"
      aria-modal="true"
      aria-label={t('reviewUi.viewer.title')}
      inert={paused}
      className="fixed inset-0 z-[65] flex flex-col bg-stone-950 text-white overscroll-contain"
    >
      <div className="flex items-center justify-between gap-3 px-3 pt-[max(0.5rem,env(safe-area-inset-top))] pb-2">
        <span aria-live="polite" className="pl-2 text-sm font-bold text-stone-300 tabular-nums">
          {index + 1} / {count}<span className="sr-only">, {label}</span>
        </span>
        <button ref={closeRef} type="button" onClick={onClose} aria-label={t('common.close')} className={roundBtn}><X size={20} /></button>
      </div>

      <div
        className="relative flex-1 min-h-0"
        onTouchStart={onTouchStart}
        onTouchMove={(e) => { if (e.touches.length > 1) touch.current = null; }}
        onTouchEnd={onTouchEnd}
        onTouchCancel={() => { touch.current = null; }}
      >
        <div className="absolute inset-0 flex items-center justify-center sm:px-16">
          {isVideo
            ? <Clip key={media.id} media={media} label={label} paused={paused} />
            : <Photo key={media.id} media={media} alt={label} />}
        </div>
        {count > 1 && (
          <>
            <button type="button" onClick={() => go(-1)} aria-label={t('reviewUi.viewer.previous')} className={`${roundBtn} absolute left-2 top-1/2 -translate-y-1/2`}><ChevronLeft size={22} /></button>
            <button type="button" onClick={() => go(1)} aria-label={t('reviewUi.viewer.next')} className={`${roundBtn} absolute right-2 top-1/2 -translate-y-1/2`}><ChevronRight size={22} /></button>
          </>
        )}
      </div>

      <div className="flex items-center justify-between gap-3 px-5 pt-3 pb-[max(0.75rem,env(safe-area-inset-bottom))] min-h-[64px]">
        <div className="min-w-0">
          <p className="text-sm font-bold text-white truncate">{author}</p>
          <StarRow value={review.rating_value} size={13} onDark />
          <span className="sr-only">{t('reviewUi.viewer.stars', { rating: Math.round(review.rating_value) })}</span>
        </div>
        {canReport && (
          <button
            ref={reportRef}
            type="button"
            onClick={() => onReport(review)}
            className="flex-shrink-0 min-h-[40px] px-3 -mr-3 inline-flex items-center gap-1.5 text-xs font-bold text-stone-300 hover:text-white"
          >
            <Flag size={13} /> {t('reviewUi.report')}
          </button>
        )}
      </div>
    </div>
  );
}
