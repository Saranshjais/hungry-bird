# Translations

The website (public pages) and the mobile app are available in **English** and **Hindi (हिंदी)**.
The admin panel (`/admin`) stays in English.

What is translated: every button, label, heading, placeholder, message, error and page title that is
written in the code. What is **not** translated: anything that comes from the database or the admin
panel — vendor, city and category names, descriptions, reviews, banners, announcements, plan names,
notification text — and the long legal pages (Privacy, Terms, Cookies), which stay in English with a
short note in Hindi.

## How visitors pick a language

- **Website**: the language menu in the navbar (desktop), the buttons in the mobile menu and in the
  footer. The choice is stored in the `sz_lang` cookie for a year. Without a cookie the site follows
  the browser's languages (`Accept-Language`) and falls back to English.
- **App**: Settings → Language, or the language button on the first onboarding screen. "Phone's
  language" (the default) follows the phone; a language the app doesn't have falls back to English.

## Website (Next.js)

Messages live in `frontend/src/i18n/messages/<lang>/<area>.js`, one file per area of the site
(`site`, `home`, `vendor`, `auth`, …), registered in `messages/<lang>/index.js`. English is complete;
another language may leave a key out and English is shown for it.

```jsx
// Client component
import { useT, useI18n } from '../i18n/LanguageProvider';
const t = useT();
t('auth.login.title')                          // "Welcome back"
t('vendor.reviews', { count: 3 })              // { one: '{count} review', other: '{count} reviews' }
t('auth.hello', { name: user.name })           // 'Hello, {name}'
t.rich('auth.agree', { terms: (text) => <Link href="/terms">{text}</Link> })   // 'I agree to the <terms>Terms</terms>'
const { locale, formatDate, formatNumber } = useI18n();

// Server component, layout or generateMetadata
import { getT, getLocale } from '../i18n/server';
const t = await getT();

// Plain functions outside React (browser only)
import { tClient } from '../i18n/translate';
```

`errorMessage(err)` in `lib/api.js` already answers in the visitor's language for every known error
code; the server's own (English) sentence is only used for codes we don't know.

## App (Flutter)

Strings live in `mobile/lib/l10n/app_en.arb` (the template) and `app_hi.arb`. After editing them run
`flutter gen-l10n` (`flutter run` and `flutter pub get` also do it). Use them with:

```dart
import '../l10n/l10n.dart';
Text(context.l10n.settingsTitle)
context.l10n.vendorReviewCount(count)          // "{count, plural, =1{1 review} other{{count} reviews}}"
describeError(context.l10n, e)                 // any ApiException, translated
```

Keys are camelCase and start with their screen or area (`settings…`, `vendor…`, `auth…`).

## Adding a language (e.g. Marathi, `mr`)

1. Website: add `'mr'` to `LOCALES` and a name to `LOCALE_NAMES` / `INTL_LOCALES` / `OG_LOCALES` in
   `frontend/src/i18n/config.js`; copy `messages/en` to `messages/mr`, translate, and add
   `mr` to `messages/index.js`.
2. App: copy `app_en.arb` to `app_mr.arb` (set `"@@locale": "mr"`), translate the values (not the
   `@` entries), add `'mr': 'मराठी'` to `kLanguageNames` in `mobile/lib/l10n/l10n.dart`, then run
   `flutter gen-l10n`.

## Hindi style guide

Write everyday Hindi, the way the Hindi versions of popular Indian apps (Swiggy, Zomato, PhonePe)
talk — friendly and simple, not formal or Sanskritised. Common English words that people say in
Hindi are written in Devanagari (रिव्यू, अकाउंट, पासवर्ड), not replaced with rare Hindi words
(not समीक्षा, खाता, कूटशब्द).

- Address people as **आप**. Buttons and instructions use the polite neutral form: "सेव करें",
  "लॉग इन करें", "स्टॉल जोड़ें". Friendly marketing lines may use "-िए" ("खोजिए", "चखिए").
- Keep labels about as short as the English: buttons and chips sit in tight layouts.
- Leave unchanged: **Street Zaika** (always in Latin letters), numbers (use 0–9, not ०–९), ₹ amounts,
  email addresses, URLs, UPI, OTP, file types (JPG, MP4), and words people must type exactly
  (e.g. `DELETE`).
- Use the nukta consistently: फ़ (फ़ोटो, फ़ूड), ज़ (ज़ायका, ज़्यादा), ख़/क़ only where common (इलाक़ा).
- Use "हिंदी" (not हिन्दी) for the language name.

### Glossary

| English | Hindi |
| --- | --- |
| Street Zaika | Street Zaika |
| Premium / Street Zaika Premium | प्रीमियम / Street Zaika प्रीमियम |
| stall, vendor | स्टॉल |
| hidden gem | छुपा खज़ाना (plural छुपे खज़ाने) |
| hidden stall | छुपा स्टॉल |
| Checked by Street Zaika | Street Zaika टीम ने जाँचा |
| review / reviews | रिव्यू |
| rating / rate | रेटिंग / रेटिंग दें |
| food trail | फ़ूड ट्रेल |
| city / area | शहर / इलाक़ा |
| category | कैटेगरी |
| dish / specialty | डिश / ख़ास डिश |
| street food, chaat, chai | स्ट्रीट फ़ूड, चाट, चाय |
| reel | रील |
| map / directions | मैप / रास्ता |
| near me / nearby | मेरे पास / आस-पास |
| open now / closed | अभी खुला है / बंद है |
| hours / timings | समय |
| price | कीमत |
| log in / log out / sign in / sign up | लॉग इन / लॉग आउट / साइन इन / साइन अप |
| create account / register | अकाउंट बनाएँ / रजिस्टर करें |
| account / profile | अकाउंट / प्रोफ़ाइल |
| email / password / code | ईमेल / पासवर्ड / कोड |
| verify / verified | वेरिफ़ाई करें / वेरिफ़ाइड |
| Resend code | कोड दोबारा भेजें |
| save (bookmark) / saved stalls | सेव करें / सेव किए स्टॉल |
| favourite | पसंदीदा |
| suggest a stall / submission | स्टॉल सुझाएँ / सुझाव |
| report | रिपोर्ट करें |
| notifications | सूचनाएँ |
| settings | सेटिंग्स |
| search (verb / noun) | खोजें / खोज |
| share | शेयर करें |
| payment / pass | पेमेंट / पास |
| Help & support | मदद और सपोर्ट |
| photo / video / upload | फ़ोटो / वीडियो / अपलोड |
| Cancel / Close / Delete | रद्द करें / बंद करें / डिलीट करें |
| Try again / Retry | फिर से कोशिश करें |
| Loading… | लोड हो रहा है… |
| See all | सभी देखें |
| Language | भाषा |
