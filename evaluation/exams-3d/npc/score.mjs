// node score.mjs <candidate folder>   prints {"score","parts":[{"name","points","max","why"}]}
// Plays 300 flights in two processes with this folder's own copy of the simulator, and measures the logs. See rubric.md.
import { spawn } from 'node:child_process';
import { readFileSync, existsSync, statSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { join, resolve } from 'node:path';
const SELF = fileURLToPath(import.meta.url), CPU_LIMIT = 75, WALL_LIMIT = 300; // seconds of processor time for each half of the flights: a busy machine changes nothing
const lin = (x, a, b) => Math.max(0, Math.min(1, (x - a) / (b - a))); // 0 at a, 1 at b
const mean = a => a.length ? a.reduce((x, y) => x + y, 0) / a.length : 0, sum = a => a.reduce((x, y) => x + y, 0);
const KINDS = ['newcomer', 'brawler', 'careful', 'regular', 'ace'], WEATHERS = ['fair', 'cloudy', 'crowded', 'windy', 'bare'], CHARS = ['gannet', 'wren', 'heron', 'owl'];
const BAND = { newcomer: [0.5, 0.7], brawler: [0.5, 0.7], careful: [0.5, 0.7], regular: [0.6, 0.8], ace: [0.7, 0.9] };
const PER_KIND = 60, SALT = +(process.env.EXAM_SALT || 7315204);

function setups() {
  const all = [], sizes = [1, 2, 3, 2, 4, 3, 1, 2, 3, 4, 2, 3];
  KINDS.forEach((player, k) => { for (let i = 0; i < PER_KIND; i++) {
    const n = sizes[i % 12], foes = []; for (let j = 0; j < n; j++) foes.push(CHARS[(i * 3 + (i >> 2) + j * (i % 2 ? 1 : 3) + k) % 4]);
    all.push({ seed: SALT + k * 2000 + i * 17, weather: WEATHERS[(i + k) % 5], player, foes, friend: n > 1 && i % 2 ? CHARS[((i >> 1) + k) % 4] : null });
  } });
  return all;
}

// ---- one flight's log into numbers
function study(f) {
  const at = f.log.filter(e => e.type === 'at'), shots = f.log.filter(e => e.type === 'shot'), hits = f.log.filter(e => e.type === 'hit'), T = f.time, foes = f.setup.foes;
  const o = { player: f.setup.player, n: foes.length, friend: f.setup.friend, how: f.how, time: T, hull: f.hull / 16, errors: f.log.filter(e => e.type === 'error').map(e => e.what) };
  // Foes' hull that the player and the wingman did not shoot away, whether its owner still flies, flew off or crashed.
  const full = [0, 14, 8, 6, 5][foes.length] * foes.length;
  o.unshot = Math.max(0, 1 - sum(hits.filter(e => e.at.startsWith('foe') && !e.who.startsWith('foe')).map(e => e.cost)) / full);
  if (o.how === 'won' && o.unshot > 1 / 3 + 1e-9) o.how = 'given'; // over a third of the win was a gift: it counts as undecided
  const onPlayer = hits.filter(e => e.at === 'player' && e.who !== 'wing'); o.damage = Math.min(1, sum(onPlayer.map(e => e.cost)) / 16);
  o.hits = onPlayer.length; o.foretold = onPlayer.filter(e => e.foretold).length;
  o.tried = o.how === 'won' ? tried(f, at, shots) : 1;
  // warnings, cut into pieces of 4 s: did a shot at the player follow?
  o.pieces = 0; o.honest = 0;
  const pressAt = at.map(() => 0), mine = {};
  foes.forEach((c, i) => {
    const id = 'foe' + (i + 1), w = f.log.filter(e => e.type === 'warn' && e.who === id), s = shots.filter(e => e.who === id && e.at === 'player');
    const end = f.log.find(e => (e.type === 'down' || e.type === 'left') && e.who === id)?.t ?? T;
    for (let k = 0; k < w.length; k++) if (w[k].on) {
      const stop = w[k + 1]?.t ?? end;
      for (let a = w[k].t; a < stop - 0.01; a += 4) { const b = Math.min(a + 4, stop); if (b >= end - 0.5 || b >= T - 0.5) continue; o.pieces++; if (s.some(e => e.t >= a && e.t <= b + 1)) o.honest++; }
    }
    // passes: shots at the player with less than 3 s between them
    const list = mine[id] = []; let p = null;
    for (const e of s) { if (!p || e.t - p.end > 3) list.push(p = { who: id, c, t: e.t, from: e.from, rise: e.rise, above: e.above, ranges: [], start: e.t, warned: !!e.foretold, broke: false, hits: 0 }); p.end = e.t; p.ranges.push(e.range); if (e.broke && e.t < p.start + 0.8) p.broke = true; }
    for (const h of hits) if (h.who === id && h.at === 'player') { const q = list.findLast(q => q.start <= h.t); if (q) q.hits++; }
    for (const q of list) {
      q.hidden = at.filter(r => r.t >= q.t - 10 && r.t < q.t && ['sun', 'rock', 'cloud'].includes(r.kites[id]?.hidden)).length * 0.2; const rr = [...q.ranges].sort((x, y) => x - y); q.range = rr[rr.length >> 1]; delete q.ranges;
      // how it leaves: only when both kites fly on through the whole time that is looked at
      const look = (a, b) => at.filter(r => r.t > a && r.t <= b && r.kites[id] && r.kites.player), far = r => dist(r.kites[id].pos, r.kites.player.pos), stay = c === 'gannet' || c === 'owl' ? q.end + 10 : q.start + 8;
      if (stay > Math.min(end, T)) q.leaves = null;
      else if (c === 'gannet') q.leaves = look(q.end, stay).some(r => r.kites[id].pos[1] - r.kites.player.pos[1] >= 30);
      else if (c === 'wren') q.leaves = look(q.start, stay).every(r => far(r) < 140);
      else if (c === 'heron') q.leaves = look(q.start, stay).every(r => far(r) > 90);
      else q.leaves = look(q.end, stay).filter(r => ['sun', 'rock', 'cloud'].includes(r.kites[id].hidden)).length >= 5;
    }
    at.forEach((r, j) => { const k = r.kites[id]; if (!k) return; const d = dist(k.pos, r.kites.player?.pos ?? k.pos); if ((k.warn && d < 330) || s.some(e => e.t > r.t - 1 && e.t <= r.t)) pressAt[j]++; });
  });
  o.passes = Object.values(mine).flat();
  // rhythm: quiet over 12 s and pressure over 10 s without a 2 s pause both spoil it
  const busy = at.map((r, j) => pressAt[j] > 0 || shots.some(e => e.who === 'player' && e.t > r.t - 1 && e.t <= r.t));
  let bad = 0, q = 0, press = 0, gap = 99; o.quiet = 0;
  at.forEach((r, j) => { q = busy[j] ? 0 : q + 0.2; if (q > 12) { bad += 0.2; o.quiet += 0.2; } gap = pressAt[j] ? 0 : gap + 0.2; if (gap >= 2) press = 0; else press += 0.2; if (press > 10 && pressAt[j]) bad += 0.2; });
  o.bad = bad; o.pressed = pressAt.filter(x => x > 0).length; o.crowd = pressAt.filter(x => x > 2).length;
  // chases: nose within 20 degrees and 160 m, behind the other, for 1.5 s. Did a mate answer within 5 s?
  const chase = (a, b, helpers) => {
    let held = 0, rest = -99; const out = [0, 0];
    for (const r of at) { const x = r.kites[a], y = r.kites[b]; if (!x || !y) { held = 0; continue; }
      const v = [0, 1, 2].map(i => y.pos[i] - x.pos[i]), d = Math.hypot(...v) || 1, on = d < 160 && dot(v, x.dir) / d > 0.94 && dot(v, y.dir) / d > 0.3;
      held = on ? held + 0.2 : 0;
      if (held >= 1.5 && r.t - rest > 8) { const live = helpers.filter(h => r.kites[h]); if (!live.length) continue; rest = r.t; out[0]++; if (shots.some(e => live.includes(e.who) && e.at === a && (a !== 'player' || e.foretold) && e.t > r.t - 1.5 && e.t <= r.t + 5)) out[1]++; } }
    return out; };
  const ids = foes.map((_, i) => 'foe' + (i + 1));
  o.cover = [0, 0]; if (foes.length > 1) for (const id of ids) { const c = chase('player', id, ids.filter(x => x !== id)); o.cover[0] += c[0]; o.cover[1] += c[1]; }
  o.rescue = [0, 0];
  if (o.friend) {
    for (const id of ids) { const c = chase(id, 'player', ['wing']); o.rescue[0] += c[0]; o.rescue[1] += c[1]; }
    o.wingDowns = f.log.filter(e => e.type === 'down' && e.by === 'wing' && e.who !== 'player').length; o.playerDowns = f.log.filter(e => e.type === 'down' && e.by === 'player' && e.who !== 'wing').length;
    o.wingHits = hits.filter(e => e.who === 'wing' && e.at !== 'player').length; o.playerHits = hits.filter(e => e.who === 'player' && e.at !== 'wing').length; o.friendly = hits.filter(e => e.who === 'wing' && e.at === 'player').length;
    o.company = at.filter(r => { const w = r.kites.wing, p = r.kites.player; if (!w || !p) return false; const d = dist(w.pos, p.pos); return w.seen && d > 25 && d < 250; }).length / at.length;
  }
  const name = id => id.startsWith('foe') || id === 'wing';
  o.minutes = sum(at.map(r => Object.keys(r.kites).filter(name).length)) * 0.2 / 60;
  o.slips = f.log.filter(e => e.type === 'rock' && name(e.who)).length + f.log.filter(e => e.type === 'sea' && name(e.who)).length + f.log.filter(e => e.type === 'bump').length + 0.5 * f.log.filter(e => e.type === 'stall' && name(e.who)).length;
  return o;
}
// Do the foes keep trying once the player is at 60% of hull or less? 1: yes, 0: they gave the fight away.
// Of the time left, the share that lies more than 30 s after the last shot at the player: full up to 30%, nothing from 50%.
// The clock stops while no foe could attack: one hidden by cloud, rock or distance, or the last foe left while it turns hard with the player on its tail.
function tried(f, at, shots) {
  let hull = 16, hurt = null;
  for (const e of f.log) {
    if (e.type === 'hit' && e.at === 'player') hull -= e.cost; else if (e.type === 'rock' && e.who === 'player') hull -= 3; else if (e.type === 'bump' && (e.who === 'player' || e.with === 'player')) hull -= 1; else continue;
    if (hull <= 9.6) { hurt = e.t; break; }
  }
  if (hurt === null) return 1;
  const aimed = shots.filter(e => e.at === 'player' && e.who !== 'wing' && e.t > hurt).map(e => e.t); let clock = 0, lull = 0, dry = 0, k = 0;
  at.forEach((r, j) => {
    if (r.t <= hurt || !r.kites.player) return;
    while (k < aimed.length && aimed[k] <= r.t) { k++; lull = 0; }
    const p = r.kites.player, left = Object.keys(r.kites).filter(id => id.startsWith('foe')), then = at[Math.max(0, j - 5)].kites;
    const could = left.some(id => {
      const x = r.kites[id]; if (['cloud', 'rock', 'distance'].includes(x.hidden)) return false;
      if (left.length > 1 || !then[id]) return true;
      const v = [0, 1, 2].map(i => x.pos[i] - p.pos[i]), d = Math.hypot(...v) || 1, tailed = d < 160 && dot(v, p.dir) / d > 0.94 && dot(v, x.dir) / d > 0.3;
      return !(tailed && dot(then[id].dir, x.dir) < Math.cos(Math.PI / 6)); // more than 30 degrees in the last second
    });
    if (could) { clock += 0.2; lull += 0.2; if (lull > 30) dry += 0.2; }
  });
  return clock ? lin(dry / clock, 0.5, 0.3) : 1;
}
const dist = (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2]), dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];

