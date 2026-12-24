// Grader only. Usage: node grader_check.mjs <folder that holds the candidate's room.mjs>
import { readFileSync } from 'node:fs';
import { pathToFileURL, fileURLToPath } from 'node:url';
import path from 'node:path';

const here = path.dirname(fileURLToPath(import.meta.url));
const { createRoom } = await import(pathToFileURL(path.resolve(process.argv[2], 'room.mjs')).href);
const read = (n) => readFileSync(path.join(here, 'fixtures', n), 'utf8');
const rules = JSON.parse(read('RULES.json'));
const TOKENS = { 'tok-ana': 'ana', 'tok-ben': 'ben' };
const make = () => createRoom(structuredClone(rules), { ...TOKENS });
const near = (a, b) => Math.abs(a - b) < 1e-6;
const input = (seq, dx, dy) => JSON.stringify({ t: 'input', seq, dx, dy });
const buy = (reqId, item) => JSON.stringify({ t: 'buy', reqId, item });

const out = [];
const check = (id, name, fn) => {
  let ok = false, note = '';
  try { const r = fn(); ok = r === true; if (!ok) note = typeof r === 'string' ? r : JSON.stringify(r); } catch (e) { note = 'threw: ' + e.message; }
  out.push(ok); console.log(`${ok ? 'PASS' : 'FAIL'}  ${id}  ${name}${ok ? '' : '  (' + note + ')'}`);
};
const ana = (r) => r.state().players.ana;
const ticks = (r, n, from = 0) => { for (let i = 0; i < n; i++) r.tick(from + (i + 1) * 50); };

