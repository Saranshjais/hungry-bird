"use client";

// "Add photos / video" inside the review form: files already on my review, newly picked files with
// previews, limits, upload progress and per-file errors.

import { useRef, useState } from 'react';
import { Camera, FileImage, FileVideo, Loader2, RotateCw, X } from 'lucide-react';
import { errorMessage } from '../../lib/api';
import ConfirmDialog from './ConfirmDialog';
import { ThumbContent } from './MediaThumb';
import { ACCEPT, deleteReviewMedia, formatDuration, usedPlaces } from './reviewMedia';
import { useT } from '../../i18n/LanguageProvider';

function Tile({ children, label, onRemove, removeDisabled, failed }) {
  const t = useT();
  return (
    <div className={`relative w-full aspect-square overflow-hidden rounded-xl bg-stone-100 border ${failed ? 'border-red-400' : 'border-stone-200'}`}>
      {children}
      <button
        type="button"
        onClick={onRemove}
        disabled={removeDisabled}
        aria-label={t('reviewUi.picker.remove', { label })}
        className="absolute top-0 right-0 w-10 h-10 flex items-start justify-end p-1 disabled:hidden"
      >
        <span className="w-6 h-6 rounded-full bg-black/65 text-white flex items-center justify-center"><X size={14} /></span>
      </button>
    </div>
  );
}

// Preview of a picked file. Most browsers can't show HEIC and some MOV files: those get a named placeholder.
function LocalPreview({ item }) {
  const [unreadable, setUnreadable] = useState(false);
  const t = useT();
  const cls = 'absolute inset-0 w-full h-full object-cover';
  if (unreadable) {
    const Icon = item.kind === 'video' ? FileVideo : FileImage;
    return (
      <span className="absolute inset-0 flex flex-col items-center justify-center gap-1 px-1.5 text-stone-500">
        <Icon size={20} />
        <span className="w-full truncate text-center text-[10px] font-semibold leading-tight">{item.file.name}</span>
      </span>
    );
  }
  if (item.kind === 'image') return <img src={item.url} alt="" onError={() => setUnreadable(true)} className={cls} />;
  return (
    <>
      <video
        src={`${item.url}#t=0.1`}
        muted
        playsInline
        preload="metadata"
        tabIndex={-1}
        aria-hidden="true"
        onLoadedMetadata={(e) => { if (!e.currentTarget.videoWidth) setUnreadable(true); }}
        onError={() => setUnreadable(true)}
        className={cls}
      />
      <span className="absolute bottom-1 left-1 rounded bg-black/70 px-1 py-0.5 text-[10px] font-bold leading-none text-white">
        {formatDuration(item.duration) || t('reviewUi.picker.video')}
      </span>
    </>
  );
}

