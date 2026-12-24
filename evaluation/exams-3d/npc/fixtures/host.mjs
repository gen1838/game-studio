// Runs a minds file: one sealed world per pilot, no imports, no clock, no shared memory, seeded chance.
import vm from 'node:vm';
import inspector from 'node:inspector';
import { chance } from './sky.mjs';

const WRAP = `(function(make, about){ const mind = make(JSON.parse(about)); return s => { const o = mind.think(JSON.parse(s)); return o ? JSON.stringify(o) : ''; }; })`;
export async function makeMind(source, about, seed) {
  const box = vm.createContext(Object.create(null), { codeGeneration: { strings: false, wasm: false } });
  const next = chance(seed);
  box.__r = () => next();
  vm.runInContext('{ const r = globalThis.__r; delete globalThis.__r; Math.random = () => +r(); delete globalThis.Date; delete globalThis.WebAssembly; delete globalThis.SharedArrayBuffer; delete globalThis.Atomics; }', box);
  const mod = new vm.SourceTextModule(source, { context: box, identifier: 'minds.mjs' });
  await mod.link(() => { throw new Error('a minds file may not import'); });
  await mod.evaluate();
  if (typeof mod.namespace.createMind !== 'function') throw new Error('no createMind export');
  const think = vm.runInContext(WRAP, box)(mod.namespace.createMind, JSON.stringify(about));
  return senses => { const out = think(JSON.stringify(senses)); return out ? JSON.parse(out) : null; };
}

// Work: how many words and symbols of the minds file were carried out. Counted by the engine, so the same on every machine.
let session;
const post = (m, p) => { let out; session.post(m, p, (e, r) => { if (e) throw e; out = r; }); return out; };
export function startWork() {
  if (!session) { session = new inspector.Session(); session.connect(); post('Profiler.enable'); }
  post('Profiler.startPreciseCoverage', { callCount: true, detailed: true });
}
export function takeWork(source) {
  const blank = source.replace(/\/\*[\s\S]*?\*\/|(^|[\s;{}(,])\/\/[^\n]*/g, m => m.replace(/[^\n]/g, ' '));
  const tokens = [...blank.matchAll(/[\w$]+(?:\.\d+)?|[^\s\w$;,(){}\[\]]+/g)].map(m => m.index);
  let work = 0;
  for (const script of post('Profiler.takePreciseCoverage').result) {
    if (script.url !== 'minds.mjs') continue;
    const ranges = script.functions.flatMap(f => f.ranges).sort((a, b) => a.startOffset - b.startOffset || b.endOffset - a.endOffset);
    const open = []; let i = 0;
    for (const at of tokens) {
      while (i < ranges.length && ranges[i].startOffset <= at) open.push(ranges[i++]);
      while (open.length && open[open.length - 1].endOffset <= at) open.pop();
      for (let k = open.length - 1; k >= 0; k--) if (open[k].endOffset > at) { work += open[k].count; break; }
    }
  }
  return work;
}
export function stopWork() { post('Profiler.stopPreciseCoverage'); }
