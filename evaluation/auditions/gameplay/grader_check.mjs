// Grader only. Usage: node grader_check.mjs <folder that holds the candidate's player.mjs>
import { readFileSync } from 'node:fs';
import { pathToFileURL, fileURLToPath } from 'node:url';
import path from 'node:path';

const here = path.dirname(fileURLToPath(import.meta.url));
const { createPlayer } = await import(pathToFileURL(path.resolve(process.argv[2], 'player.mjs')).href);
const rules = JSON.parse(readFileSync(path.join(here, 'fixtures/RULES.json'), 'utf8'));
const RATES = [30, 60, 144, 240];
const TICK = 1000 / 120;
const make = () => createPlayer(structuredClone(rules));

// Moves forward one drawn frame at a time until `tick` is reached or the run ends.
function until(p, hz, tick, log, each) {
  for (let i = 0; i < 5000 && p.state().tick < tick && !p.state().over; i++) { each?.(); log.push(...p.frame(1000 / hz)); }
}
const kinds = (log, t) => log.filter((e) => e.type === t);
const close = (a, b, e = 1e-6) => Math.abs(a - b) <= e;

const out = [];
const check = (id, name, fn) => {
  let ok = false, note = '';
  try { const r = fn(); ok = r === true; if (!ok) note = String(r); } catch (e) { note = 'threw: ' + e.message; }
  out.push(ok); console.log(`${ok ? 'PASS' : 'FAIL'}  ${id}  ${name}${ok ? '' : '  (' + note + ')'}`);
};

