// Checks the website's translations:   npm run i18n:check
//   - every t('…') / t.rich('…') / tClient('…') key used in src/ exists in English
//   - every English message has a translation in each other language (and no extras)
// Exits 1 on a missing English key or a key that exists only in a translation.
import { readdirSync, readFileSync, statSync } from 'node:fs';
import { join, relative } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const root = fileURLToPath(new URL('..', import.meta.url));
const messagesDir = join(root, 'src', 'i18n', 'messages');

async function loadLocale(locale) {
  const dir = join(messagesDir, locale);
  const out = {};
  for (const file of readdirSync(dir)) {
    if (!file.endsWith('.js') || file === 'index.js') continue;
    const mod = await import(pathToFileURL(join(dir, file)).href);
    out[file.slice(0, -3)] = mod.default;
  }
  return out;
}

// Leaf paths: "site.nav.home". Plural objects ({ one, other }) and arrays count as one leaf.
function leaves(node, prefix = '', acc = new Set()) {
  const isPlural = node && typeof node === 'object' && !Array.isArray(node) && 'other' in node &&
    Object.keys(node).every((k) => ['zero', 'one', 'two', 'few', 'many', 'other'].includes(k));
  if (node === null || typeof node !== 'object' || Array.isArray(node) || isPlural) {
    acc.add(prefix);
    return acc;
  }
  for (const [k, v] of Object.entries(node)) leaves(v, prefix ? `${prefix}.${k}` : k, acc);
  return acc;
}

function has(dict, key) {
  let node = dict;
  for (const part of key.split('.')) {
    if (node == null || typeof node !== 'object') return false;
    node = node[part];
  }
  return node !== undefined;
}

function walk(dir, files = []) {
  for (const name of readdirSync(dir)) {
    const full = join(dir, name);
    if (statSync(full).isDirectory()) {
      if (name === 'admin' || name === 'i18n') continue;
      walk(full, files);
    } else if (/\.(jsx?|tsx?)$/.test(name)) files.push(full);
  }
  return files;
}

const locales = readdirSync(messagesDir).filter((d) => statSync(join(messagesDir, d)).isDirectory());
const dicts = Object.fromEntries(await Promise.all(locales.map(async (l) => [l, await loadLocale(l)])));
const en = dicts.en;
let failed = false;

// 1. Keys used in code.
const keyPattern = /\b(?:t|tClient)(?:\.rich|\.raw|\.has)?\(\s*['"]([A-Za-z0-9_.]+)['"]/g;
const missing = [];
for (const file of walk(join(root, 'src'))) {
  const text = readFileSync(file, 'utf8');
  for (const m of text.matchAll(keyPattern)) {
    if (!m[1].includes('.')) continue;
    if (!has(en, m[1])) missing.push(`${relative(root, file)}: ${m[1]}`);
  }
}
if (missing.length) {
  failed = true;
  console.log(`Used in code but missing from English (${missing.length}):`);
  for (const line of missing) console.log(`  ${line}`);
}

// 2. Translation coverage.
const enKeys = leaves(en);
for (const locale of locales.filter((l) => l !== 'en')) {
  const keys = leaves(dicts[locale]);
  const untranslated = [...enKeys].filter((k) => !keys.has(k));
  const extra = [...keys].filter((k) => !enKeys.has(k));
  console.log(`${locale}: ${keys.size - extra.length}/${enKeys.size} messages translated`);
  if (untranslated.length) console.log(`  not translated yet:\n    ${untranslated.join('\n    ')}`);
  if (extra.length) {
    failed = true;
    console.log(`  not in English (typo?):\n    ${extra.join('\n    ')}`);
  }
}

process.exit(failed ? 1 : 0);
