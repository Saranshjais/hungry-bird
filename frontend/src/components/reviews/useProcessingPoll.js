"use client";

// Refreshes reviews whose videos are still being converted: every 5 s, for at most 3 minutes per file,
// and only while the page is visible.

import { useEffect, useRef } from 'react';
import { fetchReviewMedia } from './reviewMedia';

const EVERY_MS = 5000;
const MAX_POLLS = 36; // 3 minutes

/** @param {Function} onResult (reviewId, askedIds, media) */
export function useProcessingPoll(reviews, onResult) {
  const polls = useRef(new Map()); // media id -> times asked
  const waiting = reviews
    .filter((r) => typeof r.id === 'number')
    .flatMap((r) => (r.media || []).filter((m) => m.status === 'processing').map((m) => `${r.id}:${m.id}`))
    .join(',');
  const onResultRef = useRef(onResult);
  useEffect(() => { onResultRef.current = onResult; });

  useEffect(() => {
    if (!waiting) return undefined;
    let timer = null;
    let stopped = false;
    let running = false;
    const pairs = waiting.split(',').map((p) => p.split(':').map(Number));

    const schedule = (ms) => {
      clearTimeout(timer);
      timer = setTimeout(tick, ms);
    };
    async function tick() {
      if (stopped || running || document.hidden) return; // visibilitychange starts it again
      const byReview = new Map();
      for (const [reviewId, mediaId] of pairs) {
        const n = polls.current.get(mediaId) || 0;
        if (n >= MAX_POLLS) continue;
        polls.current.set(mediaId, n + 1);
        byReview.set(reviewId, [...(byReview.get(reviewId) || []), mediaId]);
      }
      if (byReview.size === 0) return;
      running = true;
      await Promise.all([...byReview].map(([reviewId, ids]) =>
        fetchReviewMedia(reviewId)
          .then((media) => { if (!stopped) onResultRef.current(reviewId, ids, media); })
          .catch(() => {}) // try again on the next round
      ));
      running = false;
      if (!stopped) schedule(EVERY_MS);
    }
    const onVisible = () => { if (!document.hidden) schedule(EVERY_MS); };

    schedule(EVERY_MS);
    document.addEventListener('visibilitychange', onVisible);
    return () => {
      stopped = true;
      clearTimeout(timer);
      document.removeEventListener('visibilitychange', onVisible);
    };
  }, [waiting]);
}
