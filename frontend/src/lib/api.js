// One client for the public Street Zaika API, used by every page and component outside /admin.
//
//   api('/api/cities')                               -> GET, JSON
//   api('/api/auth/login', { method: 'POST', body }) -> JSON body, Bearer token when logged in
//
// Errors are thrown as ApiError { message, status, code, data }. Use errorMessage(err) to turn any
// error (including the contract's machine codes) into a sentence that can be shown to people, in the
// visitor's language (messages: i18n/messages/<lang>/errors.js).

import { getClientLocale, tClient } from '../i18n/translate';
import englishErrors from '../i18n/messages/en/errors';

const PROD_API = 'https://hungry-bird-jye4.onrender.com';
const DEV_API = 'http://127.0.0.1:5000';

// NEXT_PUBLIC_BACKEND_URL is the old name of the same setting; both are inlined at build time.
const CONFIGURED_API = process.env.NEXT_PUBLIC_API_URL || process.env.NEXT_PUBLIC_BACKEND_URL || '';

export const API_URL = (CONFIGURED_API || (process.env.NODE_ENV === 'production' ? PROD_API : DEV_API)).replace(/\/+$/, '');

// Public address of this website (SEO: canonical URLs, sitemap, Open Graph).
export const SITE_URL = (process.env.NEXT_PUBLIC_SITE_URL || 'https://hungry-bird-gamma.vercel.app').replace(/\/+$/, '');

export const TOKEN_KEY = 'hb_token';

export function getToken() {
  if (typeof window === 'undefined') return null;
  try {
    return window.localStorage.getItem(TOKEN_KEY);
  } catch {
    return null;
  }
}

export function setToken(token) {
  if (typeof window === 'undefined') return;
  try {
    if (token) window.localStorage.setItem(TOKEN_KEY, token);
    else window.localStorage.removeItem(TOKEN_KEY);
  } catch {
    /* storage blocked (private mode): the session lasts for this page only */
  }
}

// Fired when the server rejects our stored token (expired, revoked by a password reset, or issued
// before a deploy that changed the token format). AuthContext listens and logs the user out locally.
export const SESSION_EXPIRED_EVENT = 'hb:session-expired';

export class ApiError extends Error {
  constructor(message, { status = 0, code = null, data = null } = {}) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
    this.code = code;
    this.data = data;
  }
}

/**
 * Call the API.
 * @param {string} path  '/api/...' (or an absolute URL)
 * @param {object} opts  method, body (JSON-encoded unless FormData), token (overrides the stored one),
 *                       auth (false = never send a token), timeout (ms), signal, headers
 */
export async function api(path, opts = {}) {
  const { method = 'GET', body, token, auth = true, timeout = 20000, signal, headers = {} } = opts;
  const url = /^https?:\/\//.test(path) ? path : `${API_URL}${path.startsWith('/') ? '' : '/'}${path}`;

  const h = { Accept: 'application/json', ...headers };
  const bearer = token !== undefined ? token : auth ? getToken() : null;
  if (bearer) h.Authorization = `Bearer ${bearer}`;

  let payload;
  if (body !== undefined && body !== null) {
    if (typeof FormData !== 'undefined' && body instanceof FormData) {
      payload = body;
    } else {
      h['Content-Type'] = 'application/json';
      payload = JSON.stringify(body);
    }
  }

  const controller = new AbortController();
  const onAbort = () => controller.abort();
  if (signal) {
    if (signal.aborted) controller.abort();
    else signal.addEventListener('abort', onAbort, { once: true });
  }
  const timer = timeout ? setTimeout(() => controller.abort(), timeout) : null;

  let res;
  try {
    res = await fetch(url, { method, headers: h, body: payload, signal: controller.signal, cache: 'no-store' });
  } catch (e) {
    if (signal?.aborted) throw new ApiError(tClient('errors.requestCancelled'), { code: 'ABORTED' });
    const timedOut = controller.signal.aborted;
    throw new ApiError(
      tClient(timedOut ? 'errors.timeoutShort' : 'errors.networkShort'),
      { code: timedOut ? 'TIMEOUT' : 'NETWORK' }
    );
  } finally {
    if (timer) clearTimeout(timer);
    if (signal) signal.removeEventListener('abort', onAbort);
  }

  return readResponse({ status: res.status, text: await res.text(), bearer, path });
}

// Shared by api() and uploadFile(): parses the body, drops a rejected token, throws ApiError on failure.
function readResponse({ status, text, bearer, path }) {
  let data = null;
  if (text) {
    try {
      data = JSON.parse(text);
    } catch {
      data = null;
    }
  }

  if (status === 401 && bearer) {
    // Only drop the token we actually sent (a newer one may have been stored meanwhile).
    if (getToken() === bearer) setToken(null);
    if (typeof window !== 'undefined') window.dispatchEvent(new CustomEvent(SESSION_EXPIRED_EVENT, { detail: { path } }));
  }

  if (status < 200 || status >= 300 || (data && data.success === false)) {
    const fallback = tClient(
      status === 401 ? 'errors.pleaseLogIn' : status === 413 ? 'errors.fileTooLarge' : status >= 500 ? 'errors.serverError' : 'errors.requestFailed'
    );
    throw new ApiError((data && (data.error || data.message)) || fallback, {
      status,
      code: (data && data.code) || (status === 413 ? 'FILE_TOO_LARGE' : null),
      data,
    });
  }
  return data ?? {};
}

