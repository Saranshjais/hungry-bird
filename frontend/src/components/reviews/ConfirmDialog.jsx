"use client";

// Small yes / no question. The native modal <dialog> handles the focus trap, Escape and focus return.

import { useEffect, useRef } from 'react';
import { Loader2 } from 'lucide-react';
import { useT } from '../../i18n/LanguageProvider';

export default function ConfirmDialog({ title, text, confirmLabel, busy = false, error = '', onConfirm, onCancel }) {
  const ref = useRef(null);
  const t = useT();

  useEffect(() => {
    const dialog = ref.current;
    dialog.showModal();
    return () => dialog.close();
  }, []);

  return (
    <dialog
      ref={ref}
      aria-labelledby="confirm-title"
      onCancel={(e) => {
        e.preventDefault();
        if (!busy) onCancel();
      }}
      onMouseDown={(e) => e.target === e.currentTarget && !busy && onCancel()}
      className="m-auto w-[calc(100%-2rem)] max-w-sm rounded-3xl p-0 shadow-2xl backdrop:bg-black/50"
    >
      <div className="p-5 sm:p-6">
        <h2 id="confirm-title" className="text-lg font-extrabold text-stone-900 mb-2">{title}</h2>
        <p className="text-sm text-stone-500">{text}</p>
        {error && <p role="alert" className="text-xs text-red-600 font-semibold mt-3">{error}</p>}
        <div className="flex gap-2 mt-5">
          <button type="button" onClick={onCancel} disabled={busy} className="btn-ghost flex-1 !px-3">{t('reviewUi.keep')}</button>
          <button
            type="button"
            onClick={onConfirm}
            disabled={busy}
            className="flex-1 min-h-[48px] px-3 rounded-full text-sm font-bold text-white bg-red-600 hover:bg-red-700 disabled:opacity-60 inline-flex items-center justify-center"
          >
            {busy ? <Loader2 size={16} className="animate-spin" /> : confirmLabel}
          </button>
        </div>
      </div>
    </dialog>
  );
}
