"use client";

// One review in the vendor's list: text, photo / video thumbnails, and Edit / Delete (own review) or Report.

import { useState } from 'react';
import { Flag, Pencil, Trash2 } from 'lucide-react';
import { api, errorMessage } from '../../lib/api';
import ConfirmDialog from './ConfirmDialog';
import MediaThumb from './MediaThumb';
import StarRow from './StarRow';
import { readyMedia } from './reviewMedia';

const actionCls = 'inline-flex items-center gap-1 text-xs font-bold text-stone-500 min-h-[40px] pr-3 disabled:opacity-50';

export default function ReviewItem({ review: r, canManage, busy, onOpenMedia, onEdit, onDeleted, onReport }) {
  const [confirming, setConfirming] = useState(false);
  const [deleting, setDeleting] = useState(false);
  const [error, setError] = useState('');
  const author = r.author_name || 'Anonymous';
  const ready = readyMedia(r);
  const media = (r.media || []).filter((m) => m.status !== 'failed' || r.is_mine);
  const failed = r.is_mine && media.some((m) => m.status === 'failed');

  const remove = async () => {
    setDeleting(true);
    setError('');
    try {
      onDeleted(r, await api(`/api/reviews/${r.id}`, { method: 'DELETE' }));
    } catch (e) {
      setError(errorMessage(e, { default: "We couldn't delete your review. Please try again." }));
      setDeleting(false);
    }
  };

  return (
    <div className="panel bg-white p-4">
      <div className="flex items-center justify-between gap-3 mb-2">
        <span className="font-bold text-stone-900 text-sm min-w-0 truncate">
          {author}{r.is_mine && <span className="ml-1.5 text-[10px] font-bold text-brand-600 bg-brand-50 px-1.5 py-0.5 rounded">You</span>}
        </span>
        <StarRow value={r.rating_value} size={13} />
      </div>
      {r.review_text && <p className="text-stone-500 text-sm leading-relaxed break-words">{r.review_text}</p>}

      {media.length > 0 && (
        <ul className="grid grid-cols-4 sm:grid-cols-6 gap-2 mt-3">
          {media.map((m) => (
            <li key={m.id} className="min-w-0">
              <MediaThumb
                media={m}
                label={`Open ${m.type === 'video' ? 'video' : 'photo'} ${ready.indexOf(m) + 1} of ${ready.length} by ${author}`}
                onOpen={() => onOpenMedia(ready.map((item) => ({ media: item, review: r })), ready.indexOf(m))}
              />
            </li>
          ))}
        </ul>
      )}
      {failed && (
        <p className="text-xs text-red-600 font-semibold mt-2">
          A file couldn&apos;t be processed. Only you can see this. Edit your review to remove it or add another one.
        </p>
      )}

      {canManage && (
        <div className="flex gap-2 mt-1 -mb-2">
          <button type="button" onClick={onEdit} className={`${actionCls} hover:text-brand-600`}><Pencil size={12} /> Edit</button>
          <button type="button" onClick={() => setConfirming(true)} disabled={busy} className={`${actionCls} hover:text-red-600`}><Trash2 size={12} /> Delete</button>
        </div>
      )}
      {!r.is_mine && typeof r.id === 'number' && (
        <button
          type="button"
          onClick={() => onReport(r)}
          className="mt-1 -mb-2 inline-flex items-center gap-1 text-[11px] font-bold text-stone-400 hover:text-red-500 min-h-[40px] pr-3"
        >
          <Flag size={11} /> Report
        </button>
      )}

      {confirming && (
        <ConfirmDialog
          title="Delete your review?"
          text={r.media?.length ? 'Your rating, comment, photos and videos will be removed. This can’t be undone.' : 'Your rating and comment will be removed. This can’t be undone.'}
          confirmLabel="Delete"
          busy={deleting}
          error={error}
          onConfirm={remove}
          onCancel={() => { setConfirming(false); setError(''); }}
        />
      )}
    </div>
  );
}
