"use client";

// Post or update a review. The review is saved first, then its photos / video go up one at a time,
// so a file that fails never loses the review.

import { useEffect, useRef, useState } from 'react';
import Link from 'next/link';
import { motion, AnimatePresence } from 'motion/react';
import { Camera, Check, Loader2, LogIn, MessageCircle, Star } from 'lucide-react';
import { api, errorMessage } from '../../lib/api';
import { useAuth } from '../../context/AuthContext';
import { useConfig } from '../../context/ConfigContext';
import { loginHref } from '../RequireAuth';
import ReviewMediaPicker from './ReviewMediaPicker';
import { plural } from './reviewMedia';
import { useLeaveWarning, useMediaQueue } from './useMediaQueue';

const NO_MEDIA = [];

/**
 * onSubmitted({ avg_rating, total_ratings, review }), onMediaAdded(reviewId, media),
 * onMediaRemoved(reviewId, mediaId), onBusyChange(boolean)
 */
export default function ReviewForm({ vendorId, myReview, onSubmitted, onMediaAdded, onMediaRemoved, onBusyChange }) {
  const { user } = useAuth();
  const { allowGuestReviews, reviewMedia } = useConfig();
  const [selectedStar, setSelectedStar] = useState(myReview ? Math.round(myReview.rating_value) : 0);
  const [reviewText, setReviewText] = useState(myReview?.review_text || "");
  const [authorName, setAuthorName] = useState("");
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [error, setError] = useState(null);
  const [saved, setSaved] = useState(false);
  const [uploadNotice, setUploadNotice] = useState(null); // { text, login }
  const inFlight = useRef(false); // state updates are too slow to stop a double tap
  const next = `/vendor/${vendorId}`;

  const existing = myReview?.media || NO_MEDIA;
  const queue = useMediaQueue({ limits: reviewMedia, existing, onUploaded: onMediaAdded });
  const uploading = queue.progress !== null;
  useLeaveWarning(uploading);
  useEffect(() => { onBusyChange?.(isSubmitting); }, [isSubmitting, onBusyChange]);

  // My review was deleted from the list above: start again with an empty form.
  const hadReview = useRef(!!myReview);
  const { clear } = queue;
  useEffect(() => {
    if (hadReview.current && !myReview) {
      setSelectedStar(0);
      setReviewText("");
      setSaved(false);
      setUploadNotice(null);
      clear();
    }
    hadReview.current = !!myReview;
  }, [myReview, clear]);

  if (!user && !allowGuestReviews) {
    return (
      <div className="panel bg-white p-5 sm:p-6 text-center">
        <h3 className="font-extrabold text-stone-900 text-base mb-2 flex items-center justify-center gap-2">
          <MessageCircle size={18} className="text-brand-500" /> Rate this stall
        </h3>
        <p className="text-sm text-stone-500 mb-4">Log in to rate and review stalls.</p>
        <Link href={loginHref(next)} className="btn-primary"><LogIn size={15} /> Log in to review</Link>
      </div>
    );
  }

  const uploadFiles = async (reviewId, onlyKey) => {
    setUploadNotice(null);
    const { failed, error: stoppedBy } = await queue.upload(reviewId, onlyKey);
    if (stoppedBy?.status === 401) {
      setUploadNotice({ text: 'Your review is posted, but your session ended before the files were uploaded.', login: true });
    } else if (failed > 0) {
      setUploadNotice({ text: `Your review is posted, but ${plural(failed, 'file')} didn't upload. Try again or remove ${failed === 1 ? 'it' : 'them'}.` });
    } else {
      setSaved(true);
    }
  };

  // One thing at a time: a submit or a retry.
  const exclusively = async (work) => {
    if (inFlight.current) return;
    inFlight.current = true;
    setIsSubmitting(true);
    setError(null);
    setSaved(false);
    try {
      await work();
    } catch (e) {
      setError(e);
    } finally {
      inFlight.current = false;
      setIsSubmitting(false);
    }
  };

  const submit = () => exclusively(async () => {
    if (!selectedStar) return;
    const data = await api(`/api/vendors/${vendorId}/rate`, {
      method: 'POST',
      body: {
        rating: selectedStar,
        review_text: reviewText.trim(),
        ...(user ? {} : { author_name: authorName.trim() }),
      },
    });
    onSubmitted({
      avg_rating: data.avg_rating,
      total_ratings: data.total_ratings,
      review: data.review || {
        id: `local-${Date.now()}`,
        rating_value: selectedStar,
        review_text: reviewText.trim(),
        author_name: user ? user.name : authorName.trim() || 'Anonymous',
        is_mine: !!user,
        created_at: new Date().toISOString(),
      },
    });
    if (user && data.review && queue.items.length > 0) {
      await uploadFiles(data.review.id);
      return;
    }
    setUploadNotice(null);
    setSaved(true);
    if (!user) {
      setSelectedStar(0);
      setReviewText("");
      setAuthorName("");
    }
  });

  const retry = (key) => exclusively(() => uploadFiles(myReview.id, key));

  const { progress } = queue;
  const percent = progress ? Math.round(progress.fraction * 100) : 0;

  return (
    <div className="panel bg-white p-5 sm:p-6">
      <h3 className="font-extrabold text-stone-900 text-base mb-1 flex items-center gap-2">
        <MessageCircle size={18} className="text-brand-500" /> {myReview ? 'Update your review' : 'Rate this stall'}
      </h3>
      {myReview && <p className="text-xs text-stone-500 mb-3">You've reviewed this stall — posting again updates your review.</p>}
      <div className="flex items-center -ml-[7px] mb-3 mt-2" role="radiogroup" aria-label="Your rating">
        {[1, 2, 3, 4, 5].map(star => (
          <button
            key={star}
            type="button"
            role="radio"
            aria-checked={selectedStar === star}
            aria-label={`${star} star${star > 1 ? 's' : ''}`}
            onClick={() => setSelectedStar(star)}
            className="p-[7px] transition-transform hover:scale-110 active:scale-95"
          >
            <Star
              size={26}
              className={star <= selectedStar ? "text-amber-500" : "text-stone-300"}
              fill={star <= selectedStar ? "#f59e0b" : "transparent"}
            />
          </button>
        ))}
      </div>

      <AnimatePresence>
        {selectedStar > 0 && (
          <motion.div
            initial={{ height: 0, opacity: 0 }}
            animate={{ height: 'auto', opacity: 1 }}
            exit={{ height: 0, opacity: 0 }}
            className="overflow-hidden flex flex-col gap-2.5"
          >
            {!user && (
              <input
                type="text"
                placeholder="Your name (optional)"
                maxLength={100}
                value={authorName}
                onChange={e => setAuthorName(e.target.value)}
                className="w-full text-sm p-3 border border-stone-200 rounded-xl outline-none focus:border-brand-500 transition-colors"
              />
            )}
            <textarea
              placeholder="What did you order? How was it?"
              maxLength={1000}
              value={reviewText}
              onChange={e => setReviewText(e.target.value)}
              className="w-full text-sm p-3 border border-stone-200 rounded-xl outline-none focus:border-brand-500 min-h-[80px] resize-none transition-colors"
            />
            {reviewMedia.enabled && user && (
              <ReviewMediaPicker
                limits={reviewMedia}
                queue={queue}
                reviewId={myReview?.id}
                existing={existing}
                disabled={isSubmitting}
                onRetry={retry}
                onRemoved={onMediaRemoved}
              />
            )}
            {reviewMedia.enabled && !user && (
              <Link href={loginHref(next)} className="self-start min-h-[40px] inline-flex items-center gap-2 text-sm font-bold text-brand-600 hover:text-brand-700">
                <Camera size={16} /> Log in to add photos or video
              </Link>
            )}
            {error && (
              <p className="text-xs text-red-500 font-semibold">
                {error.status === 401 ? (
                  <>Please <Link href={loginHref(next)} className="underline">log in</Link> to post a review.</>
                ) : (
                  errorMessage(error, { default: "Couldn't submit your review. Please try again." })
                )}
              </p>
            )}
            {uploadNotice && (uploadNotice.login || queue.items.length > 0) && (
              <p role="status" className="text-xs text-amber-700 font-semibold">
                {uploadNotice.text}
                {uploadNotice.login && <> <Link href={loginHref(next)} className="underline">Log in</Link> to add them.</>}
              </p>
            )}
            {!user && (
              <p className="text-[11px] text-stone-400">
                Posting as a guest. <Link href={loginHref(next)} className="font-bold text-stone-600 underline">Log in</Link> to post under your name.
              </p>
            )}
            {progress && (
              <div className="flex items-center gap-3">
                <div className="min-w-0 flex-1">
                  <p className="text-xs font-bold text-stone-700 mb-1">
                    <span role="status">Uploading {progress.current} of {progress.total}</span>
                    <span className="text-stone-500 font-semibold tabular-nums"> · {percent < 100 ? `${percent}%` : 'finishing…'}</span>
                  </p>
                  <div role="progressbar" aria-label="Upload progress" aria-valuemin={0} aria-valuemax={100} aria-valuenow={percent} className="h-1.5 rounded-full bg-stone-200 overflow-hidden">
                    <div className="h-full bg-brand-500 transition-[width] duration-200" style={{ width: `${percent}%` }} />
                  </div>
                </div>
                <button type="button" onClick={queue.stop} className="flex-shrink-0 min-h-[40px] px-2 text-xs font-bold text-stone-500 hover:text-red-600">Stop</button>
              </div>
            )}
            <button
              onClick={submit}
              disabled={isSubmitting || queue.checking}
              className="btn-orange justify-center mt-1 disabled:opacity-60 disabled:pointer-events-none"
            >
              {isSubmitting ? <><Loader2 size={16} className="animate-spin" /> {uploading ? 'Uploading…' : 'Posting…'}</> : myReview ? 'Update Review' : 'Submit Review'}
            </button>
          </motion.div>
        )}
      </AnimatePresence>
      {/* Outside the part above: it closes again once a guest's review is posted. */}
      {saved && <p role="status" className="mt-3 text-xs text-emerald-600 font-semibold flex items-center gap-1"><Check size={13} /> Thanks — your review is posted.</p>}
    </div>
  );
}
