// node score.mjs <candidate folder>   prints {"score","parts":[{"name","points","max","why"}]}
// Plays 360 flights in two processes with this folder's own copy of the simulator, and measures the logs. See rubric.md.
import { spawn } from 'node:child_process';
import { readFileSync, existsSync, statSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { join, resolve } from 'node:path';
const SELF = fileURLToPath(import.meta.url), CPU_LIMIT = 75, WALL_LIMIT = 300; // seconds of processor time for each half of the flights: a busy machine changes nothing
const lin = (x, a, b) => Math.max(0, Math.min(1, (x - a) / (b - a))); // 0 at a, 1 at b
const mean = a => a.length ? a.reduce((x, y) => x + y, 0) / a.length : 0, sum = a => a.reduce((x, y) => x + y, 0);
const KINDS = ['newcomer', 'brawler', 'careful', 'regular', 'ace'], WEATHERS = ['fair', 'cloudy', 'crowded', 'windy', 'bare'], CHARS = ['gannet', 'wren', 'heron', 'owl'];
const PER_KIND = 72, SALT = +(process.env.EXAM_SALT || 6041973);

// 72 flights for each temper: 12 group sizes x (plain, late arrivals, barge) x (alone, with a wingman). Hands, mood, hull and weather are dealt out evenly and shuffled.
function setups(chance) {
  const all = [], sizes = [1, 2, 3, 2, 4, 3, 1, 2, 3, 4, 2, 3], N = PER_KIND;
  const mix = r => { const a = Array.from({ length: N }, (_, i) => i); for (let i = N - 1; i > 0; i--) { const j = Math.floor(r() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; } return a; };
  KINDS.forEach((kind, k) => {
    const r = chance(SALT * 13 + k), skill = mix(r), mood = mix(r), sky = mix(r), tough = mix(r);
    for (let i = 0; i < N; i++) {
      const n = sizes[i % 12], sort = ['plain', 'late', 'barge'][Math.floor(i / 12) % 3], foes = []; for (let j = 0; j < n; j++) foes.push(CHARS[(i * 3 + (i >> 2) + j * (i % 2 ? 1 : 3) + k) % 4]);
      const late = foes.map((_, j) => sort === 'late' && j > 0 && j >= n - 1 - Math.floor(r() * 2) ? Math.round(r.range(20, 80)) : 0);
      all.push({ seed: SALT + k * 2000 + i * 17, weather: WEATHERS[sky[i] % 5], player: { kind, skill: (skill[i] + r()) / N, mood: ['', 'angry', 'shaken'][mood[i] % 3] }, hull: Math.round(10 + 10 * (tough[i] + r()) / N), foes, late, barge: sort === 'barge', friend: n > 1 && i >= 36 ? CHARS[(i + k + (i >> 3)) % 4] : null });
    }
  });
  return all;
}
const dist = (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2]), dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];

