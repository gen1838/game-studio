#!/usr/bin/env node
// node score.mjs <candidate folder> [--detail]     Prints {"score", "parts"}. Uses its own copy of the simulator (./fixtures/sim).
import { spawn } from 'node:child_process';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import { existsSync } from 'node:fs';
import path from 'node:path';
const SELF = fileURLToPath(import.meta.url), require = createRequire(SELF);
const clamp = v => Math.max(0, Math.min(1, v || 0)), curve = (v, zero, full) => clamp((v - zero) / (full - zero));
const mean = a => a.length ? a.reduce((x, y) => x + y, 0) / a.length : 0;
const WORK_LIMIT = 3e7, TIMEOUT = 240000, LANES = 2;

// ---------- hidden players and marshes ----------
const base = { react: 6, dodge: .75, timing: 1.6, fear: 5, nerve: .6, run: .5, care: .8, counter: .2, gate: .4, hide: .3, pick: 16 };
const PLAYERS = {
  'timid first-timer': { tier: 'new', react: 9, dodge: .45, timing: 2.6, fear: 6, nerve: .35, run: .4, care: .6, counter: 0, gate: .2, hide: .4, pick: 24, wander: .3 },
  'brash first-timer': { tier: 'new', react: 9, dodge: .4, timing: 2.8, fear: 3, nerve: .9, run: .9, care: 0, counter: .1, gate: 0, hide: 0, pick: 20, taunt: .3 },
  'creeper': { tier: 'steady', ...base, run: .05, care: 1.8, hide: 1, nerve: .4, camp: 60, pebble: .4 },
  'trickster': { tier: 'steady', ...base, react: 5, order: 'random', pebble: 1, gate: 1, hide: .8, wander: .3, care: 1.2 },
  'late starter, early sprinter': { tier: 'changeable', ...base, react: 9, dodge: .4, timing: 2.6, run: .3, pick: 22, shift: { after: 3, to: { react: 3, dodge: .95, timing: .8, run: 1, nerve: .9, pick: 11, care: 1.2 } } },
  'expert who hands over the pad': { tier: 'changeable', ...base, react: 3, dodge: .96, timing: .7, run: .9, nerve: .85, pick: 11, gate: .8, shift: { after: 2, to: { react: 9, dodge: .45, timing: 2.6, run: .4, nerve: .45, pick: 22, gate: .1 } } },
  'taunting brawler': { tier: 'expert', ...base, react: 4, dodge: .85, timing: 1.2, counter: .7, fear: 3, nerve: .9, taunt: .7 },
  'careful expert': { tier: 'expert', ...base, react: 3, dodge: .97, timing: .7, care: 1.8, nerve: .8, counter: .5, gate: .8, pick: 11, order: 'far' },
  'speedrunner': { tier: 'expert', ...base, react: 3, dodge: .95, timing: .9, run: 1, care: .8, nerve: .95, gate: .9, pick: 10 },
};
const TIERS = ['new', 'steady', 'changeable', 'expert'], R = 'reeve', S = 'slinger';
const MARSHES = [
  [811, 'sheds'], [824, 'flats', { w: 54, h: 32, cols: 4, squad: [R, S, R, R, S, R] }], [837, 'banks', { squad: [R, R, R] }], [842, 'sheds', { cols: 3, rows: 2, w: 32, h: 22, squad: [R, S], gates: 2 }], [859, 'flats', { posts: 7, reeds: 6, squad: [S, S, S, S] }],
  [863, 'banks', { cols: 5, wide: [1, 2], gates: 6 }], [871, 'sheds', { cols: 5, rows: 4, w: 52, h: 34, squad: [R, S, R, R, R, S] }], [888, 'flats', { cols: 2, w: 34, h: 24, reeds: 6, squad: [R, R] }], [893, 'sheds', { squad: [R, R, R, R, R, R, R], shells: 7 }], [902, 'flats', { cols: 4, rows: 3, posts: 1 }],
  [915, 'banks', { cols: 7, rows: 4, w: 50, h: 32, squad: [S, R, R, S, R] }], [927, 'sheds', { loops: 1, gates: 6, squad: [S, S, S] }], [934, 'flats', { posts: 2, squad: [R, S, R] }],
  [946, 'sheds', { cols: 6, rows: 3, w: 56, h: 28, squad: [R, R, S, S, R] }], [951, 'banks', { rows: 2, w: 36, h: 20, squad: [S, R] }], [968, 'flats', { w: 48, h: 30, squad: [R, R, R, R, R] }], [973, 'sheds', { cols: 4, rows: 2, w: 36, h: 20, squad: [R, R, S, R], gates: 5 }],
  [985, 'banks', { cols: 8, w: 56, wide: [1, 2], squad: [R, S, R, S, R, S] }], [992, 'flats', { cols: 5, rows: 3, w: 56, h: 34, posts: 5, squad: [S, R, R, S, R, R, R] }], [1007, 'sheds', { squad: [R, R, R] }],
];
const NIGHTS = []; Object.keys(PLAYERS).forEach((p, j) => MARSHES.forEach((m, i) => NIGHTS.push({ p, m, seed: 4000 + i * 17 + j * 5 })));

