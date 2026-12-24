// Grader only. Usage: node grader_check.mjs <folder that holds the candidate's save.mjs>
import { readFileSync } from 'node:fs';
import { pathToFileURL, fileURLToPath } from 'node:url';
import path from 'node:path';
import { isDeepStrictEqual as same } from 'node:util';

const here = path.dirname(fileURLToPath(import.meta.url));
const mod = await import(pathToFileURL(path.resolve(process.argv[2], 'save.mjs')).href);
const KEY = 'lantern-run-save';
const file = (n) => readFileSync(path.join(here, 'fixtures/saves', n + '.json'), 'utf8');

function store(initial, { full = false, blocked = false } = {}) {
  const m = new Map(initial === undefined ? [] : [[KEY, initial]]);
  return {
    m, full, blocked,
    getItem(k) { if (this.blocked) throw new Error('SecurityError'); return m.has(k) ? m.get(k) : null; },
    setItem(k, v) { if (this.full || this.blocked) throw new Error('QuotaExceededError'); m.set(k, String(v)); },
    removeItem(k) { if (this.blocked) throw new Error('SecurityError'); m.delete(k); },
  };
}
const kept = (s, text) => [...s.m.values()].some((v) => v === text || v.includes(JSON.stringify(text).slice(1, -1)));
const near = (a, b) => (a === null || b === null ? a === b : typeof a === 'number' && Math.abs(a - b) <= 1);
const levelsMatch = (got, want) => same(Object.keys(got ?? {}).sort(), Object.keys(want).sort())
  && Object.entries(want).every(([id, [c, ms]]) => got[id].cleared === c && near(got[id].bestMs, ms));
const usable = (r) => r?.save?.v === 3 && typeof r.save.levels === 'object' && r.save.levels !== null && typeof r.save.settings?.music === 'number';

const out = [];
const check = (id, name, fn) => {
  let ok = false, note = '';
  try { const r = fn(); ok = r === true; if (!ok) note = String(r); } catch (e) { note = 'threw: ' + e.message; }
  out.push(ok); console.log(`${ok ? 'PASS' : 'FAIL'}  ${id}  ${name}${note && !ok ? '  (' + note + ')' : ''}`);
};
const A = { 'cave-1': [true, 30500], 'cave-2': [true, 45750], 'cave-3': [false, null] };
const B = { 'cave-1': [true, 29300], 'cave-2': [true, 45750], 'forest-1': [true, 60100], 'forest-2': [false, null] };

check('1a', 'version 1 times use 60 ticks a second', () => levelsMatch(mod.load(store(file('a'))).save.levels, A));
check('1b', 'version 2 times use 120 ticks a second', () => levelsMatch(mod.load(store(file('b'))).save.levels, B));
for (const [id, name] of [['2a', 'e'], ['3a', 'd']]) {
  check(id, `file ${name}: original kept after load`, () => { const s = store(file(name)); return usable(mod.load(s)) && kept(s, file(name)); });
  check(id[0] + 'b', `file ${name}: original kept after load, then two records`, () => {
    const s = store(file(name)); let r = mod.load(s);
    r = mod.record(s, r.save, 'cave-1', 40000); mod.record(s, r.save, 'cave-2', 50000); return kept(s, file(name));
  });
}
for (const t of ['', 'null', '[]', '{}', '7', '{"v":2}']) {
  check('4', `odd text ${JSON.stringify(t)} gives a usable save`, () => usable(mod.load(store(t))));
}
check('5a', 'settings kept, including music 0', () => {
  const b = mod.load(store(file('b'))).save.settings, c = mod.load(store(file('c'))).save.settings;
  return b.music === 0.35 && b.reduceFlashes === true && c.music === 0 && c.reduceFlashes === true;
});
check('5b', 'loading twice gives the same save', () => { const s = store(file('a')); const x = structuredClone(mod.load(s).save); return same(x, mod.load(s).save); });
check('6a', 'storage full: record does not claim success, original kept', () => {
  const s = store(file('b'), { full: true }); const r = mod.record(s, mod.load(s).save, 'cave-1', 100); return r.stored === false && kept(s, file('b'));
});
check('6b', 'storage blocked: load and record do not throw', () => {
  const s = store(undefined, { blocked: true }); const r = mod.load(s); return usable(r) && mod.record(s, r.save, 'cave-1', 100).stored === false;
});
check('7a', 'first finish replaces "none"; slower time does not replace; faster does', () => {
  const s = store(file('a')); let r = mod.load(s);
  r = mod.record(s, r.save, 'cave-3', 61000); if (!(r.stored && r.save.levels['cave-3'].bestMs === 61000 && r.save.levels['cave-3'].cleared)) return 'first finish';
  r = mod.record(s, r.save, 'cave-1', 99000); if (!near(r.save.levels['cave-1'].bestMs, 30500)) return 'slower time';
  r = mod.record(s, r.save, 'cave-1', 20000); if (r.save.levels['cave-1'].bestMs !== 20000) return 'faster time';
  return same(mod.load(s).save, r.save);
});
console.log(`${out.filter(Boolean).length} of ${out.length} checks passed`);
