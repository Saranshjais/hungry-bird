"use client";

import { useEffect, useRef, useState } from "react";
import { createPortal } from "react-dom";
import { ChevronLeft, ChevronRight, ImageOff, LoaderCircle, Play, Trash2, TriangleAlert, X } from "lucide-react";
import { Spinner } from "./ui";

/** A review's photos/videos; an API without review media sends none. */
export const mediaOf = (review) => (Array.isArray(review?.media) ? review.media.filter(Boolean) : []);

export const mediaNoun = (m) => (m?.type === "video" ? "video" : "photo");

/** "3 photos and 1 video" */
export function describeMedia(media) {
  const videos = media.filter((m) => m.type === "video").length;
  const photos = media.length - videos;
  const count = (n, word) => (n ? `${n} ${word}${n === 1 ? "" : "s"}` : "");
  return [count(photos, "photo"), count(videos, "video")].filter(Boolean).join(" and ");
}

export const mediaThumbId = (m) => `review-media-${m.id}`;

const isPending = (m) => m.status === "processing";
const isFailed = (m) => m.status === "failed";

/** Row of equal square thumbnails; clicking one calls onOpen(media). */
export function ReviewMediaThumbs({ review, onOpen, className = "" }) {
  const media = mediaOf(review);
  if (!media.length) return null;
  return (
    <ul className={`flex flex-wrap gap-1.5 list-none p-0 m-0 ${className}`} aria-label={`Photos and videos from ${review.author_name}`}>
      {media.map((m, i) => (
        <li key={m.id} className="flex">
          <ThumbButton media={m} label={`${mediaNoun(m)} ${i + 1} of ${media.length} by ${review.author_name}`} onClick={() => onOpen(m)} />
        </li>
      ))}
    </ul>
  );
}

function ThumbButton({ media: m, label, onClick }) {
  const [failedSrc, setFailedSrc] = useState(null);
  const video = m.type === "video";
  const src = m.thumb_url || (video ? null : m.url);
  const showImage = src && failedSrc !== src;
  const state = isPending(m) ? "Processing" : isFailed(m) ? "Failed" : "";
  return (
    <button
      type="button"
      id={mediaThumbId(m)}
      onClick={onClick}
      aria-label={`View ${label}${state ? ` (${state.toLowerCase()})` : ""}`}
      aria-haspopup="dialog"
      className="relative w-14 h-14 shrink-0 p-0 overflow-hidden rounded-md border border-neutral-200 bg-neutral-100 text-neutral-400 flex items-center justify-center cursor-pointer hover:border-brand-500 focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-1 focus-visible:outline-brand-500"
    >
      {showImage ? (
        // eslint-disable-next-line @next/next/no-img-element
        <img src={src} alt="" loading="lazy" decoding="async" className="w-full h-full object-cover" onError={() => setFailedSrc(src)} />
      ) : (
        !state && !video && <ImageOff size={20} />
      )}
      {video && !state && (
        <span className="absolute inset-0 flex items-center justify-center">
          <span className="w-6 h-6 rounded-full bg-black/65 text-white flex items-center justify-center">
            <Play size={12} fill="currentColor" />
          </span>
        </span>
      )}
      {state && (
        <span className={`absolute inset-0 flex flex-col items-center justify-center gap-0.5 text-[9px] leading-none font-semibold text-white ${isFailed(m) ? "bg-rose-700/85" : "bg-neutral-900/70"}`}>
          {isFailed(m) ? <TriangleAlert size={14} /> : <LoaderCircle size={14} className="motion-safe:animate-spin" />}
          {state}
        </span>
      )}
    </button>
  );
}

/**
 * Full-screen, uncropped viewer for one review's media.
 * `busy` = a confirmation or a removal is in progress: keys and buttons are left to it.
 */