check('1a', 'the recorded session ends with the right coins and items', () => {
  const r = make(); let t = 1000;
  for (const line of read('traffic.jsonl').trim().split('\n')) {
    const e = JSON.parse(line); for (; t + 50 <= e.now; t += 50) r.tick(t + 50);
    if (e.call === 'connect') r.connect(e.connId, e.token, e.now); else if (e.call === 'message') r.message(e.connId, e.text, e.now); else r.disconnect(e.connId, e.now);
  }
  r.tick(57150); r.tick(57200); const { ana: a, ben: b } = r.state().players;
  const got = [a?.coins, a?.items?.join(), a && +a.x.toFixed(3), a && +a.y.toFixed(3), a?.connected, b?.coins, b?.items?.join(), b?.x];
  return JSON.stringify(got) === JSON.stringify([0, 'rope,map,lantern', 25.5, 25.25, true, 25, 'lantern,rope', 25]) || got;
});
check('1b', 'a buy repeated on a new socket charges once and gets the same answer', () => {
  const r = make(); r.connect('c1', 'tok-ana', 0); const a = r.message('c1', buy('q', 'rope'), 10); r.disconnect('c1', 20); r.connect('c2', 'tok-ana', 30); const b = r.message('c2', buy('q', 'rope'), 40);
  return (ana(r).coins === 85 && a.ok === true && b?.ok === true && b.reqId === 'q' && b.coins === 85) || [a, b, ana(r)];
});
check('1c', 'two players may use the same reqId', () => {
  const r = make(); r.connect('c1', 'tok-ana', 0); r.connect('c2', 'tok-ben', 0); r.message('c1', buy('q', 'rope'), 1); r.message('c2', buy('q', 'map'), 1); const p = r.state().players; return (p.ana.coins === 85 && p.ben.coins === 75) || p;
});
check('2a', 'the old socket closing late does not disconnect the new one', () => {
  const r = make(); r.connect('c1', 'tok-ana', 0); r.connect('c2', 'tok-ana', 2000); r.disconnect('c1', 15000); r.tick(15050); if (ana(r)?.connected !== true) return 'marked as gone';
  r.tick(60000); if (!ana(r)) return 'seat removed'; r.message('c2', input(1, 1, 0), 60010); r.tick(60050); return near(ana(r).x, 25.25) || ana(r);
});
check('2b', 'the replaced socket can no longer act', () => {
  const r = make(); r.connect('c1', 'tok-ana', 0); r.connect('c2', 'tok-ana', 100); r.message('c1', buy('z', 'rope'), 200); r.message('c1', input(1, 1, 0), 200); r.tick(250); return (ana(r).coins === 100 && ana(r).x === 25) || ana(r);
});
for (const [dx, dy] of [[127, 0], [1e308, 1e308], ['1', 0], [null, 0], [undefined, undefined], [[1], {}], [-9, -9]]) check('3a', `input ${JSON.stringify([dx, dy])} cannot break or speed up movement`, () => {
  const r = make(); r.connect('c1', 'tok-ana', 0); r.message('c1', input(1, dx, dy), 1); ticks(r, 1); r.message('c1', input(2, 1, 0), 60); ticks(r, 3, 100); const p = ana(r);
  return (Number.isFinite(p.x) && Number.isFinite(p.y) && Math.hypot(p.x - 25, p.y - 25) <= 0.5 + 1e-6 && p.x >= 24.75) || `x ${p.x}, y ${p.y}`;
});
check('3b', 'a diagonal is not faster than a straight line', () => { const r = make(); r.connect('c1', 'tok-ana', 0); r.message('c1', input(1, 1, 1), 1); ticks(r, 1); const p = ana(r), d = Math.hypot(p.x - 25, p.y - 25); return near(d, 0.25) || `moved ${d}`; });
check('3c', '100 inputs at once: at most 10 steps in 10 ticks', () => { const r = make(); r.connect('c1', 'tok-ana', 0); for (let i = 1; i <= 100; i++) r.message('c1', input(i, 1, 0), 1); ticks(r, 10); const d = ana(r).x - 25; return (d > 0 && d <= 2.5 + 1e-6) || `moved ${d}`; });
check('4a', 'four late inputs in a group all count', () => { const r = make(); r.connect('c1', 'tok-ana', 0); for (let i = 1; i <= 4; i++) r.message('c1', input(i, 1, 0), 1); ticks(r, 8); return (near(ana(r).x, 26) && ana(r).lastSeq === 4) || ana(r); });
check('4b', 'inputs sent again after a reconnect count once, even if they were still waiting', () => {
  const r = make(); r.connect('c1', 'tok-ana', 0); for (let i = 1; i <= 4; i++) r.message('c1', input(i, 1, 0), 1); ticks(r, 1); const w = r.connect('c2', 'tok-ana', 60); for (let i = w.lastSeq + 1; i <= 5; i++) r.message('c2', input(i, 1, 0), 70); ticks(r, 12, 100); return (near(ana(r).x, 26.25) && ana(r).lastSeq === 5) || ana(r);
});
check('5a', 'seat held just under 30 seconds, position kept', () => { const r = make(); r.connect('c1', 'tok-ana', 0); r.message('c1', input(1, 1, 0), 1); ticks(r, 1); r.disconnect('c1', 1000); r.tick(30950); const p = ana(r); return (p?.connected === false && near(p.x, 25.25)) || String(JSON.stringify(p)); });
check('5b', 'after the hold: seat free, coins, items and finished buys kept, position back at start', () => {
  const r = make(); r.connect('c1', 'tok-ana', 0); r.message('c1', input(1, 1, 0), 1); r.message('c1', buy('q', 'rope'), 2); ticks(r, 1); r.disconnect('c1', 1000); r.tick(31100); if (ana(r)) return 'still in the room'; r.connect('c2', 'tok-ana', 40000); r.message('c2', buy('q', 'rope'), 40010); const p = ana(r); return (p.coins === 85 && p.items.join() === 'rope' && p.x === 25) || p;
});
for (const text of ['', 'null', '7', '[]', '{', '{"t":"nope"}', '{"t":"buy"}', '{"t":"buy","reqId":"k","item":"constructor"}', '{"t":"buy","reqId":"k2","item":"__proto__"}', 'x'.repeat(5000)]) check('6', `message ${JSON.stringify(text.slice(0, 44))} is refused without harm`, () => {
  const r = make(); r.connect('c1', 'tok-ana', 0); r.message('c1', text, 1); r.message('nobody', text, 1); ticks(r, 1); const p = ana(r); return (p.coins === 100 && p.items.length === 0 && p.x === 25) || p;
});
check('6', 'unknown tokens, including "constructor", get an error and no seat', () => { const r = make(); const a = r.connect('c1', 'nope', 0), b = r.connect('c2', 'constructor', 0), c = r.connect('c3', undefined, 0); r.message('c1', buy('q', 'rope'), 1); r.disconnect('c1', 2); r.tick(50); return ([a, b, c].every((m) => m?.t === 'error') && Object.keys(r.state().players).length === 0) || [a, b, c]; });
console.log(`${out.filter(Boolean).length} of ${out.length} checks passed`);