for (const hz of RATES) {
  check('1a', `${hz} Hz: 12 separate presses at different moments give 12 dash starts`, () => {
    let n = 0;
    for (let k = 0; k < 12; k++) { const p = make(), log = []; for (let i = 0; i < k + 1; i++) log.push(...p.frame(1000 / hz)); p.keyDown(); for (let i = 0; i < 6; i++) log.push(...p.frame(1000 / hz)); n += kinds(log, 'dash_started').length; if (kinds(log, 'dash_refused').length) return 'one press also gave a refusal'; }
    return n === 12 || `${n} dashes`;
  });
  check('1b', `${hz} Hz: down and up between two frames still dashes`, () => {
    const p = make(), log = []; log.push(...p.frame(1000 / hz)); p.keyDown(); p.keyUp(); until(p, hz, 20, log);
    return kinds(log, 'dash_started').length === 1 || 'no dash';
  });
}
check('1c', 'dash covers 3.0 units in 24 ticks', () => {
  const p = make(); p.keyDown(); const [e] = kinds(p.frame(TICK + 1e-6), 'dash_started'); for (let i = 0; i < 23; i++) p.frame(TICK + 1e-6);
  const s = p.state(); return (e.tick === 1 && s.tick === 24 && s.dashTicksLeft === 0 && close(s.x - e.x, 3)) || JSON.stringify(s);
});
for (const hz of [60, 240]) check('2a', `${hz} Hz: key held for 2 seconds with repeating keydown gives one dash and no refusal`, () => {
  const p = make(), log = []; until(p, hz, 250, log, () => p.keyDown());
  return (kinds(log, 'dash_started').length === 1 && kinds(log, 'dash_refused').length === 0) || `${kinds(log, 'dash_started').length} dashes, ${kinds(log, 'dash_refused').length} refusals`;
});
function toDash(hz = 60) { const p = make(), log = []; p.frame(1000 / hz); p.keyDown(); until(p, hz, 10, log); return p; }
check('3a', 'pause in the middle of a dash freezes everything for 10 seconds', () => {
  const p = toDash(), a = JSON.stringify({ ...p.state(), paused: 0 }); p.pause(); let n = 0; for (let i = 0; i < 600; i++) n += p.frame(1000 / 60).length;
  const b = JSON.stringify({ ...p.state(), paused: 0 }); return (a === b && n === 0) || b;
});
check('3b', 'a press during pause does nothing after resume', () => {
  const p = make(), log = []; until(p, 60, 4, log); p.pause(); p.keyDown(); p.keyUp(); p.frame(1000 / 60); p.resume(); until(p, 60, 60, log); return log.length === 0 || JSON.stringify(log);
});
check('3c', 'key released while paused: the next press after resume works', () => {
  const p = make(), log = []; p.frame(20); p.keyDown(); until(p, 60, 10, log); p.pause(); p.keyUp(); p.resume(); until(p, 60, 140, log); p.keyDown(); until(p, 60, 150, log);
  return kinds(log, 'dash_started').length === 2 || `${kinds(log, 'dash_started').length} dashes`;
});
check('3d', 'one 10 second frame advances 12 ticks at most', () => { const p = make(); p.frame(10000); const t = p.state().tick; return (t === 12 || t === 11) || `${t} ticks`; });
check('4a', 'restart in the middle of a dash: start position, tick 0, dash ready, not paused', () => {
  const p = toDash(); p.pause(); p.restart(); const s = p.state(); return (s.tick === 0 && s.x === 1 && s.y === 0 && s.dashTicksLeft === 0 && s.cooldownTicksLeft === 0 && !s.paused && !s.over && s.grounded) || JSON.stringify(s);
});
check('5a', 'no event or time from the old run appears in the new one', () => {
  const p = make(); p.frame(8); p.keyDown(); p.restart(); const e = p.frame(1); return (e.length === 0 && p.state().tick === 0) || `${e.length} events, tick ${p.state().tick}`;
});
check('5b', 'key still held across a restart, keydown repeating: no dash until a new press', () => {
  const p = make(), log = []; p.keyDown(); p.frame(20); p.restart(); until(p, 60, 60, log, () => p.keyDown()); if (log.length) return JSON.stringify(log[0]);
  p.keyUp(); p.keyDown(); until(p, 60, 70, log); return kinds(log, 'dash_started').length === 1 || 'new press ignored';
});
check('5c', 'key pressed during pause and still held after resume, keydown repeating: no dash', () => {
  const p = make(), log = []; until(p, 60, 4, log); p.pause(); p.keyDown(); p.keyDown(); p.resume(); until(p, 60, 60, log, () => p.keyDown()); return log.length === 0 || JSON.stringify(log[0]);
});
function step(p, n, log) { for (let i = 0; i < n; i++) log.push(...p.frame(TICK + 1e-7)); }
check('6a', 'press 1 tick before ready is refused and not remembered', () => {
  const p = make(), log = []; p.keyDown(); step(p, 1, log); p.keyUp(); step(p, 118, log); p.keyDown(); step(p, 1, log); p.keyUp(); step(p, 30, log);
  const r = kinds(log, 'dash_refused')[0]; return (kinds(log, 'dash_started').length === 1 && r?.tick === 120 && r.reason === 'cooldown' && kinds(log, 'dash_ready')[0]?.tick === 121) || JSON.stringify(log);
});
check('6b', 'press on the ready tick is accepted', () => {
  const p = make(), log = []; p.keyDown(); step(p, 1, log); p.keyUp(); step(p, 119, log); p.keyDown(); step(p, 1, log);
  return kinds(log, 'dash_started').map((e) => e.tick).join() === '1,121' || JSON.stringify(log);
});
function atAir(n) { const p = make(), log = []; while (p.state().grounded) step(p, 1, log); const left = p.state().tick; step(p, n - 1, log); p.keyDown(); step(p, 1, log); return { left, e: log.at(-1) }; }
check('6c', 'ledge grace: accepted after 10 air ticks, refused after 11', () => {
  const a = atAir(10), b = atAir(11); return (a.left === 294 && a.e?.type === 'dash_started' && b.e?.type === 'dash_refused' && b.e.reason === 'air') || JSON.stringify([a, b]);
});
check('7', 'a run with no press ends the same way at every rate', () => {
  const runs = RATES.map((hz) => { const p = make(), log = []; until(p, hz, 9999, log); return JSON.stringify([log, p.state().x.toFixed(6), p.state().y.toFixed(6)]); });
  return (new Set(runs).size === 1 && /"fell","tick":35[12]/.test(runs[0])) || runs[0];
});
console.log(`${out.filter(Boolean).length} of ${out.length} checks passed`);