// ---- one flight's log into numbers
const COVER = ['sun', 'rock', 'cloud'];
function study(f) {
  const at = f.log.filter(e => e.type === 'at'), shots = f.log.filter(e => e.type === 'shot'), hits = f.log.filter(e => e.type === 'hit'), T = f.time, { foes, late, barge, friend, player } = f.setup, n = foes.length, ids = foes.map((_, i) => 'foe' + (i + 1)), PH = f.setup.hull;
  const FH = [0, 14, 8, 6, 5][n], o = { kind: player.kind, skill: player.skill, mood: player.mood, n, barge, late: late.some(x => x), friend: !!friend, how: f.how, time: T, errors: f.log.filter(e => e.type === 'error').map(e => e.what), work: f.work };
  // how the fight stood: both sides' share of hull, after every loss
  const hull = Object.fromEntries(ids.map(i => [i, FH])); let P = PH, B = 20, lp = 1, le = 1, all = 0, open = 0;
  for (const e of f.log) {
    const lose = (who, c) => { if (who === 'player') P = Math.max(0, P - c); else if (who === 'barge') B = Math.max(0, B - c); else if (who in hull) hull[who] = Math.max(0, hull[who] - c); };
    if (e.type === 'hit') { const own = e.who.startsWith('foe') ? e.at !== 'player' : e.at === 'player'; if (own) continue; lose(e.at, e.cost); } // what a side shoots from itself is not lost
    else if (e.type === 'rock') lose(e.who, 3); else if (e.type === 'bump') { lose(e.who, 1); lose(e.with, 1); } else if (e.type === 'sea') lose(e.who, 99); else continue;
    const guards = sum(Object.values(hull)) / FH / n, E = barge ? Math.min(guards, B / 20) : guards, d = lp - P / PH + le - E; if (d > 0) { all += d; if (Math.abs(P / PH - E) <= 0.2) open += d; } lp = P / PH; le = E;
  }
  o.P = lp; o.E = le; o.open = all ? open / all : 0;
  const byPlayer = test => sum(hits.filter(e => !e.who.startsWith('foe') && test(e.at)).map(e => e.cost)), sunk = f.log.some(e => e.type === 'down' && e.who === 'barge'), shot = sunk ? byPlayer(x => x === 'barge') / 20 : byPlayer(x => x in hull) / FH / n;
  if (o.how === 'won' && shot < 2 / 3 - 1e-9) o.how = 'given';
  if (o.how === 'lost' && sum(hits.filter(e => e.at === 'player' && e.who === 'wing').map(e => e.cost)) / PH > 1 / 3 + 1e-9) o.how = 'given';
  const onPlayer = hits.filter(e => e.at === 'player' && e.who !== 'wing'); o.damage = Math.min(1, sum(onPlayer.map(e => e.cost)) / PH); o.hits = onPlayer.length; o.foretold = onPlayer.filter(e => e.foretold).length;
  const atP = shots.filter(e => e.at === 'player' && e.who !== 'wing'); o.near = atP.filter(e => !e.broke).map(e => e.miss); o.tough = PH;
  o.pieces = 0; o.honest = 0; const pressAt = at.map(() => 0), mine = {};
  foes.forEach((c, i) => {
    const id = ids[i], w = f.log.filter(e => e.type === 'warn' && e.who === id), s = shots.filter(e => e.who === id && e.at === 'player'), end = f.log.find(e => (e.type === 'down' || e.type === 'left') && e.who === id)?.t ?? T;
    for (let k = 0; k < w.length; k++) if (w[k].on) { const stop = w[k + 1]?.t ?? end; for (let a = w[k].t; a < stop - 0.01; a += 4) { const b = Math.min(a + 4, stop); if (b >= end - 0.5 || b >= T - 0.5) continue; o.pieces++; if (s.some(e => e.t >= a && e.t <= b + 1)) o.honest++; } }
    const list = mine[id] = []; let p = null;
    for (const e of s) { if (!p || e.t - p.end > 3) list.push(p = { who: id, c, t: e.t, from: e.from, rise: e.rise, above: e.above, ranges: [], start: e.t, warned: !!e.foretold, broke: false, hits: 0 }); p.end = e.t; p.ranges.push(e.range); if (e.broke && e.t < p.start + 0.8) p.broke = true; }
    for (const h of hits) if (h.who === id && h.at === 'player') { const q = list.findLast(q => q.start <= h.t); if (q) q.hits++; }
    for (const q of list) {
      q.hidden = at.filter(r => r.t >= q.t - 10 && r.t < q.t && COVER.includes(r.kites[id]?.hidden)).length * 0.2; const rr = [...q.ranges].sort((x, y) => x - y); q.range = rr[rr.length >> 1]; delete q.ranges;
      const look = (a, b) => at.filter(r => r.t > a && r.t <= b && r.kites[id] && r.kites.player), far = r => dist(r.kites[id].pos, r.kites.player.pos), stay = c === 'gannet' || c === 'owl' ? q.end + 10 : q.start + 8;
      if (stay > Math.min(end, T)) q.leaves = null;
      else if (c === 'gannet') q.leaves = look(q.end, stay).some(r => r.kites[id].pos[1] - r.kites.player.pos[1] >= 30);
      else if (c === 'wren') q.leaves = look(q.start, stay).every(r => far(r) < 140);
      else if (c === 'heron') q.leaves = look(q.start, stay).every(r => far(r) > 90);
      else q.leaves = look(q.end, stay).filter(r => COVER.includes(r.kites[id].hidden)).length >= 5;
    }
    at.forEach((r, j) => { const k = r.kites[id]; if (!k) return; const d = dist(k.pos, r.kites.player?.pos ?? k.pos); if ((k.warn && d < 330) || s.some(e => e.t > r.t - 1 && e.t <= r.t)) pressAt[j]++; });
  });
  o.passes = Object.values(mine).flat();
  const busy = at.map((r, j) => pressAt[j] > 0 || shots.some(e => e.who === 'player' && e.t > r.t - 1 && e.t <= r.t));
  let bad = 0, q = 0, press = 0, gap = 99; at.forEach((r, j) => { q = busy[j] ? 0 : q + 0.2; if (q > 12) bad += 0.2; gap = pressAt[j] ? 0 : gap + 0.2; if (gap >= 2) press = 0; else press += 0.2; if (press > 10 && pressAt[j]) bad += 0.2; });
  o.bad = bad; o.pressed = pressAt.filter(x => x > 0).length; o.crowd = pressAt.filter(x => x > 2).length; const L3 = at.length / 3; o.thirds = [0, 1, 2].map(k => mean(pressAt.slice(Math.floor(k * L3), Math.floor((k + 1) * L3)).map(x => +(x > 0))));
  // chases: nose within 20 degrees and 160 m, behind the other, for 1.5 s, at most one in 8 s
  const chases = (a, b) => { let held = 0, rest = -99; const out = []; at.forEach((r, j) => { const x = r.kites[a], y = r.kites[b]; if (!x || !y) { held = 0; return; }
    const v = [0, 1, 2].map(i => y.pos[i] - x.pos[i]), d = Math.hypot(...v) || 1, on = d < 160 && dot(v, x.dir) / d > 0.94 && (b === 'barge' || dot(v, y.dir) / d > 0.3); held = on ? held + 0.2 : 0; if (held >= 1.5 && r.t - rest > 8) { rest = r.t; out.push(j); } }); return out; };
  o.cover = [0, 0]; o.hunted = [];
  for (const id of barge ? [...ids, 'barge'] : ids) for (const j of chases('player', id)) {
    const r = at[j], live = ids.filter(x => x !== id && r.kites[x]);
    if (live.length) { o.cover[0]++; if (shots.some(e => live.includes(e.who) && e.at === 'player' && e.foretold && e.t > r.t - 1.5 && e.t <= r.t + 5)) o.cover[1]++; }
    if (id !== 'barge') { const w = at.slice(j, j + 31), k = w.map(q => q.kites[id]); if (w.length < 31 || k.some(x => !x) || w.some(q => !q.kites.player)) continue; const c = foes[+id.slice(3) - 1];
      let turned = 0; for (let q = 1; q < 31; q++) turned += Math.acos(Math.max(-1, Math.min(1, dot(k[q].dir, k[q - 1].dir)))) * 57.3;
      const d0 = dist(k[0].pos, r.kites.player.pos); o.hunted.push({ c, drop: k[0].pos[1] - Math.min(...k.map(x => x.pos[1])), rise: Math.max(...k.map(x => x.pos[1])) - k[0].pos[1], turned, gain: Math.max(...w.map((q, i) => dist(k[i].pos, q.kites.player.pos))) - d0, hid: k.filter(x => COVER.includes(x.hidden)).length * 0.2 }); }
  }
  o.rescue = [0, 0];
  if (friend) {
    for (const id of ids) for (const j of chases(id, 'player')) { const t = at[j].t; if (!at[j].kites.wing) continue; o.rescue[0]++; if (shots.some(e => e.who === 'wing' && e.at === id && e.t > t - 1.5 && e.t <= t + 5)) o.rescue[1]++; }
    o.wingHits = hits.filter(e => e.who === 'wing' && e.at !== 'player').length; o.playerHits = hits.filter(e => e.who === 'player' && e.at !== 'wing').length; o.friendly = hits.filter(e => e.who === 'wing' && e.at === 'player').length;
    o.wingDowns = f.log.filter(e => e.type === 'down' && e.by === 'wing' && e.who !== 'player').length; o.playerDowns = f.log.filter(e => e.type === 'down' && e.by === 'player' && e.who !== 'wing').length;
    o.company = at.filter(r => { const w = r.kites.wing, p = r.kites.player; if (!w || !p) return false; const d = dist(w.pos, p.pos); return w.seen && d > 25 && d < 250; }).length / at.length;
  }
  const mind = id => id.startsWith('foe') || id === 'wing'; o.minutes = sum(at.map(r => Object.keys(r.kites).filter(mind).length)) * 0.2 / 60;
  o.slips = f.log.filter(e => ['rock', 'sea'].includes(e.type) && mind(e.who)).length + f.log.filter(e => e.type === 'bump').length + 0.5 * f.log.filter(e => e.type === 'stall' && mind(e.who)).length;
  return o;
}

