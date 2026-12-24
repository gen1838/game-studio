// Text helpers used by every screen.
import { strings, formats, plurals } from './data.js';

export function money(value, lang) {
  // Uses number_formats.json. Coins are whole numbers.
  return formatNumber(value, formats[lang]);
}

export function t(key, lang, values = {}) {
  const entry = strings[key][lang];
  const text = typeof entry === 'string' ? entry : entry[plurals.form(values.count, lang)];
  return text.replace(/\{(\w+)\}/g, (_, name) => values[name]);
}

// Screen titles are drawn in capitals with the heading font. All other text uses the body font.
export function heading(key, lang) {
  return t(key, lang).toUpperCase();
}
