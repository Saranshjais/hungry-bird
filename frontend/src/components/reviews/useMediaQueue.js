"use client";

// Files picked for a review but not uploaded yet: checks them against the limits, holds their
// previews, and uploads them one at a time once the review itself is saved.

import { useCallback, useEffect, useRef, useState } from 'react';
import { errorMessage } from '../../lib/api';
import { useT } from '../../i18n/LanguageProvider';
import { checkFile, isLostAnswer, readVideoDuration, uploadReviewMedia, usedPlaces } from './reviewMedia';

// Trying the same file again can't help with these.
const PERMANENT = new Set(['UNSUPPORTED_MEDIA', 'VIDEO_TOO_LONG', 'FILE_TOO_LARGE']);
// The next file would fail the same way, so stop instead of making people wait for each one.
const STOPS_QUEUE = new Set([
  'UNAUTHORIZED', 'FORBIDDEN', 'ACCOUNT_SUSPENDED', 'NOT_FOUND', 'PREMIUM_REQUIRED', 'MEDIA_NOT_CONFIGURED',
  'RATE_LIMITED', 'NETWORK', 'TIMEOUT',
]);

const sameFile = (a, b) => a.name === b.name && a.size === b.size && a.lastModified === b.lastModified;

let nextKey = 1;

/**
 * @param {object} limits    config.reviewMedia
 * @param {Array}  existing  media already on my review; it counts toward the limits
 * @param {Function} onUploaded (reviewId, media)
 */
