// Premium helpers (CONTRACT §3, §7). Nothing premium is shown unless config.premium.enabled.

import { tClient } from '../i18n/translate';

export const premiumEnabled = (config) => !!(config && config.premium && config.premium.enabled);

// is_premium on the user is independent of the admin switch (CONTRACT §1).
export const isPremiumUser = (user, config) => premiumEnabled(config) && !!(user && user.is_premium);

// "1 year", "6 months", "2 weeks", "10 days". Components pass their `t` (useT) so the words follow
// the visitor's language.
export function formatDuration(days, t = tClient) {
  const d = Number(days) || 0;
  if (!d) return '';
  if (d % 365 === 0) return t('vendor.duration.years', { count: d / 365 });
  if (d % 30 === 0) return t('vendor.duration.months', { count: d / 30 });
  if (d % 7 === 0) return t('vendor.duration.weeks', { count: d / 7 });
  return t('vendor.duration.days', { count: d });
}

export function formatPaise(paise) {
  const n = Number(paise);
  if (!Number.isFinite(n)) return '';
  const rupees = n / 100;
  return `₹${Number.isInteger(rupees) ? rupees : rupees.toFixed(2)}`;
}

const CHECKOUT_SRC = 'https://checkout.razorpay.com/v1/checkout.js';
let loader = null;

// Loads Razorpay Standard Checkout on demand (only when someone presses Buy).
export function loadRazorpay(timeoutMs = 20000) {
  if (typeof window === 'undefined') return Promise.reject(new Error('no window'));
  if (window.Razorpay) return Promise.resolve(window.Razorpay);
  if (loader) return loader;
  loader = new Promise((resolve, reject) => {
    const script = document.createElement('script');
    script.src = CHECKOUT_SRC;
    script.async = true;
    const timer = setTimeout(() => {
      loader = null;
      reject(new Error('timeout'));
    }, timeoutMs);
    script.onload = () => {
      clearTimeout(timer);
      if (window.Razorpay) resolve(window.Razorpay);
      else {
        loader = null;
        reject(new Error('Razorpay missing'));
      }
    };
    script.onerror = () => {
      clearTimeout(timer);
      loader = null;
      script.remove();
      reject(new Error('load failed'));
    };
    document.body.appendChild(script);
  });
  return loader;
}
