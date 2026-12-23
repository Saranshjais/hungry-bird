"use client";

// One review in the vendor's list: text, photo / video thumbnails, and Edit / Delete (own review) or Report.

import { useState } from 'react';
import { Flag, Pencil, Trash2 } from 'lucide-react';
import { api, errorMessage } from '../../lib/api';
import ConfirmDialog from './ConfirmDialog';
import MediaThumb from './MediaThumb';
import StarRow from './StarRow';
import { readyMedia } from './reviewMedia';
import { useT } from '../../i18n/LanguageProvider';

const actionCls = 'inline-flex items-center gap-1 text-xs font-bold text-stone-500 min-h-[40px] pr-3 disabled:opacity-50';

export default function ReviewItem({ review: r, canManage, busy, onOpenMedia, onEdit, onDeleted, onReport }) {
  const [confirming, setConfirming] = useState(false);
  const [deleting, setDeleting] = useState(false);
  const [error, setError] = useState('');
  const t = useT();
  const author = r.author_name || t('reviewUi.anonymous');
  const ready = readyMedia(r);
  const media = (r.media || []).filter((m) => m.status !== 'failed' || r.is_mine);
  const failed = r.is_mine && media.some((m) => m.status === 'failed');

  const remove = async () => {
    setDeleting(true);
    setError('');
    try {
      onDeleted(r, await api(`/api/reviews/${r.id}`, { method: 'DELETE' }));
    } catch (e) {
      setError(errorMessage(e, { default: t('reviewUi.item.deleteFailed') }));
      setDeleting(false);
    }
  };

  return (
    <div className="panel bg-white p-4">
      <div className="flex items-center justify-between gap-3 mb-2">
        <span className="font-bold text-stone-900 text-sm min-w-0 truncate">
          {author}{r.is_mine && <span className="ml-1.5 text-[10px] font-bold text-brand-600 bg-brand-50 px-1.5 py-0.5 rounded">{t('reviewUi.item.you')}</span>}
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
                label={m.type === 'video'
                  ? t('reviewUi.item.openVideo', { n: ready.indexOf(m) + 1, total: ready.length, author })
                  : t('reviewUi.item.openPhoto', { n: ready.indexOf(m) + 1, total: ready.length, author })}
                onOpen={() => onOpenMedia(ready.map((item) => ({ media: item, review: r })), ready.indexOf(m))}
              />
            </li>
          ))}
        </ul>
      )}
      {failed && (
        <p className="text-xs text-red-600 font-semibold mt-2">
          {t('reviewUi.item.processFailed')}
        </p>
      )}

      {canManage && (
        <div className="flex gap-2 mt-1 -mb-2">
          <button type="button" onClick={onEdit} className={`${actionCls} hover:text-brand-600`}><Pencil size={12} /> {t('reviewUi.item.edit')}</button>
          <button type="button" onClick={() => setConfirming(true)} disabled={busy} className={`${actionCls} hover:text-red-600`}><Trash2 size={12} /> {t('common.delete')}</button>
        </div>
      )}
      {!r.is_mine && typeof r.id === 'number' && (
        <button
          type="button"
          onClick={() => onReport(r)}
          className="mt-1 -mb-2 inline-flex items-center gap-1 text-[11px] font-bold text-stone-400 hover:text-red-500 min-h-[40px] pr-3"
        >
          <Flag size={11} /> {t('reviewUi.report')}
        </button>
      )}

      {confirming && (
        <ConfirmDialog
          title={t('reviewUi.item.deleteTitle')}
          text={r.media?.length ? t('reviewUi.item.deleteTextMedia') : t('reviewUi.item.deleteText')}
          confirmLabel={t('common.delete')}
          busy={deleting}
          error={error}
          onConfirm={remove}
          onCancel={() => { setConfirming(false); setError(''); }}
        />
      )}
    </div>
  );
}