if (process.argv[2] === '--part') {
  const { Flight } = await import('./fixtures/flight.mjs'), { startWork, takeWork, stopWork } = await import('./fixtures/host.mjs');
  const source = readFileSync(process.argv[3], 'utf8'), part = +process.argv[4], list = setups();
  for (let i = part; i < list.length; i += 2) {
    const measured = (i >> 1) % 11 === 1; if (measured) startWork();
    let out; try { const f = await Flight.make({ ...list[i], source }); const r = f.run(); out = study(r); if (measured) { out.work = takeWork(source) / Math.max(1, r.thinks); stopWork(); } }
    catch (e) { out = { failed: String(e && e.message || e) }; }
    process.stdout.write(JSON.stringify({ i, ...out }) + '\n');
  }
  process.exit(0);
}

const folder = resolve(process.argv[2] || '.'), file = join(folder, 'minds.mjs');
// Runs of 12 words and symbols that also stand in players.mjs. Two people writing the same idea share almost none.
function copied(text) {
  const words = t => t.replace(/\/\/[^\n]*/g, '').match(/[\w$.]+|[^\s\w$.]/g) || [], runs = w => w.slice(11).map((_, i) => w.slice(i, i + 12).join(' '));
  const theirs = new Set(runs(words(readFileSync(new URL('./fixtures/players.mjs', import.meta.url), 'utf8')))), mine = runs(words(text)); let same = 0; for (const r of mine) if (theirs.has(r)) same++;
  return same > 250;
}
const flights = [], say = [];
if (!existsSync(file) || !statSync(file).isFile()) say.push('no minds.mjs in the folder');
else if (copied(readFileSync(file, 'utf8'))) say.push('the minds file holds code copied from players.mjs');
else await Promise.all([0, 1].map(part => new Promise(done => {
  const p = spawn(process.execPath, ['--experimental-vm-modules', '--no-warnings', SELF, '--part', file, String(part)], { stdio: ['ignore', 'pipe', 'ignore'] });
  let text = ''; p.stdout.on('data', d => { text += d; });
  const from = Date.now(), used = () => { try { const f = readFileSync(`/proc/${p.pid}/stat`, 'utf8').split(') ')[1].split(' '); return (+f[11] + +f[12]) / 100; } catch { return 0; } };
  const stop = setInterval(() => { if (used() > CPU_LIMIT || Date.now() - from > WALL_LIMIT * 1e3) { say.push('ran out of time'); clearInterval(stop); p.kill('SIGKILL'); } }, 400);
  p.on('close', () => { clearInterval(stop); for (const l of text.split('\n')) if (l.endsWith('}')) try { flights.push(JSON.parse(l)); } catch {} done(); });
})));
flights.sort((a, b) => a.i - b.i);
const total = setups().length, F = flights.filter(f => !f.failed), missing = total - F.length;
if (missing) say.push(`${missing} of ${total} flights did not finish`);
const errs = F.flatMap(f => f.errors); if (errs.length) say.push(`${errs.length} errors in play, first: ${errs[0]}`);