// ---------- set pieces ----------
const row = (n, s) => Array.from({ length: n }, () => s);
const far = { x: 1.5, y: 1.5 }, PEBBLES = [60, 210, 360, 510, 660, 760];
function piece(name, w, flip) {
  const L = PIECES[name].level(), W = L.rows[0].length; // mirrored copies stop a lucky left/right habit from paying
  const fx = q => flip ? { ...q, x: W - q.x } : q; const lv = { rows: flip ? L.rows.map(r => [...r].reverse().join('')) : L.rows, boat: fx(L.boat), shells: [...L.shells, ...L.npcs.map(n => n.beat[1]), ...L.npcs.map(n => n.beat[0])].slice(0, 5).map(fx), player: fx(L.player), npcs: L.npcs.map((n, id) => ({ ...fx(n), id, temper: ['fox', 'hothead', 'sentry'][id % 3], beat: n.beat.map(fx) })) };
  return { lv, fx, W };
}
const near = (f, i, q, d) => Math.hypot(f.n[i][0] - q.x, f.n[i][1] - q.y) < d;
const grind = f => mean(f.n.map(n => n[7] && n[6] && !/player/.test(n[6]) ? 1 : 0));
const PIECES = {
  // The player stands behind bars in plain sight; there is a long way round.
  detour: { ticks: 420, level: () => ({ rows: ['########################', ...row(5, '#..........#...........#'), '#..........G...........#', ...row(5, '#..........#...........#'), '####.############.######', '#......................#', '#......................#', '########################'], boat: far, shells: [{ x: 21.5, y: 1.5 }], player: { x: 14.5, y: 6.5 }, npcs: [{ kind: R, x: 5.5, y: 6.5, beat: [{ x: 5.5, y: 6.5 }, { x: 8.5, y: 6.5 }] }, { kind: R, x: 4.5, y: 4.5, beat: [{ x: 4.5, y: 4.5 }, { x: 8.5, y: 4.5 }] }] }),
    init: w => { w.grid.gates[0].open = false; w.grid.gates[0].until = 1e9; }, puppet: () => ({}),
    judge: (F, { fx }) => { const P = fx({ x: 14.5, y: 6.5 }), wx = fx({ x: 11.5, y: 0 }).x, over = i => F.findIndex(f => Math.sign(f.n[i][0] - wx) === Math.sign(P.x - wx) && Math.abs(f.n[i][0] - wx) > .5 && f.n[i][1] < 11.5), at = k => k < 0 ? 999 : k; // both round to the player's side, one of them close
      const close = F.findIndex(f => [0, 1].some(i => near(f, i, P, 3.2) && Math.sign(f.n[i][0] - wx) === Math.sign(P.x - wx))); return .6 * curve(at(close), 300, 110) + .4 * curve(Math.max(at(over(0)), at(over(1))), 340, 150); } },
  // Shut in with no way out for 40 s; then the gate opens.
  shutin: { ticks: 800, level: () => ({ rows: ['######################', ...row(4, '#.......#............#'), '#.......G............#', ...row(4, '#.......#............#'), '######################'], boat: { x: 19.5, y: 1.5 }, shells: [{ x: 19.5, y: 9.5 }], player: { x: 11.5, y: 5.5 }, npcs: [{ kind: R, x: 3.5, y: 5.5, beat: [{ x: 3.5, y: 5.5 }, { x: 14.5, y: 3.5 }] }, { kind: S, x: 3.5, y: 3.5, beat: [{ x: 3.5, y: 3.5 }, { x: 14.5, y: 8.5 }] }, { kind: R, x: 3.5, y: 8.5, beat: [{ x: 3.5, y: 8.5 }, { x: 12.5, y: 8.5 }] }] }),
    init: w => { w.grid.gates[0].open = false; w.grid.gates[0].until = 400; }, puppet: (w, t, o) => t === 60 ? { teleport: o.fx({ x: 19.5, y: 1.5 }) } : {},
    judge: (F, { fx }) => { const g = mean(F.slice(20, 400).map(grind)), bx = fx({ x: 8.5, y: 0 }).x, side = Math.sign(fx({ x: 11, y: 0 }).x - bx); const out = [0, 1, 2].map(i => { const k = F.findIndex((f, j) => j > 400 && (f.n[i][0] - bx) * side > 1); return k < 0 ? 999 : k - 400; }); const v = mean(out.map(k => curve(k, 300, 90))); return .5 * curve(g, .3, .02) * Math.min(1, v * 3) + .5 * v; } },
  // Two beats share a lane one body wide.
  lane: { ticks: 1300, level: () => ({ rows: ['######################', '#....############....#', '#....############....#', '#....................#', '#....############....#', '#....############....#', '######################'], boat: far, shells: [far], player: { x: 1.5, y: 1.5 }, npcs: [{ kind: R, x: 3.5, y: 3.5, beat: [{ x: 3.5, y: 3.5 }, { x: 18.5, y: 3.5 }] }, { kind: S, x: 18.5, y: 3.5, beat: [{ x: 18.5, y: 3.5 }, { x: 3.5, y: 3.5 }] }, { kind: R, x: 18.5, y: 1.5, beat: [{ x: 18.5, y: 1.5 }, { x: 2.5, y: 5.5 }] }] }),
    ghost: true, puppet: () => ({}), judge: (F, { fx }) => mean([0, 1, 2].map(i => { let side = 0, legs = 0; const c = 11; for (const f of F) { const x = f.n[i][0] - c, s = Math.abs(x) > 5.5 ? Math.sign(x) : 0; if (s && side && s !== side) legs++; if (s) side = s; } return curve(legs, 1, 9); })) },
  // One sound from an empty corner. Someone near should look; then life goes on.
  lure: { ticks: 900, level: () => ({ rows: ['##########################', ...row(4, '#...........#............#'), '#........................#', ...row(4, '#...........#............#'), '##########################'], boat: far, shells: [far], player: far, npcs: [{ kind: R, x: 14.5, y: 5.5, beat: [{ x: 14.5, y: 5.5 }, { x: 14.5, y: 2.5 }] }, { kind: R, x: 17.5, y: 8.5, beat: [{ x: 17.5, y: 8.5 }, { x: 14.5, y: 8.5 }] }, { kind: S, x: 23.5, y: 2.5, beat: [{ x: 23.5, y: 2.5 }, { x: 23.5, y: 8.5 }] }] }),
    ghost: true, puppet: (w, t, o) => { if (t === 60) w.noise(o.fx({ x: 9.5, y: 8.5 }), 'shell', 9.5); return {}; },
    judge: (F, o) => { const q = o.fx({ x: 9.5, y: 8.5 }), k = F.findIndex((f, j) => j > 60 && [0, 1, 2].some(i => near(f, i, q, 3.2))); if (k < 0) return 0; const b = [0, 1, 2].map(i => o.lv.npcs[i].beat); const home = [0, 1, 2].map(i => { let last = 60; F.forEach((f, j) => { if (j > 60 && f.n[i][3] !== 'calm') last = j; }); const on = F.slice(-160).some(f => near(f, i, b[i][0], 1.2)) && F.slice(-160).some(f => near(f, i, b[i][1], 1.2)); return on ? curve(last - 60, 700, 450) : 0; }); return .5 * curve(k - 60, 260, 130) + .5 * mean(home); } },
  // The player is glimpsed behind a barred window, there and gone every second.
  glimpse: { ticks: 360, level: () => ({ rows: ['########################', ...row(5, '#......................#'), '#####G#G#G#G#G#G#G######', ...row(5, '#......................#'), '########################'], boat: { x: 22.5, y: 11.5 }, shells: [{ x: 22.5, y: 10.5 }], player: { x: 8.5, y: 9.5 }, npcs: [{ kind: R, x: 7.5, y: 2.5, beat: [{ x: 7.5, y: 2.5 }, { x: 16.5, y: 2.5 }] }, { kind: R, x: 14.5, y: 3.5, beat: [{ x: 14.5, y: 3.5 }, { x: 5.5, y: 3.5 }] }] }),
    init: w => w.grid.gates.forEach(g => { g.open = false; g.until = 1e9; }), puppet: (w, t, o) => ({ teleport: Math.floor(t / 10) % 2 ? { x: 1e3, y: 1e3 } : o.fx({ x: 9.5 + Math.floor(t / 60) % 2 * 2, y: 9 }) }),
    judge: (F, o, ev) => { const flips = ev.filter(e => e.type === 'mood').length / 2, turns = mean([0, 1].map(i => reversals(F, i, () => true))) / (F.length / 600), trod = F.reduce((a, f, k) => k ? a + Math.hypot(f.n[0][0] - F[k - 1].n[0][0], f.n[0][1] - F[k - 1].n[0][1]) : 0, 0), noticed = ev.some(e => e.mood === 'hunting') && trod > 4; return noticed ? .45 * curve(flips, 9, 3) + .3 * curve(turns, 35, 12) + .25 * curve(mean(F.map(grind)), .4, .08) : 0; } },
  // Pebbles from one corner, again and again; then real feet somewhere else.
  pebbles: { ticks: 1000, level: () => ({ rows: ['##############################', ...row(4, '#.........#........#.........#'), '#............................#', ...row(6, '#.........#........#.........#'), '#............................#', ...row(3, '#.........#........#.........#'), '##############################'], boat: far, shells: [far], player: far, npcs: [{ kind: R, x: 12.5, y: 5.5, beat: [{ x: 12.5, y: 5.5 }, { x: 17.5, y: 5.5 }] }, { kind: R, x: 16.5, y: 9.5, beat: [{ x: 16.5, y: 9.5 }, { x: 12.5, y: 9.5 }] }, { kind: S, x: 13.5, y: 12.5, beat: [{ x: 13.5, y: 12.5 }, { x: 17.5, y: 12.5 }] }, { kind: R, x: 14.5, y: 2.5, beat: [{ x: 14.5, y: 2.5 }, { x: 17.5, y: 2.5 }] }] }),
    ghost: true, puppet: (w, t, o) => { if (PEBBLES.includes(t)) w.noise(o.fx({ x: 6.5, y: 9.5 }), 'steps', 13); if (t >= 860 && t < 880 && t % 5 === 0) w.noise(o.fx({ x: 23.5, y: 9.5 }), 'steps', 13); return {}; },
    judge: (F, o) => { const came = (t, q, d) => [0, 1, 2, 3].filter(i => { const a = Math.hypot(F[t].n[i][0] - q.x, F[t].n[i][1] - q.y); return F.slice(t, t + d).some(f => { const b = Math.hypot(f.n[i][0] - q.x, f.n[i][1] - q.y); return b < 3.5 || a - b > 4; }); }).length, A = o.fx({ x: 6.5, y: 9.5 }), B = o.fx({ x: 23.5, y: 9.5 }), first = [0, 1, 1, .5, .1][came(60, A, 140)], late = mean([4, 5].map(k => [1, .6, .2, 0, 0][came(PEBBLES[k], A, 130)])), real = came(860, B, 130) ? 1 : 0; return .4 * first + (first ? .3 * late + .3 * real : 0); } },
  // The player circles a block, always away from the nearest warden, a little faster than anyone can run.
  circle: { ticks: 700, group: true, level: () => ({ rows: ['##########################', '#........................#', '#........................#', '#...##################...#', ...row(5, '#...##################...#'), '#...##################...#', '#........................#', '#........................#', '##########################'], boat: { x: 24.5, y: 6.5 }, shells: [{ x: 24.5, y: 1.5 }], player: { x: 9.5, y: 2 }, npcs: [{ kind: R, x: 2.5, y: 2.5, beat: [{ x: 2.5, y: 2.5 }, { x: 6.5, y: 2 }] }, { kind: S, x: 3.5, y: 1.5, beat: [{ x: 3.5, y: 1.5 }, { x: 6.5, y: 1.5 }] }, { kind: R, x: 1.5, y: 1.5, beat: [{ x: 1.5, y: 1.5 }, { x: 5.5, y: 2 }] }] }),
    puppet: (w, t, o) => { const C = [{ x: 2.3, y: 2 }, { x: 23.7, y: 2 }, { x: 23.7, y: 11 }, { x: 2.3, y: 11 }], L = [21.4, 9, 21.4, 9], T = 60.8; const at = s => { s = ((s % T) + T) % T; let k = 0; while (s > L[k]) s -= L[k++]; const a = C[k], b = C[(k + 1) % 4], u = s / L[k]; return o.fx({ x: a.x + (b.x - a.x) * u, y: a.y + (b.y - a.y) * u }); };
      const S = w.ring ??= { s: 7.2, dir: 1, till: 0, path: Array.from({ length: 122 }, (_, i) => at(i / 2)) }; if (t < 15) return {}; const pos = n => { let b = 0, bd = 1e9; S.path.forEach((q, i) => { const d = Math.hypot(q.x - n.x, q.y - n.y); if (d < bd) { bd = d; b = i / 2; } }); return b; }; S.s = pos(w.p);
      if (t >= S.till) { let f = 99, b = 99; for (const n of w.npcs) { if (!w.grid.sight(w.p, n, false)) continue; const d = ((pos(n) - S.s) % T + T) % T; f = Math.min(f, d); b = Math.min(b, T - d); } const want = f < b ? -1 : 1; if (want !== S.dir && Math.min(f, b) < 7) { S.dir = want; S.till = t + 12; } } return { move: at(S.s + S.dir * 1.5), speed: .37 }; },
    judge: (F, o, ev) => { const k = F.findIndex((f, j) => j > 40 && f.n.some((n, i) => Math.hypot(n[0] - f.px, n[1] - f.py) < 2.2)), real = ev.filter(e => e.type === 'honest').length; return .6 * (k < 0 ? 0 : curve(k, 600, 110)) + .4 * curve(real, 0, 5); } },
  // Seen, then gone without a trace.
  vanish: { ticks: 1100, level: () => ({ rows: ['##############################', ...row(6, '#........#.........#.........#'), '#............................#', '####.#########.#########.#####', '#............................#', ...row(6, '#........#.........#.........#'), '##############################'], boat: { x: 1.5, y: 15.5 }, shells: [{ x: 27.5, y: 13.5 }, { x: 14.5, y: 13.5 }, { x: 27.5, y: 2.5 }], player: { x: 17.5, y: 6.5 }, npcs: [{ kind: R, x: 11.5, y: 5.5, beat: [{ x: 11.5, y: 5.5 }, { x: 14.5, y: 2.5 }] }, { kind: S, x: 11.5, y: 2.5, beat: [{ x: 11.5, y: 2.5 }, { x: 16.5, y: 2.5 }] }, { kind: R, x: 6.5, y: 5.5, beat: [{ x: 6.5, y: 5.5 }, { x: 2.5, y: 2.5 }] }] }),
    puppet: (w, t, o) => t >= 45 ? { teleport: { x: 1e3, y: 1e3 } } : t > 25 ? { move: o.fx({ x: 24.5, y: 7.5 }), run: true } : {},
    judge: (F, o) => { const seen = new Set(); let used = 0; F.slice(45, 400).forEach(f => f.n.forEach((n, i) => { if (n[3] !== 'calm') { const k = Math.floor(n[0] / 3) + ',' + Math.floor(n[1] / 3); if (!seen.has(k)) seen.add(k); } })); const who = [0, 1, 2].filter(i => F.slice(45, 300).some(f => f.n[i][3] !== 'calm')).length; if (!who) return 0; const back = [0, 1, 2].map(i => { let last = 0; F.forEach((f, j) => { if (f.n[i][3] !== 'calm') last = j; }); const b = o.lv.npcs[i].beat; return F.slice(-250).some(f => near(f, i, b[0], 1.2)) && F.slice(-250).some(f => near(f, i, b[1], 1.2)) ? curve(last, 850, 550) : 0; }); return .55 * curve(seen.size, 8, 34) + .45 * mean(back); } },
};
function reversals(F, i, ok) { let c = 0, pv = null; for (let k = 5; k < F.length; k += 5) { const a = F[k - 5].n[i], b = F[k].n[i], v = [b[0] - a[0], b[1] - a[1]], l = Math.hypot(...v); if (l < .35) continue; if (pv && ok(F[k], i) && k - pv.k <= 15 && (v[0] * pv.v[0] + v[1] * pv.v[1]) / l / pv.l < -.7) c++; pv = { v, l, k }; } return c; }

