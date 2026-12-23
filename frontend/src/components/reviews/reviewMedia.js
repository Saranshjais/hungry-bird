// Helpers for photos and videos on reviews. The server checks every file again and has the final say;
// the checks here only save people from waiting for an upload that would be refused.

import { api, uploadFile } from '../../lib/api';
import { tClient } from '../../i18n/translate';

export const ACCEPT =
  'image/jpeg,image/png,image/webp,image/heic,image/heif,.heic,.heif,video/mp4,video/quicktime,video/webm,.mov';

const KIND_BY_TYPE = {
  'image/jpeg': 'image',
  'image/png': 'image',
  'image/webp': 'image',
  'image/heic': 'image',
  'image/heif': 'image',
  'video/mp4': 'video',
  'video/quicktime': 'video',
  'video/webm': 'video',
};
// Many systems report no type at all for HEIC and MOV files.
const KIND_BY_EXT = {
  jpg: 'image', jpeg: 'image', png: 'image', webp: 'image', heic: 'image', heif: 'image',
  mp4: 'video', mov: 'video', webm: 'video',
};

export function fileKind(file) {
  const ext = (file.name || '').split('.').pop().toLowerCase();
  return KIND_BY_TYPE[(file.type || '').toLowerCase()] || KIND_BY_EXT[ext] || null;
}

function formatBytes(bytes) {
  const mb = bytes / (1024 * 1024);
  if (mb < 1) return `${Math.max(1, Math.round(bytes / 1024))} KB`;
  return `${mb >= 10 || Number.isInteger(mb) ? Math.round(mb) : mb.toFixed(1)} MB`;
}

export function formatDuration(seconds) {
  if (!Number.isFinite(seconds) || seconds <= 0) return '';
  const s = Math.max(1, Math.round(seconds));
  return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`;
}

// Type and size check. Returns { kind } or { error }. Runs in the browser only (file picker).
export function checkFile(file, limits) {
  const kind = fileKind(file);
  const name = `"${file.name}"`;
  if (!kind) return { error: tClient('reviewUi.file.unsupported', { name }) };
  if (!file.size) return { error: tClient('reviewUi.file.empty', { name }) };
  const max = kind === 'video' ? limits.maxVideoBytes : limits.maxPhotoBytes;
  if (file.size > max) {
    const size = formatBytes(max);
    return { error: kind === 'video' ? tClient('reviewUi.file.videoTooLarge', { name, size }) : tClient('reviewUi.file.photoTooLarge', { name, size }) };
  }
  return { kind };
}

// Video length in seconds, or null when this browser can't read the file.
export function readVideoDuration(url) {
  return new Promise((resolve) => {
    const video = document.createElement('video');
    const done = (value) => {
      clearTimeout(timer);
      video.onloadedmetadata = null;
      video.onerror = null;
      video.removeAttribute('src');
      video.load();
      resolve(Number.isFinite(value) && value > 0 ? value : null);
    };
    const timer = setTimeout(() => done(null), 5000);
    video.preload = 'metadata';
    video.muted = true;
    video.onloadedmetadata = () => done(video.duration);
    video.onerror = () => done(null);
    video.src = url;
  });
}

const mediaPath = (reviewId) => `/api/reviews/${reviewId}/media`;

export const fetchReviewMedia = (reviewId) =>
  api(mediaPath(reviewId)).then((d) => (Array.isArray(d.media) ? d.media : []));

export const deleteReviewMedia = (reviewId, mediaId) => api(`${mediaPath(reviewId)}/${mediaId}`, { method: 'DELETE' });

const LOST_ANSWER = new Set(['NETWORK', 'TIMEOUT', 'ABORTED']);

// The connection dropped, or a proxy answered instead of our server (a 5xx without a code), so the
// file may or may not have arrived.
export const isLostAnswer = (err) => LOST_ANSWER.has(err.code) || (err.status >= 500 && !err.code);

const findArrived = (reviewId, kind, knownIds) =>
  fetchReviewMedia(reviewId)
    .then((list) => list.find((m) => m.type === kind && !knownIds.has(m.id)))
    .catch(() => undefined);

/**
 * Upload one file to a review and return its media object.
 * After a lost answer we look on the server first (right away, and again before a retry); otherwise
 * trying again would add the same photo twice.
 * @param {Set} knownIds  media ids the review already had
 */
export async function uploadReviewMedia(reviewId, item, { knownIds, signal, onProgress }) {
  if (item.lost) {
    const arrived = await findArrived(reviewId, item.kind, knownIds);
    if (arrived) return arrived;
  }
  try {
    const data = await uploadFile(mediaPath(reviewId), item.file, {
      timeout: (item.kind === 'video' ? 10 : 4) * 60 * 1000,
      signal,
      onProgress,
    });
    return data.media;
  } catch (err) {
    const arrived = isLostAnswer(err) && (await findArrived(reviewId, item.kind, knownIds));
    if (arrived) return arrived;
    throw err;
  }
}

// Failed videos don't use up a place: the server replaces them with the next one.
export const usedPlaces = (media, type) => media.filter((m) => m.type === type && m.status !== 'failed').length;

export const readyMedia = (review) => (review.media || []).filter((m) => m.status === 'ready' && m.url);

// Every ready photo / video of a vendor's reviews, newest first (ids only ever grow).
export const vendorMediaItems = (reviews) =>
  reviews
    .flatMap((review) => readyMedia(review).map((media) => ({ media, review })))
    .sort((a, b) => b.media.id - a.media.id);