/**
 * POST one file (multipart, field `file`) with upload progress, which fetch() can't report.
 * Resolves / throws exactly like api().
 * @param {object} opts  timeout (ms), signal, onProgress(fraction 0..1)
 */
export function uploadFile(path, file, { timeout = 5 * 60 * 1000, signal, onProgress } = {}) {
  return new Promise((resolve, reject) => {
    if (signal?.aborted) {
      reject(new ApiError(tClient('errors.requestCancelled'), { code: 'ABORTED' }));
      return;
    }
    const bearer = getToken();
    const xhr = new XMLHttpRequest();
    const onAbort = () => xhr.abort();
    const fail = (message, code) => reject(new ApiError(message, { code }));

    xhr.open('POST', `${API_URL}${path}`);
    xhr.timeout = timeout;
    xhr.setRequestHeader('Accept', 'application/json');
    if (bearer) xhr.setRequestHeader('Authorization', `Bearer ${bearer}`);
    xhr.upload.onprogress = (e) => {
      if (e.lengthComputable && e.total > 0) onProgress?.(e.loaded / e.total);
    };
    xhr.onload = () => {
      try {
        resolve(readResponse({ status: xhr.status, text: xhr.responseText, bearer, path }));
      } catch (e) {
        reject(e);
      }
    };
    xhr.onerror = () => fail(tClient('errors.networkShort'), 'NETWORK');
    xhr.ontimeout = () => fail(tClient('errors.timeoutShort'), 'TIMEOUT');
    xhr.onabort = () => fail(tClient('errors.requestCancelled'), 'ABORTED');
    xhr.onloadend = () => signal?.removeEventListener('abort', onAbort);
    signal?.addEventListener('abort', onAbort, { once: true });

    const form = new FormData();
    form.append('file', file, file.name || 'upload');
    xhr.send(form);
  });
}

// Friendly sentences for the contract's machine codes (CONTRACT "Conventions"), per language.
const TRANSLATED_CODES = new Set(Object.keys(englishErrors.codes));
const codeMessage = (code) => (TRANSLATED_CODES.has(code) ? tClient(`errors.codes.${code}`) : null);

// For these the server's own sentence is more specific (e.g. "Please wait 42 seconds…",
// "You have already rated this place today."), so it wins when present — in English, the language
// the server writes in. Other languages get our translated sentence.
const PREFER_SERVER_MESSAGE = new Set([
  'RATE_LIMITED', 'UNSUPPORTED_MEDIA', 'MEDIA_LIMIT', 'VIDEO_TOO_LONG', 'FILE_TOO_LARGE', 'MEDIA_NOT_CONFIGURED',
  'MEDIA_UPLOAD_FAILED',
]);

export function errorMessage(err, overrides = {}) {
  if (!err) return '';
  const code = err.code || (err.status === 429 ? 'RATE_LIMITED' : null);
  if (code && overrides[code]) return overrides[code];
  if (code && PREFER_SERVER_MESSAGE.has(code) && err.message && err.status && getClientLocale() === 'en') return err.message;
  if (code === 'INVALID_CODE' && Number.isFinite(Number(err.data?.attempts_left)) && err.data.attempts_left !== null) {
    const n = Number(err.data.attempts_left);
    return n > 0
      ? `${codeMessage('INVALID_CODE')} ${tClient('errors.triesLeft', { count: n })}`
      : codeMessage('TOO_MANY_ATTEMPTS');
  }
  const known = code && codeMessage(code);
  if (known) return known;
  if (overrides.default && (!err.message || err.status >= 500 || !err.status)) return overrides.default;
  // The server writes English; for other languages a translated sentence beats an English one.
  if (err.status >= 500 && getClientLocale() !== 'en') return tClient('errors.generic');
  return err.message || overrides.default || tClient('errors.generic');
}

// Only allow same-site relative paths as post-login destinations (no open redirects).
export function safeNext(value, fallback = '/') {
  if (typeof value !== 'string' || !value.startsWith('/') || value.startsWith('//') || value.startsWith('/\\')) return fallback;
  return value;
}

// `label` is read at render time, so it follows the visitor's language.
export const PASSWORD_RULES = [
  { id: 'len', get label() { return tClient('errors.password.len'); }, test: (p) => p.length >= 8 },
  { id: 'letter', get label() { return tClient('errors.password.letter'); }, test: (p) => /[A-Za-z]/.test(p) },
  { id: 'digit', get label() { return tClient('errors.password.digit'); }, test: (p) => /\d/.test(p) },
];

export const isStrongPassword = (p) => PASSWORD_RULES.every((r) => r.test(p || ''));