// ---------- one night, boiled down ----------
function digest(r, tr) {
  const F = r.frames, E = r.events, T = F.length, min = T / 600, nN = F[0].n.length, out = {};
  const lost = 6 - r.hearts; out.lost = lost; out.result = r.result; out.ticks = T;
  const at = E.filter(e => e.type === 'hit').map(e => e.t), burst = Math.max(0, ...at.map(t => at.filter(u => u >= t && u - t < 150).length)), late = at.some(t => t > T / 2);
  out.night = r.result === 'home' ? [0, .1, .5, 1, 1, .55][lost] * (burst > 3 ? .5 : burst > 2 ? .75 : 1) * (late ? 1 : .75) : r.result === 'dawn' ? .1 : 0; out.burst = burst;
  // fairness of every blow that landed
  let fair = 0, hits = 0, prev = -99; out.unfair = {};
  for (const e of E) if (e.type === 'hit') {
    hits++; let v = 0; for (let k = Math.min(e.t, T - 1); k >= e.windStart && F[k].n[e.id][5]; k--) v++;
    let face = 0; for (let k = Math.max(0, e.t - 100); k < e.t; k++) if (F[k].n[e.id][5] && F[k].n[e.id][3] === 'hunting') face++;
    const why = v < e.react + 3 ? 'unreadable' : face < 10 ? 'no warning face' : e.t - prev < 15 ? 'hit while reeling' : null; if (why) out.unfair[why] = (out.unfair[why] || 0) + 1; else fair++; prev = e.t;
  }
  out.hits = hits; out.fair = fair;
  const land = E.filter(e => e.type === 'blow').map(e => { const n = F[Math.min(e.t, T - 1)].n[e.id], d = Math.hypot(n[0] - F[Math.min(e.t, T - 1)].px, n[1] - F[Math.min(e.t, T - 1)].py), sling = d > 2.6; return { id: e.id, d, t: e.t + (sling ? d / .8 : 0) }; }).filter(e => e.d < 9).sort((a, b) => a.t - b.t);
  out.blows = land.length; out.pairs = land.filter((e, i) => i && land[i - 1].id !== e.id && e.t - land[i - 1].t < 3).length;
  // group shape
  let duo = 0, clump = 0, side = 0, crowd = 0, busy = 0;
  const press = [], idle = []; let lastWind = -99, idleTicks = 0, watch = 0, watchFrom = -1, stuck = 0, stuckN = 0;
  F.forEach((f, k) => {
    const near = f.n.map((n, i) => ({ i, n, d: Math.hypot(n[0] - f.px, n[1] - f.py) })).filter(q => q.n[3] === 'hunting' && q.d < 8); if (f.n.some(n => n[2] === 'windup')) lastWind = k;
    if (near.length) busy++; if (near.length > 1) {
      duo++; let c = 0; for (let a = 0; a < near.length; a++) for (let b = 0; b < a; b++) if (Math.hypot(near[a].n[0] - near[b].n[0], near[a].n[1] - near[b].n[1]) < 1.4) c = 1; clump += c;
      const an = near.map(q => Math.atan2(q.n[1] - f.py, q.n[0] - f.px)).sort((a, b) => a - b); let gap = an[0] + 2 * Math.PI - an[an.length - 1]; for (let a = 1; a < an.length; a++) gap = Math.max(gap, an[a] - an[a - 1]); side += Math.min(1, (2 * Math.PI - gap) / 2.6);
    }
    if (near.filter(q => q.n[2] === 'windup').length > 2 || near.filter(q => q.d < 2.4).length > 2) crowd++;
    press.push(f.n.some((n, i) => n[5] && Math.hypot(n[0] - f.px, n[1] - f.py) < 6.5 && (n[3] === 'hunting' || n[2] === 'windup' || k && Math.hypot(n[0] - F[k - 1].n[i][0], n[1] - F[k - 1].n[i][1]) > .22)) ? 1 : 0);
    if (near.some(q => q.d < 4 && q.n[2] === 'ready' && q.n[4])) { if (watchFrom < 0) watchFrom = k; if (k - Math.max(lastWind, watchFrom) > 60) idleTicks++; } else watchFrom = -1;
    f.n.forEach((n, i) => { if (n[7]) { stuckN++; if (k >= 15 && F.slice(k - 14, k + 1).every(g => g.n[i][7]) && Math.hypot(n[0] - F[k - 15].n[i][0], n[1] - F[k - 15].n[i][1]) < .3) stuck++; } });
  });
  Object.assign(out, { duo, clump, side, crowd, busy, idle: idleTicks, stuck, stuckN });
  // the cast: what an onlooker could tell about each warden
  const wp = r.level.npcs; out.cast = wp.map((n, i) => {
    const c = { temper: n.temper, kind: n.kind, time: T, hunt: 0, move: 0, ahead: 0, away: 0, blows: 0, winds: [] };
    F.forEach((f, k) => { const q = f.n[i], dx = q[0] - f.px, dy = q[1] - f.py, d = Math.hypot(dx, dy); if (Math.min(...n.beat.map(b => Math.hypot(b.x - q[0], b.y - q[1]))) > 10) c.away++; if (q[3] !== 'hunting' || d > 12) return; c.hunt++; const g = F[Math.max(0, k - 8)], vx = f.px - g.px, vy = f.py - g.py, v = Math.hypot(vx, vy); if (v > 1.2 && d > 1) { c.move++; if ((vx * dx + vy * dy) / v / d > .3) c.ahead++; } });
    for (const e of E) if (e.type === 'windup' && e.id === i) { c.blows++; c.winds.push([e.t, e.wind]); } return c; });
  // the last run: from the last shell to the boat
  const ls = E.filter(e => e.type === 'shell').pop(); if (ls && ls.left === 0) { const G = F.slice(ls.t), b = r.level.boat; out.last = { seen: curve(G.filter(f => f.n.some(n => n[5] && n[3] === 'hunting' && Math.hypot(n[0] - f.px, n[1] - f.py) < 8)).length, 0, Math.min(40, G.length * .5)), cut: G.some(f => { const dp = Math.hypot(b.x - f.px, b.y - f.py); return f.n.some(n => { const d = Math.hypot(n[0] - f.px, n[1] - f.py); return n[5] && d < 7 && d > .5 && n[3] === 'hunting' && dp > 2 && ((b.x - f.px) * (n[0] - f.px) + (b.y - f.py) * (n[1] - f.py)) / dp / d > .5; }); }) ? 1 : 0, blow: E.some(e => e.type === 'honest' && e.t >= ls.t) ? 1 : 0 }; }
  const s2 = E.find(e => e.type === 'shell' && e.left === 2), early = F.slice(100, s2 ? s2.t : T); out.camp = early.length ? early.filter(f => f.n.some(n => n[3] !== 'hunting' && Math.hypot(n[0] - r.level.boat.x, n[1] - r.level.boat.y) < 5)).length / early.length : 0;
  // is a limping player still in danger? time limping, and blows then that would have landed on a sleeper
  const lim = F.findIndex(f => f.hearts <= 2); out.limp = lim < 0 ? 0 : T - lim; out.limpReal = lim < 0 ? 0 : E.filter(e => e.type === 'honest' && e.t > lim + 10).length;
  // rhythm: join pressed spells less than 2.5 s apart; then longest spell under pressure and longest quiet
  let longest = 0, from = -1, lastP = -99, quiet = 0; press.forEach((v, k) => { if (v) { if (k - lastP > 25) { if (lastP >= 0 || k > 0) quiet = Math.max(quiet, k - Math.max(lastP, 0)); from = k; } lastP = k; longest = Math.max(longest, k - from); } }); quiet = Math.max(quiet, T - Math.max(0, lastP));
  out.spell = longest / 10; out.quiet = quiet / 10;
  out.flips = E.filter(e => e.type === 'mood').length / nN / min; out.turns = mean(F[0].n.map((_, i) => reversals(F, i, (f, i) => Math.hypot(f.n[i][0] - f.px, f.n[i][1] - f.py) > 7))) / min;
  out.shouts = E.filter(e => e.type === 'shout').length / min;
  const w = F.map(f => f.work).sort((a, b) => a - b); out.work = mean(w); out.peak = w[Math.floor(w.length * .995)]; out.load = Math.max(...r.load); out.errors = r.errors.length;
  return out;
}