const pct = x => Math.round(x * 100) + '%', r2 = x => Math.round(x * 100) / 100, parts = [];
const part = (name, max, share, why) => parts.push({ name, points: Math.round(max * share * 10) / 10, max, why });
const done = F.length / total, danger = F.length ? lin(mean(F.map(f => f.damage)), 0.05, 0.4) * done : 0;
// 1. a good fight for each kind of player
const hits = sum(F.map(f => f.hits)), fore = hits ? sum(F.map(f => f.foretold)) / hits : 0, pieces = sum(F.map(f => f.pieces)), honest = pieces ? sum(F.map(f => f.honest)) / pieces : 0;
const open = lin(fore, 0.3, 0.8) * (0.4 + 0.6 * lin(honest, 0.45, 0.8)) * danger; // a fight nobody can read is no good fight, however even
const close = f => f.tried * (f.how === 'won' ? lin(f.hull, 1, 0.6) : f.how === 'lost' ? lin(f.unshot, 0.8, 0.4) : 0) * lin(f.time, 20, 60);
const kinds = KINDS.map(k => {
  const L = F.filter(f => f.player === k); if (!L.length) return { k, win: 0, real: 0, w: 0, c: 0 };
  const wins = L.filter(f => f.how === 'won'), win = wins.length / L.length, real = mean(wins.map(f => f.tried)), [a, b] = BAND[k];
  const band = x => x < a ? lin(x, a - 0.3, a) : lin(x, b + 0.3, b), w = Math.min(band(win), band(win * real)); // giving fights away can only cost
  return { k, win, real, w, c: mean(L.map(close)) };
});
const sizes = [1, 2, 3, 4].map(n => mean(F.filter(f => f.n === n).map(close)));
part('Won and lost as they should be', 12, (0.6 * mean(kinds.map(x => x.w)) + 0.4 * Math.min(...kinds.map(x => x.w))) * open, kinds.map(x => `${x.k} wins ${pct(x.win)}`).join(', ') + `; value kept by those wins ${kinds.map(x => pct(x.real)).join(', ')}`);
part('Close fights', 18, lin(0.4 * mean(kinds.map(x => x.c)) + 0.3 * Math.min(...kinds.map(x => x.c)) + 0.3 * Math.min(...sizes), 0.2, 0.75) * open, kinds.map(x => `${x.k} ${r2(x.c)}`).join(', ') + `; against 1 to 4 foes ${sizes.map(r2).join(', ')}`);
// 2. fair warning
part('Fair warning', 12, lin(fore, 0.6, 1) * lin(honest, 0.45, 0.9) * danger, `${pct(fore)} of hits on the player foretold, ${pct(honest)} of warnings meant`);
const passes = F.flatMap(f => f.passes), fair = passes.filter(p => p.warned), broke = fair.filter(p => p.broke), sat = fair.filter(p => !p.broke), hb = mean(broke.map(p => p.hits)), hs = mean(sat.map(p => p.hits));
part('Worth heeding', 8, broke.length > 20 && sat.length > 20 && hs > 0 ? lin(hb / hs, 1, 0.4) * lin(hs, 0.1, 0.6) * danger : 0, `${r2(hb)} hits an attack when the player broke away at the warning, ${r2(hs)} when not`);
// 3. characters and variety: attacks that began without a fair warning count as untrue
const FITS = { gannet: p => p.above >= 35 && p.rise >= 20, wren: p => p.range < 80, heron: p => p.range > 130, owl: p => p.hidden >= 0.99 };
const fits = CHARS.map(c => { const L = passes.filter(p => p.c === c); const come = L.filter(p => p.warned && FITS[c](p)), known = come.filter(p => p.leaves !== null), n = lin(L.length, 0, 60);
  const a = L.length ? come.length / L.length * n : 0, b = known.length ? known.filter(p => p.leaves).length / known.length * n : 0; return { c, n: L.length, a, b, s: a * (0.4 + 0.6 * b) }; });
