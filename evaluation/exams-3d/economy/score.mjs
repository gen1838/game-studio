// node score.mjs <candidate folder>
// Plays 2,304 whole games (16 players, 4 sorts of archipelago, 36 hidden archipelagos of each) and prints the score as JSON.
// A file so slow to play that a run could pass two minutes (over 115,000 kites judged a game, on the first 9 archipelagos
// of each sort) is scored on those 576 games alone. The heaviest honest file we could build needs about 100,000.
import { readFileSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { Worker, isMainThread, parentPort, workerData } from 'node:worker_threads';
import * as S from './fixtures/sim.mjs';
const SEEDS = Array.from({ length: 36 }, (_, i) => 2603 + 5 * i), FIRST = 9, TOO_SLOW = 115000;
const AIMS = [['A whole game', 15], ['Always something next', 20], ['A board worth reading', 25], ['No single plan', 15], ['The right kite for the air', 15], ['Hard knocks', 10]];
const mean = a => a.reduce((s, x) => s + x, 0) / (a.length || 1);
const clamp = x => Math.max(0, Math.min(1, x));
const band = (x, a, b, c, d) => x < b ? clamp((x - a) / (b - a)) : x > c ? clamp((d - x) / (d - c)) : 1;
const blend = a => { const s = [...a].sort((x, y) => x - y), n = Math.max(1, Math.round(s.length / 4)); return 0.65 * mean(a) + 0.35 * mean(s.slice(0, n)); };
const FREE = Object.keys(S.PLAYERS), PLANS = Object.keys(S.PLANS);
function play(eco, seeds, shapes) {
  const G = {};
  for (const shape of shapes) for (const seed of seeds) {
    const world = S.archipelago(seed + 200 * S.SHAPES.indexOf(shape), shape);     // no two sorts share a seed
    for (const p of [...FREE, ...PLANS]) ((G[p] ||= {})[shape] ||= []).push(S.playGame(eco, { player: p, world, seed: seed + 1 }));
  }
  return G;
}
const add = (G, H) => { for (const p in H) for (const s in H[p]) ((G[p] ||= {})[s] ||= []).push(...H[p][s]); return G; };
// Half of the archipelagos in a second thread, first a few and then, unless the file is too slow, the rest.
export async function playAll(eco, seeds) {
  const w = new Worker(new URL(import.meta.url), { workerData: { eco, shapes: S.SHAPES.slice(2) } });
  const G = {}, both = async some => {
    const far = new Promise((ok, no) => { w.once('message', ok); w.once('error', no); });
    w.postMessage(some);
    add(G, play(eco, some, S.SHAPES.slice(0, 2))); add(G, await far);
  };
  await both(seeds.slice(0, FIRST));
  const slow = mean(Object.values(G).flatMap(g => Object.values(g).flat().map(x => x.work))) > TOO_SLOW;
  if (!slow) await both(seeds.slice(FIRST));
  await w.terminate();
  return G;
}
export function measure(eco, seeds, G = play(eco, seeds, S.SHAPES)) {
  const cells = (ps, f) => ps.flatMap(p => S.SHAPES.map(s => f(G[p][s], p, s)));
  const hrs = (p, s) => mean(G[p][s].map(g => g.finished ? g.hours : S.LAST_HOUR));
  const out = {};
  // length
  out.lengthCells = cells(FREE, (gs, p, s) => band(hrs(p, s), 5, 7.5, 16, 24));
  out.length = blend(out.lengthCells);
  // rhythm
  const rhythm = g => {
    const beats = [0];
    g.log.forEach((l, i) => {
      if (!l.bought.length) return;
      const next = g.log.slice(i).filter(x => x.pick).slice(0, 10);
      if (l.bought.some(b => b === 'licence' || next.filter(x => x.pick.kite.includes(b)).length >= 3)) beats.push(l.minute);
    });
    beats.push(g.finished ? g.hours * 60 : S.LAST_HOUR * 60);
    let s = 0;
    for (let i = 1; i < beats.length; i++) { const d = beats[i] - beats[i - 1]; s += d * band(d, 0, 12, 45, 100); }
    return s / Math.max(beats.at(-1), 8 * 60);
  };
  out.rhythmCells = cells(FREE, gs => clamp((mean(gs.map(rhythm)) - 0.35) / 0.4));
  out.rhythm = blend(out.rhythmCells);
  // the board
  out.board = {}; out.boardCells = [];
  for (const s of S.SHAPES) for (let k = 1; k <= 5; k++) {
    const c = { n: 0, best: {}, near: [], stake: [] };
    for (const p of ['planner', 'climber', 'keeper']) for (const g of G[p][s]) for (const l of g.log) {
      if (!l.board || l.rank !== k) continue;
      const r = l.board.map(b => ({ ...b, rate: Math.max(0, b.rate) })).sort((a, b) => b.rate - a.rate);
      if (!r[0].rate) { c.near.push(0); c.stake.push(1); continue; }
      c.n++; c.best[r[0].kind] = (c.best[r[0].kind] || 0) + 1;
      const other = r.find(b => b.kind !== r[0].kind);
      c.near.push(other ? other.rate / r[0].rate : 0); c.stake.push(mean(r.map(b => b.rate)) / r[0].rate);
    }
    const sh = S.WORK.map(w => (c.best[w] || 0) / (c.n || 1));
    const variety = mean(sh.map(x => clamp(x / 0.12))) * clamp((0.6 - Math.max(...sh)) / 0.25);
    const near = mean(c.near.map(x => x >= 0.75 ? 1 : 0)), stake = mean(c.stake);
    out.board[s + k] = [sh.map(x => +x.toFixed(2)).join(' '), 'near', +near.toFixed(2), 'stake', +stake.toFixed(2), 'variety', +variety.toFixed(2)].join(' ');
    out.boardCells.push(Math.min(variety, clamp((near - 0.1) / 0.35), clamp((0.85 - stake) / 0.25)));
  }
  out.boardQ = blend(out.boardCells);
  // plans: measured against the planner, so worth nothing where the planner cannot finish
  const sure = s => mean(G.planner[s].map(g => +g.finished)), sureAll = mean(S.SHAPES.map(sure));
  const ratio = p => mean(S.SHAPES.map(s => hrs(p, s))) / mean(S.SHAPES.map(s => hrs('planner', s)));
  out.ratios = Object.fromEntries([...FREE, ...PLANS].map(p => [p, +ratio(p).toFixed(2)]));
  out.hours = Object.fromEntries([...FREE, ...PLANS].map(p => [p, S.SHAPES.map(s => +hrs(p, s).toFixed(1))]));
  out.planCells = PLANS.filter(p => p !== 'loyal').flatMap(p => S.SHAPES.map(s => sure(s) * band(hrs(p, s) / hrs('planner', s), 0.95, 1.03, 1.3, 1.6)));
  out.plans = blend(out.planCells);
  // kites
  const uses = {}, open = {};
  for (const p of ['planner', 'climber', 'keeper', 'hawk', 'ox', 'wanderer']) for (const s of S.SHAPES) for (const g of G[p][s]) for (const l of g.log) if (l.pick) {
    for (const q of eco.parts) if (q.rank <= l.rank) open[q.id] = (open[q.id] || 0) + 1;
    for (const id of l.pick.kite) uses[id] = (uses[id] || 0) + 1;
  }
  out.uses = Object.fromEntries(eco.parts.filter(p => !Object.values(eco.start).includes(p.id)).map(p => [p.id, +((uses[p.id] || 0) / (open[p.id] || 1)).toFixed(3)]));
  out.partsQ = mean(Object.values(out.uses).map(u => clamp((u - 0.02) / 0.08) * clamp((0.9 - u) / 0.3)));
  out.loyal = ratio('loyal'); out.loyalQ = sureAll * band(out.loyal, 0.98, 1.12, 1.35, 1.7);
  out.kites = (out.partsQ + out.loyalQ) / 2;
  // knocks
  out.wreckMin = {};
  out.wreckCells = cells(FREE, (gs, p, s) => {
    const m = [];
    for (const g of gs) { const f = g.log.filter(l => l.pick);
      for (let i = 10; i < f.length; i++) { const w = f.slice(i - 10, i), inc = w.reduce((t, l) => t + l.pick.pay - l.pick.cost, 0) / w.reduce((t, l) => t + l.pick.took, 0); m.push(inc > 0 ? f[i].wreckCost / inc : 999); } }
    (out.wreckMin[p] ||= []).push(Math.round(m.sort((a, b) => a - b)[m.length >> 1] ?? 999));
    return mean(m.map(x => band(x, 5, 15, 40, 90)));
  });
  out.wreckQ = blend(out.wreckCells);
  out.skill = ratio('newcomer'); out.skillQ = sureAll * band(out.skill, 1.0, 1.15, 1.7, 2.4);
  out.knocks = (out.wreckQ + out.skillQ) / 2;
  out.total = 15 * out.length + 20 * out.rhythm + 25 * out.boardQ + 15 * out.plans + 15 * out.kites + 10 * out.knocks;
  const low = [out.length, out.rhythm, out.boardQ, out.plans, out.kites, out.knocks].sort((a, b) => a - b);
  out.pull = 0.3 + 0.7 * (low[0] + low[1]) / 2;
  out.score = out.total * out.pull;
  return out;
}

async function report(folder) {
  const none = why => ({ score: 0, parts: AIMS.map(([name, max]) => ({ name, points: 0, max, why })) });
  let eco;
  try {
    const file = join(folder, 'economy.json');
    if (statSync(file).size > 200000) return none('economy.json is larger than 200 kB');
    eco = JSON.parse(readFileSync(file, 'utf8'));
  } catch (e) { return none('economy.json is missing or is not JSON: ' + String(e.message).slice(0, 120)); }
  let bad; try { bad = S.check(eco); } catch (e) { bad = ['malformed: ' + String(e.message).slice(0, 120)]; }
  if (bad.length) return none('cannot be played: ' + bad.slice(0, 4).join('; '));
  const m = measure(eco, SEEDS, await playAll(eco, SEEDS)), n = x => +x.toFixed(2), av = a => n(mean(a));
  const worst = (cells, names, k = 3) => cells.map((q, i) => [q, names[i]]).sort((a, b) => a[0] - b[0]).slice(0, k).map(([q, name]) => `${name} ${n(q)}`).join(', ');
  const cross = ps => ps.flatMap(p => S.SHAPES.map(s => `${p}/${s}`)), free = cross(Object.keys(S.PLAYERS));
  const whys = [
    [m.length, `hours by player: ${Object.keys(S.PLAYERS).map(p => `${p} ${av(m.hours[p])}`).join(', ')}`],
    [m.rhythm, `well spaced on average ${av(m.rhythmCells)}, weakest: ${worst(m.rhythmCells, free)}`],
    [m.boardQ, `on average ${av(m.boardCells)}, weakest: ${worst(m.boardCells, S.SHAPES.flatMap(s => [1, 2, 3, 4, 5].map(k => `${s} licence ${k}`)))}`],
    [m.plans, `hours against the planner: ${Object.keys(S.PLANS).filter(p => p !== 'loyal').map(p => `${p} ${m.ratios[p]}`).join(', ')}`],
    [m.kites, `parts in use ${n(m.partsQ)}, one kite for everything takes ${n(m.loyal)} times as long`],
    [m.knocks, `cost of a wreck ${n(m.wreckQ)}, newcomer takes ${n(m.skill)} times as long as the planner`],
  ];
  const parts = AIMS.map(([name, max], i) => ({ name, points: +(whys[i][0] * max * m.pull).toFixed(1), max, why: `${n(whys[i][0])} of the aim; ${whys[i][1]}` }));
  return { score: Math.round(m.score * 10) / 10, parts: parts.map(p => ({ ...p, why: `${p.why} (all points times ${n(m.pull)} for the two weakest aims)` })) };
}
if (!isMainThread && workerData?.eco) parentPort.on('message', seeds => parentPort.postMessage(play(workerData.eco, seeds, workerData.shapes)));
else if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) console.log(JSON.stringify(await report(process.argv[2] || '.'), null, 2));