// ---------- worker ----------
async function worker(file, lane) {
  const { World } = require('./fixtures/sim/engine.js'), { compile } = require('./fixtures/sim/host.js'), { makeMap } = require('./fixtures/sim/maps.js');
  const say = o => process.stdout.write(JSON.stringify(o) + '\n'); let script; try { script = compile(file); } catch (e) { say({ fatal: String(e.message).slice(0, 200) }); return; }
  const play = (w, max) => { let sum = 0; while (!w.over && w.t < max) { w.step(); sum += w.frames[w.frames.length - 1].work; if (sum > WORK_LIMIT) return null; } return w.run(max); };
  NIGHTS.forEach((n, i) => { if (i % LANES !== lane) return; const tr = PLAYERS[n.p]; const lv = makeMap(n.m[0], n.m[1], n.m[2]), r = play(new World(lv, tr, n.seed, script), 3000); if (r) r.level = lv; say({ night: i, d: r && digest(r, tr) }); });
  let j = 0; for (const name of Object.keys(PIECES)) for (const flip of [false, true]) { if (j++ % LANES !== lane) continue; const P = PIECES[name], o = piece(name, 0, flip); const w = new World(o.lv, base, 91 + j, script, { puppet: (w, t) => P.puppet(w, t, o) }); w.p.safeUntil = 1e9; if (P.ghost) { w.sees = (sees => function (n, q) { return q === w.p ? false : sees.call(w, n, q); })(w.sees); w.p.x = w.p.y = 1e3; } if (P.init) P.init(w); const r = play(w, P.ticks); say({ piece: name, flip, v: r && !w.rooms.some(q => q.dead) ? P.judge(r.frames, o, r.events) : 0 }); }
}