export default function ReviewMediaPicker({ limits, queue, reviewId, existing, disabled, onRetry, onRemoved }) {
  const inputRef = useRef(null);
  const [removing, setRemoving] = useState(null); // media already on the review
  const [removeBusy, setRemoveBusy] = useState(false);
  const [removeError, setRemoveError] = useState('');
  const t = useT();

  const photos = usedPlaces(existing, 'image') + queue.items.filter((i) => i.kind === 'image').length;
  const videos = usedPlaces(existing, 'video') + queue.items.filter((i) => i.kind === 'video').length;
  const full = photos >= limits.maxPhotos && videos >= limits.maxVideos;
  const failed = queue.items.filter((i) => i.status === 'failed');

  const removeExisting = async () => {
    setRemoveBusy(true);
    setRemoveError('');
    try {
      await deleteReviewMedia(reviewId, removing.id).catch((e) => {
        if (e.status !== 404) throw e; // 404: already gone
      });
      onRemoved(reviewId, removing.id);
      setRemoving(null);
    } catch (e) {
      setRemoveError(errorMessage(e, { default: t('reviewUi.picker.removeFailed') }));
    } finally {
      setRemoveBusy(false);
    }
  };

  return (
    <div className="flex flex-col gap-2">
      <div className="flex flex-wrap items-center gap-x-3 gap-y-1">
        <input
          ref={inputRef}
          type="file"
          multiple
          accept={ACCEPT}
          className="hidden"
          onChange={(e) => {
            const files = [...e.target.files];
            e.target.value = ''; // lets people pick the same file again
            if (files.length) queue.addFiles(files);
          }}
        />
        <button
          type="button"
          onClick={() => inputRef.current?.click()}
          disabled={disabled || full || queue.checking}
          className="min-h-[44px] px-4 rounded-full border border-dashed border-stone-300 bg-stone-50 text-sm font-bold text-stone-700 inline-flex items-center gap-2 hover:border-brand-500 hover:text-brand-600 disabled:opacity-50 disabled:pointer-events-none transition-colors"
        >
          {queue.checking ? <Loader2 size={16} className="animate-spin" /> : <Camera size={16} />} {t('reviewUi.picker.add')}
        </button>
        <span className="text-xs font-semibold text-stone-500">
          {t('reviewUi.picker.photoCount', { used: photos, max: limits.maxPhotos })} · {t('reviewUi.picker.videoCount', { used: videos, count: limits.maxVideos })}
        </span>
      </div>

      {(existing.length > 0 || queue.items.length > 0) && (
        <ul className="grid grid-cols-3 min-[400px]:grid-cols-4 sm:grid-cols-6 gap-2">
          {existing.map((m, i) => (
            <li key={`saved-${m.id}`}>
              <Tile
                label={m.type === 'video' ? t('reviewUi.picker.savedVideo', { n: i + 1 }) : t('reviewUi.picker.savedPhoto', { n: i + 1 })}
                onRemove={() => { setRemoveError(''); setRemoving(m); }}
                removeDisabled={disabled}
              >
                <ThumbContent media={m} />
              </Tile>
            </li>
          ))}
          {queue.items.map((item) => (
            <li key={item.key}>
              <Tile label={item.file.name} onRemove={() => queue.remove(item.key)} removeDisabled={disabled} failed={item.status === 'failed'}>
                <LocalPreview item={item} />
                {item.status === 'uploading' && (
                  <span className="absolute inset-0 bg-white/60 flex items-center justify-center">
                    <Loader2 size={20} className="animate-spin text-brand-600" />
                  </span>
                )}
              </Tile>
            </li>
          ))}
        </ul>
      )}

      {queue.messages.length > 0 && (
        <ul role="alert" className="text-xs text-red-600 font-semibold space-y-1 break-words">
          {queue.messages.map((m, i) => <li key={i}>{m}</li>)}
        </ul>
      )}

      {failed.length > 0 && (
        <ul className="space-y-2">
          {failed.map((item) => (
            <li key={item.key} className="flex items-center gap-2 rounded-xl bg-red-50 border border-red-100 pl-3 pr-1 py-1 text-xs">
              <div className="min-w-0 flex-1 py-1">
                <p className="font-bold text-stone-800 truncate">{item.file.name}</p>
                <p className="text-red-600 font-medium break-words leading-snug">{item.error}</p>
              </div>
              {item.canRetry && (
                <button
                  type="button"
                  onClick={() => onRetry(item.key)}
                  disabled={disabled}
                  aria-label={t('reviewUi.picker.retryFile', { name: item.file.name })}
                  className="flex-shrink-0 min-h-[40px] px-2 inline-flex items-center gap-1 font-bold text-stone-800 hover:text-brand-600 disabled:opacity-50"
                >
                  <RotateCw size={13} /> {t('reviewUi.picker.retry')}
                </button>
              )}
            </li>
          ))}
        </ul>
      )}

      {removing && (
        <ConfirmDialog
          title={removing.type === 'video' ? t('reviewUi.picker.removeVideoTitle') : t('reviewUi.picker.removePhotoTitle')}
          text={t('reviewUi.picker.removeText')}
          confirmLabel={t('reviewUi.picker.removeConfirm')}
          busy={removeBusy}
          error={removeError}
          onConfirm={removeExisting}
          onCancel={() => setRemoving(null)}
        />
      )}
    </div>
  );
}