export function useMediaQueue({ limits, existing, onUploaded }) {
  const t = useT();
  // item: { key, file, kind, url, duration, status: 'waiting' | 'uploading' | 'failed', error, canRetry, lost }
  const [items, setItems] = useState([]);
  const [messages, setMessages] = useState([]);
  const [checking, setChecking] = useState(false);
  const [progress, setProgress] = useState(null); // { current, total, fraction }
  // The refs are the live values for code that continues after an await.
  const itemsRef = useRef(items);
  const existingRef = useRef(existing);
  const abortRef = useRef(null);
  useEffect(() => { existingRef.current = existing; }, [existing]);

  const commit = useCallback((next) => {
    itemsRef.current = next;
    setItems(next);
  }, []);
  const patch = useCallback(
    (key, changes) => commit(itemsRef.current.map((i) => (i.key === key ? { ...i, ...changes } : i))),
    [commit]
  );
  const remove = useCallback((key) => {
    const item = itemsRef.current.find((i) => i.key === key);
    if (item) URL.revokeObjectURL(item.url);
    commit(itemsRef.current.filter((i) => i.key !== key));
    setMessages([]);
  }, [commit]);
  const clear = useCallback(() => {
    itemsRef.current.forEach((i) => URL.revokeObjectURL(i.url));
    commit([]);
    setMessages([]);
  }, [commit]);

  useEffect(() => () => {
    abortRef.current?.abort();
    itemsRef.current.forEach((i) => URL.revokeObjectURL(i.url));
    itemsRef.current = [];
  }, []);

  const addFiles = async (files) => {
    const problems = [];
    const skipped = { image: 0, video: 0 };
    setChecking(true);
    for (const file of files) {
      if (itemsRef.current.some((i) => sameFile(i.file, file))) continue;
      const { kind, error } = checkFile(file, limits);
      if (error) {
        problems.push(error);
        continue;
      }
      const max = kind === 'video' ? limits.maxVideos : limits.maxPhotos;
      if (usedPlaces(existingRef.current, kind) + itemsRef.current.filter((i) => i.kind === kind).length >= max) {
        skipped[kind] += 1;
        continue;
      }
      const url = URL.createObjectURL(file);
      const duration = kind === 'video' ? await readVideoDuration(url) : null;
      // A second of slack: phones save a "60 second" clip as 60.1 s. The server decides.
      if (duration && duration > limits.maxVideoSeconds + 1) {
        URL.revokeObjectURL(url);
        problems.push(t('reviewUi.file.tooLong', { name: file.name, seconds: Math.round(duration), max: limits.maxVideoSeconds }));
        continue;
      }
      commit([...itemsRef.current, { key: nextKey++, file, kind, url, duration, status: 'waiting', error: '', canRetry: true }]);
    }
    if (skipped.image) {
      problems.push(`${t('reviewUi.file.limit', { max: t('reviewUi.file.photos', { count: limits.maxPhotos }) })} ${t('reviewUi.file.skippedPhotos', { count: skipped.image })}`);
    }
    if (skipped.video) {
      problems.push(`${t('reviewUi.file.limit', { max: t('reviewUi.file.videos', { count: limits.maxVideos }) })} ${t('reviewUi.file.skippedVideos', { count: skipped.video })}`);
    }
    setMessages(problems);
    setChecking(false);
  };

  // Upload everything that is waiting (or failed but worth another try), or only `onlyKey`.
  // Returns { failed, error }: how many files are still here, and the error that stopped the queue.
  const upload = async (reviewId, onlyKey = null) => {
    const keys = itemsRef.current
      .filter((i) => (onlyKey === null ? i.canRetry : i.key === onlyKey))
      .map((i) => i.key);
    if (keys.length === 0 || abortRef.current) return { failed: itemsRef.current.length, error: null };

    const controller = new AbortController();
    abortRef.current = controller;
    const knownIds = new Set(existingRef.current.map((m) => m.id));
    let stoppedBy = null;
    setMessages([]);
    keys.forEach((key) => patch(key, { status: 'waiting', error: '' }));

    for (let n = 0; n < keys.length; n += 1) {
      const item = itemsRef.current.find((i) => i.key === keys[n]);
      if (!item) continue;
      const step = { current: n + 1, total: keys.length };
      setProgress({ ...step, fraction: 0 });
      patch(item.key, { status: 'uploading' });
      try {
        const media = await uploadReviewMedia(reviewId, item, {
          knownIds,
          signal: controller.signal,
          onProgress: (fraction) => setProgress({ ...step, fraction }),
        });
        if (media) {
          knownIds.add(media.id);
          onUploaded(reviewId, media);
        }
        remove(item.key);
      } catch (err) {
        if (err.code === 'ABORTED') {
          patch(item.key, { status: 'waiting', lost: true });
          break;
        }
        const failure = {
          status: 'failed',
          error: errorMessage(err, { default: t('reviewUi.file.uploadFailed') }),
          canRetry: !PERMANENT.has(err.code),
        };
        patch(item.key, { ...failure, lost: isLostAnswer(err) });
        if (err.status === 401 || STOPS_QUEUE.has(err.code)) {
          stoppedBy = err;
          keys.slice(n + 1).forEach((key) => patch(key, failure));
          break;
        }
      }
    }
    abortRef.current = null;
    setProgress(null);
    return { failed: itemsRef.current.length, error: stoppedBy };
  };

  return {
    items, messages, checking, progress, addFiles, remove, clear, upload,
    stop: () => abortRef.current?.abort(),
  };
}

// While files are uploading, ask before a reload, tab close or a click on a link would cancel them.
export function useLeaveWarning(active) {
  const t = useT();
  useEffect(() => {
    if (!active) return undefined;
    const onUnload = (e) => {
      e.preventDefault();
      e.returnValue = ''; // older browsers
    };
    const onClick = (e) => {
      const link = e.target.closest?.('a[href]');
      if (!link || link.target === '_blank' || e.button !== 0 || e.ctrlKey || e.metaKey || e.shiftKey) return;
      if (!/^https?:$/.test(link.protocol)) return; // tel:, mailto:
      if (!window.confirm(t('reviewUi.file.leaveWarning'))) {
        e.preventDefault();
        e.stopPropagation();
      }
    };
    window.addEventListener('beforeunload', onUnload);
    window.addEventListener('click', onClick, true);
    return () => {
      window.removeEventListener('beforeunload', onUnload);
      window.removeEventListener('click', onClick, true);
    };
  }, [active, t]);
}