export function ReviewMediaViewer({ review, mediaId, onSelect, onClose, onRemove, canRemove = false, busy = false }) {
  const dialogRef = useRef(null);
  const closeRef = useRef(null);
  const media = mediaOf(review);
  const index = media.findIndex((m) => m.id === mediaId);
  const current = media[index];
  const step = (by) => {
    const next = media[index + by];
    if (next) onSelect(next);
  };

  // Always call the newest handler without re-subscribing.
  const onKeyRef = useRef(null);
  useEffect(() => {
    onKeyRef.current = (e) => {
      if (busy) return;
      if (e.key === "Escape") {
        if (document.fullscreenElement) return; // Escape leaves the browser's own full screen first
        e.preventDefault();
        onClose();
      } else if (e.key === "ArrowLeft" || e.key === "ArrowRight") {
        if (e.target?.tagName === "VIDEO") return; // arrows seek inside a focused video
        e.preventDefault();
        step(e.key === "ArrowLeft" ? -1 : 1);
      } else if (e.key === "Tab") {
        const items = [...(dialogRef.current?.querySelectorAll("button:not(:disabled), video") || [])];
        if (!items.length) return;
        const first = items[0];
        const last = items[items.length - 1];
        const inside = dialogRef.current.contains(document.activeElement);
        if (!inside || (e.shiftKey ? document.activeElement === first : document.activeElement === last)) {
          e.preventDefault();
          (e.shiftKey && inside ? last : first).focus();
        }
      }
    };
  });

  useEffect(() => {
    // Capture phase on window: runs before the confirm dialog's own Escape handler, so one press closes only that.
    const onKey = (e) => onKeyRef.current?.(e);
    window.addEventListener("keydown", onKey, true);
    const prev = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    return () => {
      window.removeEventListener("keydown", onKey, true);
      document.body.style.overflow = prev;
    };
  }, []);

  // Take focus on opening, and again once a confirmation is answered.
  useEffect(() => {
    if (!busy) closeRef.current?.focus();
  }, [busy]);

  if (!current || typeof document === "undefined") return null;
  const noun = mediaNoun(current);
  const position = `${index + 1} of ${media.length}`;
  const barBtn = "admin-btn !bg-white/10 !text-white !border-white/20 hover:!bg-white/20 focus-visible:outline focus-visible:outline-2 focus-visible:outline-white";

  return createPortal(
    <div ref={dialogRef} role="dialog" aria-modal="true" aria-label={`Photos and videos from ${review.author_name}`} className="admin-media-viewer">
      <div className="flex items-center justify-between gap-3 px-4 py-2">
        <div className="min-w-0 text-white">
          <div className="text-sm font-semibold truncate">{review.author_name}</div>
          <div className="text-xs text-neutral-300 truncate">{review.vendor_name || `Vendor #${review.vendor_id}`}</div>
        </div>
        <button ref={closeRef} type="button" className={`${barBtn} admin-icon-btn shrink-0`} onClick={onClose} disabled={busy} aria-label="Close viewer">
          <X size={18} />
        </button>
      </div>

      <div
        className="relative flex-1 min-h-0 flex items-center justify-center px-2"
        onMouseDown={(e) => {
          if (e.target === e.currentTarget && !busy) onClose();
        }}
      >
        <ViewerStage key={current.id} media={current} alt={`${noun === "video" ? "Video" : "Photo"} ${position} by ${review.author_name}`} />
      </div>

      <div className="flex flex-wrap items-center justify-between gap-2 px-4 py-3">
        <div className="flex items-center gap-2">
          <button type="button" className={`${barBtn} admin-icon-btn`} onClick={() => step(-1)} disabled={busy || index === 0} aria-label="Previous">
            <ChevronLeft size={18} />
          </button>
          <span className="text-sm text-white tabular-nums whitespace-nowrap" aria-live="polite">
            <span className="sr-only">{noun} </span>
            {position}
          </span>
          <button type="button" className={`${barBtn} admin-icon-btn`} onClick={() => step(1)} disabled={busy || index === media.length - 1} aria-label="Next">
            <ChevronRight size={18} />
          </button>
        </div>
        {canRemove && (
          <button type="button" className="admin-btn admin-btn-danger" onClick={() => onRemove(current)} disabled={busy}>
            <Trash2 size={15} /> Remove this {noun}
          </button>
        )}
      </div>
    </div>,
    document.body
  );
}

function ViewerStage({ media: m, alt }) {
  const [state, setState] = useState("loading"); // loading | ready | error
  const video = m.type === "video";

  if (isPending(m) || isFailed(m) || !m.url || state === "error") {
    const pending = isPending(m);
    const Icon = pending ? LoaderCircle : TriangleAlert;
    return (
      <div className="text-center text-neutral-200 text-sm max-w-xs" role="status">
        <Icon size={32} className={`mx-auto mb-3 ${pending ? "motion-safe:animate-spin" : ""}`} />
        {pending
          ? `This ${mediaNoun(m)} is still being processed. Reload the page in a minute or two to watch it.`
          : isFailed(m)
            ? `This ${mediaNoun(m)} could not be processed, so it can't be played.`
            : `This ${mediaNoun(m)} could not be loaded.`}
      </div>
    );
  }
  const fit = "max-w-full max-h-full object-contain";
  return (
    <>
      {state === "loading" && (
        <span className="absolute inset-0 flex items-center justify-center pointer-events-none">
          <Spinner />
        </span>
      )}
      {video ? (
        <video src={m.url} controls playsInline preload="metadata" aria-label={alt} className={`${fit} relative`} onLoadedMetadata={() => setState("ready")} onError={() => setState("error")} />
      ) : (
        // eslint-disable-next-line @next/next/no-img-element
        <img src={m.url} alt={alt} className={`${fit} relative`} onLoad={() => setState("ready")} onError={() => setState("error")} />
      )}
    </>
  );
}