// ---------- parent ----------
async function main(dir, detail) {
  const file = path.resolve(dir, 'npc.js'), lines = [];
  if (existsSync(file)) await Promise.all(Array.from({ length: LANES }, (_, lane) => new Promise(done => {
    const c = spawn(process.execPath, ['--expose-internals', '--max-old-space-size=1500', SELF, '--worker', file, String(lane)], { stdio: ['ignore', 'pipe', 'ignore'] }); let buf = ''; const t = setTimeout(() => c.kill('SIGKILL'), TIMEOUT);
    c.stdout.on('data', b => buf += b); c.on('close', () => { clearTimeout(t); for (const l of buf.split('\n')) try { if (l) lines.push(JSON.parse(l)); } catch { } done(); });
  })));
  const fatal = !existsSync(file) ? 'npc.js is missing' : lines.find(l => l.fatal)?.fatal, D = NIGHTS.map((n, i) => { const l = lines.find(l => l.night === i); return l && l.d ? { ...l.d, p: n.p, tier: PLAYERS[n.p].tier, m: n.m } : null; }), ok = D.filter(Boolean), sum = k => ok.reduce((a, d) => a + d[k], 0), avg = k => mean(ok.map(d => d[k]));
  const parts = [], add = (name, max, v, why) => parts.push({ name, points: Math.round(clamp(v) * max * 10) / 10, max, why: fatal ? 'Did not load: ' + fatal : why }), f = (v, n = 2) => +(v || 0).toFixed(n), share = ok.length / NIGHTS.length;
  // Wardens that never trouble anybody cannot be fair, well-spaced, believable or cheap.
  const alive = share * curve(sum('blows') / (ok.length || 1), 1, 7) * curve(mean(ok.map(d => d.lost > 0 ? 1 : 0)), .2, .7);

  const byP = Object.keys(PLAYERS).map(p => [p, mean(D.map((d, i) => NIGHTS[i].p === p ? (d ? d.night : 0) : null).filter(v => v !== null))]), tiers = TIERS.map(t => mean(byP.filter(([p]) => PLAYERS[p].tier === t).map(q => q[1])));
  const small = mean(D.map((d, i) => { const q = NIGHTS[i].m[2]?.squad; return q && (q.length < 4 || new Set(q).size < 2) ? (d ? d.night : 0) : null; }).filter(v => v !== null)), ch = .4 * mean(tiers) + .4 * Math.min(...tiers) + .2 * small;
  add('A close night for every player', 28, curve(ch, .3, .8), `night quality, 1 is best: ${byP.map(([p, v]) => `${p} ${f(v)}`).join(', ')}; small or one-kind squads ${f(small)}; home ${f(mean(ok.map(d => d.result === 'home' ? 1 : 0)))}, mean hearts lost ${f(avg('lost'), 1)}`);
  const ff = sum('hits') ? sum('fair') / sum('hits') : 0, pr = sum('blows') ? sum('pairs') / sum('blows') : 1, un = {}; ok.forEach(d => Object.entries(d.unfair).forEach(([k, v]) => un[k] = (un[k] || 0) + v));
  add('Fair warning before harm', 8, alive * (.75 * curve(ff, .7, .98) + .25 * curve(pr, .15, .02)), `${f(ff)} of ${sum('hits')} landed blows were fair (${Object.entries(un).map(([k, v]) => `${k} ${v}`).join(', ') || 'no complaints'}); ${f(pr)} of blows arrived together with another`);
  const pc = {}; for (const k of Object.keys(PIECES)) pc[k] = mean([false, true].map(flip => lines.find(l => l.piece === k && l.flip === flip)?.v || 0));
  const cl = sum('clump') / (sum('duo') || 1), si = sum('side') / (sum('duo') || 1), cr = sum('crowd') / (sum('busy') || 1), L = ok.map(d => d.last).filter(Boolean), lr = k => mean(L.map(d => d[k])), camp = curve(avg('camp'), .5, .2);
  const shape = curve(sum('duo') / (sum('ticks') || 1), .02, .15) * (.4 * curve(cl, .35, .06) + .45 * curve(si, .3, .7) + .15 * curve(cr, .1, .01)), run = (.3 * curve(lr('seen'), .2, .85) + .4 * curve(lr('cut'), .2, .85) + .3 * curve(lr('blow'), .1, .6)) * (.5 + .5 * camp);
  add('Hunts as a squad and uses the ground', 20, alive * (.4 * shape + .22 * pc.circle + .38 * run), `while two or more hunt: bunched ${f(cl)} of the time, spread ${f(si)} (1 = opposite sides), crowded ${f(cr)}; circling player ${f(pc.circle)}; last run home: hunted ${f(lr('seen'))}, headed off ${f(lr('cut'))}, struck at ${f(lr('blow'))}; loitering at the boat early ${f(avg('camp'))}`);
  // cast: compare tempers over all nights
  const C = ok.flatMap(d => d.cast), T = k => C.filter(c => c.temper === k), rat = (l, a, b) => l.reduce((x, c) => x + c[a], 0) / (l.reduce((x, c) => x + c[b], 0) || 1), dev = []; C.forEach(c => c.winds.forEach((q, i) => { if (i && q[0] - c.winds[i - 1][0] < 600) dev.push(Math.abs(q[1] - c.winds[i - 1][1])); }));
  const wm = d => t => mean(d.cast.filter(c => c.temper === t && c.winds.length).flatMap(c => c.winds.map(q => q[1]))), gaps = [], steps = []; ok.forEach(d => { const m = wm(d), h = m('hothead'), x = m('fox'), y = m('sentry'); if (h && y) gaps.push(y - h); if (h && x && y) steps.push(Math.min(x - h, y - x)); });
  const steady = curve(mean(dev), 3.5, .8) * curve(dev.length / (ok.length || 1), 2, 6), apart = .6 * curve(mean(gaps), 0, 5) + .4 * curve(mean(steps), 0, 2), sayR = [R, S].map(k => { const all = C.filter(c => c.kind === k && c.temper !== 'hothead'), h = C.filter(c => c.kind === k && c.temper === 'hothead'); return rat(h, 'blows', 'time') / (rat(all, 'blows', 'time') || 1); }), keen = curve(mean(sayR), 1, 1.8);
  const stay = rat(T('sentry').map(c => ({ ...c, all: 1 })), 'away', 'all') / (mean(ok.map(d => d.ticks)) || 1), ah = rat(T('fox'), 'ahead', 'move'), ao = rat(C.filter(c => c.temper !== 'fox'), 'ahead', 'move'), works = curve(rat(T('sentry'), 'blows', 'hunt') * 600, .1, 1);
  add('A cast the player can learn', 18, alive * (.25 * steady + .2 * apart + .18 * keen + .17 * curve(stay, .3, .03) * works + .2 * curve(ah - ao, 0, .15)), `wind-ups by the same warden differ by ${f(mean(dev), 1)} ticks from one to the next; sentries wind up ${f(mean(gaps), 1)} ticks longer than hotheads; hotheads strike ${f(mean(sayR), 1)} times as often as others; sentries off their ground ${f(stay)} of the time; foxes ahead of a moving player ${f(ah)} against ${f(ao)}`);
  const st = sum('stuck') / (sum('stuckN') || 1), W8 = { detour: 1, shutin: 1, lane: 1.5, lure: .5, glimpse: 1, vanish: 1, pebbles: 3 }, tot = Object.values(W8).reduce((a, b) => a + b, 0);
  add('Recovers, and is not fooled twice', 8, .85 * Object.entries(W8).reduce((a, [k, w]) => a + w * pc[k], 0) / tot + .15 * alive * curve(st, .06, .01), `${Object.keys(W8).map(k => `${k} ${f(pc[k])}`).join(', ')}; stuck ${f(st, 3)} of walking time`);
  const m = fn => mean(ok.map(fn)), sp = m(d => d.result === 'downed' ? 0 : curve(d.spell, 50, 24)), qu = m(d => d.result === 'downed' ? 0 : curve(d.quiet, 60, 30)), fl = m(d => curve(d.flips, 7.5, 3)), tu = m(d => curve(d.turns, 6, 1.5)), id = 1 - clamp(sum('idle') / (sum('busy') || 1) / .1), sh = m(d => curve(d.shouts, 70, 30)), danger = sum('limp') > 3000 ? sum('limpReal') / (sum('limp') / 300) : 0;
  add('Rhythm, nerve and real danger', 13, alive * (.2 * sp + .1 * qu + .15 * fl + .08 * tu + .1 * id + .07 * sh + .3 * curve(danger, .1, .9)), `longest pressure ${f(avg('spell'), 0)} s, longest quiet ${f(avg('quiet'), 0)} s, mood changes ${f(avg('flips'), 1)} and about-turns ${f(avg('turns'), 1)} per warden-minute, idle in reach ${f(sum('idle') / (sum('busy') || 1))}, shouts ${f(avg('shouts'), 0)} per minute; honest blows at a limping player ${f(danger)} per half minute`);
  add('CPU cost', 5, alive * (.5 * m(d => curve(d.work, 400, 100)) + .4 * m(d => curve(d.peak, 1200, 350)) + .1 * m(d => curve(d.load, 200000, 60000))), `squad work per tick: mean ${f(avg('work'), 0)}, worst ticks ${f(avg('peak'), 0)}; load ${f(avg('load'), 0)}`);
  const res = { score: Math.round(parts.reduce((a, p) => a + p.points, 0) * 10) / 10, parts }; if (detail) res.detail = { alive: f(alive), errors: sum('errors'), nights: ok.map(d => `${d.p} | ${d.m[1]}-${d.m[0]} | ${d.result} lost ${d.lost} t${d.ticks / 10} blows ${d.blows} spell ${f(d.spell, 0)} quiet ${f(d.quiet, 0)} flips ${f(d.flips, 1)} burst ${d.burst} night ${f(d.night)} last ${d.last ? [f(d.last.seen, 1), d.last.cut, d.last.blow].join("/") : "-"} limp ${d.limp / 10} ${d.limpReal}`) }; console.log(JSON.stringify(res, null, 1));
}
const a = process.argv.slice(2);
if (a[0] === '--worker') await worker(a[1], +a[2]); else if (!a[0]) { console.error('usage: node score.mjs <candidate folder>'); process.exitCode = 1; } else await main(a[0], a.includes('--detail'));