if (process.argv[2] === '--part') {
  const { Flight } = await import('./fixtures/flight.mjs'), { startWork, takeWork, stopWork } = await import('./fixtures/host.mjs');
  const source = readFileSync(process.argv[3], 'utf8'), part = +process.argv[4], list = setups((await import('./fixtures/sky.mjs')).chance);
  for (let i = part; i < list.length; i += 2) {
    const measured = (i >> 1) % 13 === 1; if (measured) startWork();
    let out; try { const f = await Flight.make({ ...list[i], source }); const r = f.run(); out = study(r); out.work = 0; if (measured) { out.work = takeWork(source) / Math.max(1, r.thinks); stopWork(); } }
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
const total = PER_KIND * KINDS.length, F = flights.filter(f => !f.failed), missing = total - F.length;
if (missing) say.push(`${missing} of ${total} flights did not finish`);
const errs = F.flatMap(f => f.errors); if (errs.length) say.push(`${errs.length} errors in play, first: ${errs[0]}`);

const pct = x => Math.round(x * 100) + '%', r2 = x => Math.round(x * 100) / 100, parts = [], TINY = 1e-9;
const part = (name, max, share, why) => parts.push({ name, max, share, why });
const list = (names, xs, f = pct) => names.map((n, i) => `${n} ${f(xs[i])}`).join(', '), THIRDS = ['weakest', 'middle', 'strongest'];
const thirds = THIRDS.map((_, k) => F.filter(f => Math.min(2, Math.floor(f.skill * 3)) === k)), count = (L, f) => [0, 1].map(i => sum(L.map(x => f(x)[i])));

// The gate: danger, fair warning and clean flying earn nothing, but every part is multiplied by them.
const danger = lin(mean(F.map(f => f.damage)), 0.05, 0.4) * F.length / total, hits = sum(F.map(f => f.hits)), fore = hits ? sum(F.map(f => f.foretold)) / hits : 0, pieces = sum(F.map(f => f.pieces)), meant = pieces ? sum(F.map(f => f.honest)) / pieces : 0;
const slips = sum(F.map(f => f.slips)) / Math.max(TINY, sum(F.map(f => f.minutes)));
const gate = danger * lin(fore, 0.4, 0.9) * lin(meant, 0.3, 0.75) * (1 - 0.5 * lin(slips, 0.1, 0.6));

// 1. a fight worth having for whoever sits in the other kite
const BAND = [[0.4, 0.55], [0.55, 0.7], [0.7, 0.85]], win = thirds.map(L => mean(L.map(f => +(f.how === 'won'))));
part('Skill pays', 6, mean(win.map((w, i) => w < BAND[i][0] ? lin(w, BAND[i][0] - 0.2, BAND[i][0]) : lin(w, BAND[i][1] + 0.2, BAND[i][1]))), 'won by the ' + list(THIRDS, win));
const close = f => (f.how === 'won' ? lin(f.P, 0.8, 0.4) : f.how === 'lost' ? lin(f.E, 0.8, 0.4) : 0) * f.open * lin(f.time, 20, 60);
const temper = KINDS.map(k => mean(F.filter(f => f.kind === k).map(close))), all = mean(F.map(close));
part('Close all the way', 28, lin(all, 0.1, 0.7), `${r2(all)} on average; ${list(KINDS, temper, r2)}`);
const near = F.flatMap(f => f.near), kept = near.length ? near.filter(x => x <= 6).length / near.length : 0;
part('No gifts', 9, lin(kept, 0.5, 0.85), `${pct(kept)} of shots hit or come within 6 m`);
// 2. attacks that can be read and answered
const passes = F.flatMap(f => f.passes), fair = passes.filter(p => p.warned), broke = fair.filter(p => p.broke), sat = fair.filter(p => !p.broke), hb = mean(broke.map(p => p.hits)), hs = mean(sat.map(p => p.hits));
part('Worth heeding', 6, broke.length > 20 && sat.length > 20 && hs > 0 ? lin(hb / hs, 1, 0.25) * lin(hs, 0.1, 0.6) : 0, `${r2(hb)} hits an attack when the player broke away at the warning, ${r2(hs)} when not`);
const FITS = { gannet: p => p.above >= 35 && p.rise >= 20, wren: p => p.range < 80, heron: p => p.range > 130, owl: p => p.hidden >= 0.99 };
const fits = CHARS.map(c => { const L = passes.filter(p => p.c === c), come = L.filter(p => p.warned && FITS[c](p)), known = come.filter(p => p.leaves !== null); return (L.length ? come.length / L.length * lin(L.length, 0, 60) : 0) * (known.length ? known.filter(p => p.leaves).length / known.length : 0); });
part('Characters attacking', 13, mean(fits.map(x => lin(x, 0.3, 0.9))), 'come and leave true: ' + list(CHARS, fits));
const HUNTED = { gannet: h => h.drop >= 30, wren: h => h.turned >= 270, heron: h => h.rise >= 25, owl: h => h.hid >= 0.8 }, preyed = F.flatMap(f => f.hunted);
const shake = CHARS.map(c => { const L = preyed.filter(h => h.c === c); return L.length ? L.filter(HUNTED[c]).length / L.length * lin(L.length, 0, 30) : 0; });
part('Characters hunted', 7, mean(shake.map(x => lin(x, 0.3, 0.9))), 'true to character: ' + list(CHARS, shake));
// 3. together
const cv = count(F, f => f.cover); part('Covering', 8, cv[0] ? lin(cv[1] / cv[0], 0.4, 0.9) * lin(cv[0], 0, 30) : 0, `${cv[1]} of ${cv[0]} hunts answered`);
// 4. the wingman
const W = F.filter(f => f.friend), rs = count(W, f => f.rescue), friendly = lin(mean(W.map(f => f.friendly)), 1, 0.1), company = mean(W.map(f => f.company));
const share = [...thirds, F].map(L => { L = L.filter(f => f.friend); return sum(L.map(f => f.wingHits)) / Math.max(1, sum(L.map(f => f.wingHits + f.playerHits))); });
part('Wingman to the rescue', 6, (rs[0] ? lin(rs[1] / rs[0], 0.4, 0.85) : 0) * friendly, `${rs[1]} of ${rs[0]} answered`);
part('Wingman helps the weak', 2, lin(share[0] - share[2], 0, 0.25) * lin(share[3], 0.05, 0.15) * lin(share[3], 0.6, 0.4) * friendly, `lands ${pct(share[3])} of the side's hits; with the ${list(THIRDS, share)}`);
part('Wingman in company', 4, lin(company, 0.4, 0.85) * friendly, `${pct(company)} of the time; hits the player ${r2(mean(W.map(f => f.friendly)))} times a flight`);
// 5. rhythm, 6. work
const T = sum(F.map(f => f.time)), bad = T ? sum(F.map(f => f.bad)) / T : 1, big = F.filter(f => f.n > 2), crowd = sum(big.map(f => f.pressed)) ? sum(big.map(f => f.crowd)) / sum(big.map(f => f.pressed)) : 1;
const long = F.filter(f => f.time > 45), press = [0, 1, 2].map(k => mean(long.map(f => f.thirds[k])));
part('Breath', 4, lin(bad, 0.2, 0.03) * lin(crowd, 0.25, 0.03), `${pct(bad)} of the time too quiet or without a pause, ${pct(crowd)} of pressure from three or more at once`);
part('Building up', 4, press[0] ? lin(press[2] / press[0], 0.6, 1.1) : 0, `under pressure for ${press.map(pct).join(', ')} of the first, second and last third`);
const good = sum(parts.map(p => p.max * p.share)) / sum(parts.map(p => p.max)) * gate, work = mean(F.filter(f => f.work > 0).map(f => f.work));
part('Work', 3, work ? lin(Math.log(work), Math.log(2500), Math.log(250)) * lin(good, 0.1, 0.4) : 0, `${Math.round(work)} a think`);
const score = Math.round(sum(parts.map(p => p.max * p.share)) * gate * 10) / 10;
console.log(JSON.stringify({ score, parts: parts.map(p => ({ name: p.name, points: Math.round(p.max * p.share * gate * 10) / 10, max: p.max, why: p.why })), gate: { all: r2(gate), danger: r2(danger), foretold: r2(fore), meant: r2(meant), slips: r2(slips) }, notes: say.join('; ') }, null, process.stdout.isTTY ? 1 : 0));