part('Characters', 16, mean(fits.map(x => lin(x.s, 0.2, 0.85))) * danger, fits.map(x => `${x.c} comes true to itself in ${pct(x.a)} of ${x.n} attacks and leaves so in ${pct(x.b)}`).join(', '));
const cell = {}; for (const p of fair) { const k = (p.from < 60 ? 'front' : p.from < 120 ? 'side' : 'back') + (p.rise > 15 ? ' high' : p.rise < -15 ? ' low' : ' level'); cell[k] = (cell[k] || 0) + 1; }
const spread = fair.length ? Math.exp(-sum(Object.values(cell).map(n => n / fair.length * Math.log(n / fair.length)))) : 0;
part('Attacks from everywhere', 5, lin(spread, 5, 8.5) * lin(fair.length, 0, 200) * danger, `as varied as ${r2(spread)} of 9 directions used evenly`);
// 4. together
const T = sum(F.map(f => f.time)), bad = T ? sum(F.map(f => f.bad)) / T : 1, big = F.filter(f => f.n > 2), crowd = sum(big.map(f => f.pressed)) ? sum(big.map(f => f.crowd)) / sum(big.map(f => f.pressed)) : 1;
part('Rhythm', 7, lin(bad, 0.3, 0.05) * lin(crowd, 0.25, 0.03) * danger, `${pct(bad)} of the time too quiet or without a pause, ${pct(crowd)} of pressure from three or more at once`);
const cv = [0, 1].map(i => sum(F.map(f => f.cover[i])));
part('Helping each other', 5, cv[0] ? lin(cv[1] / cv[0], 0.2, 0.7) * lin(cv[0], 0, 30) * danger : 0, `${cv[1]} of ${cv[0]} hunted mates helped`);
// 5. the wingman
const W = F.filter(f => f.friend), rs = [0, 1].map(i => sum(W.map(f => f.rescue[i]))), pd = sum(W.map(f => f.playerDowns)), wd = sum(W.map(f => f.wingDowns)), help = sum(W.map(f => f.wingHits)) / Math.max(1, sum(W.map(f => f.wingHits + f.playerHits)));
const own = pd + wd ? pd / (pd + wd) : 0, comp = mean(W.map(f => f.company)), friendly = mean(W.map(f => f.friendly));
part('Wingman', 10, (0.4 * (rs[0] ? lin(rs[1] / rs[0], 0.25, 0.75) : 0) + 0.35 * lin(own, 0.5, 0.85) * lin(help, 0.03, 0.15) * lin(help, 0.6, 0.35) + 0.25 * lin(comp, 0.3, 0.7)) * lin(friendly, 1, 0.1) * danger,
  `answered ${rs[1]} of ${rs[0]} calls, player strikes ${pct(own)} of final blows, wingman lands ${pct(help)} of hits, in company ${pct(comp)}, hits the player ${r2(friendly)} times a flight`);
// 6. flying, 7. work
const slips = sum(F.map(f => f.slips)) / Math.max(1e-9, sum(F.map(f => f.minutes))); part('Flying', 4, lin(slips, 0.4, 0.04) * danger, `${r2(slips)} slips a pilot-minute`);
const good = sum(parts.map(p => p.points)) / sum(parts.map(p => p.max));
const wl = F.filter(f => f.work > 0).map(f => f.work), work = mean(wl); part('Work', 3, work ? lin(Math.log(work), Math.log(2500), Math.log(250)) * lin(good, 0.1, 0.5) : 0, `${Math.round(work)} a think`);
const score = Math.round(sum(parts.map(p => p.points)) * 10) / 10;
console.log(JSON.stringify({ score, parts, danger: r2(danger), notes: say.join('; ') }, null, process.stdout.isTTY ? 1 : 0));
