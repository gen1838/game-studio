'use strict';
// REFERENCE. Grown from the first calibration attempt (its movement, waves and lane manners), with a cast of tempers,
// steady learnable timing, cutting off, a contested last run and close shaves for limping players added.
// One copy per warden; everything shared travels in shouts.
//
// The squad hunts in waves. A wave opens when somebody sees the player, lasts a set time, and ends for everybody at once.
// How hard a wave presses depends on what the player has lost so far: `lost` is read from their look and from the hits seen
// or heard about. Three or four hearts is a good night, so wardens stop landing blows once the player limps.
module.exports = function create(info, api) {
  const TUNE = {
    wave: 200, waveBehind: 220, waveEasy: 140,   // ticks of pressure
    rest: 65, restBehind: 48, restEasy: 70,     // ticks of let-up after it
    hitGap: 45, hitGapBehind: 24,                // least time from one hit to the next arrival
    arriveGap: 17, oneTwo: 8,                              // least time between two arrivals from the squad
    pace: 200,                                   // one heart per this many ticks is on pace
    lastHeartWait: 170,                          // from three lost to four: only after this long
    late: 1700, last: 2250,                       // from here on, let them get home before dawn
    search: 240, lose: 90, minWind: 14, quickWind: 12, expertWind: 9, maxWind: 20, early: 2, shave: 90, up: .1, range: 6.5, stand: 4.5,
  };
  const ID = info.id, REEVE = info.kind === 'reeve', N = info.squad.length, M = info.map, W = M.w, H = M.h, SHELLS = M.shells, GATES = M.gates;
  const TEMPER = info.temper, HOT = TEMPER === 'hothead', FOX = TEMPER === 'fox', SENTRY = TEMPER === 'sentry', temperOf = {}; for (const q of info.squad) temperOf[q.id] = q.temper;
  const RUN = REEVE ? .34 : .30, kindOf = {}; for (const q of info.squad) kindOf[q.id] = q.kind;

  // ---- the ground, once -------------------------------------------------------------------------------------------
  const solid = new Uint8Array(W * H).fill(1), roomy = new Uint8Array(W * H), gateAt = new Int8Array(W * H).fill(-1), posts = [];
  for (let i = 0; i < W * H; i++) if (M.rows[(i / W) | 0][i % W] !== '#') solid[i] = 0;
  for (const g of GATES) gateAt[(g.y | 0) * W + (g.x | 0)] = g.id;
  for (let i = W + 1; i < W * (H - 1) - 1; i++) { // roomy: part of an open 2x2 block, so somebody can step aside here
    if (solid[i]) continue; const u = solid[i - W], d = solid[i + W], l = solid[i - 1], r = solid[i + 1];
    if ((!u && !l && !solid[i - W - 1]) || (!u && !r && !solid[i - W + 1]) || (!d && !l && !solid[i + W - 1]) || (!d && !r && !solid[i + W + 1])) roomy[i] = 1;
  }
  for (let k = 0; k < Math.ceil(W / 4) * Math.ceil(H / 4); k++) { // places worth searching, about four tiles apart
    const c = Math.ceil(W / 4), x = (k % c) * 4 + 2, y = ((k / c) | 0) * 4 + 2;
    for (const o of [0, 1, -1, W, -W, W + 1, -W - 1]) { const i = y * W + x + o; if (i > 0 && i < W * H && roomy[i]) { posts.push({ x: i % W + .5, y: ((i / W) | 0) + .5, at: -999 }); break; } }
  }

  // ---- what this warden believes ------------------------------------------------------------------------------------
  let t = 0, me = null, p = null, sense = null, out = null;
  const tally = new Array(N).fill(null);                           // per warden: blows shown to the player, and how many they dodged
  let dodgeFrom = -99, dodgeSeen = -99;
  const T = { x: 0, y: 0, vx: 0, vy: 0, t: -999, act: 'still' };  // the player, last seen or last told
  let lost = 0, lastHit = -999, look = null, taken = 0, still = 0, stillAt = -1, aimShell = null;
  let waveAt = 0, waveLive = -999, restTill = 0, arrive = -999;    // the squad's rhythm
  const huntAt = new Array(N).fill(-999), seekAt = new Array(N).fill(null);
  const shutAt = GATES.map(() => -999);
  const est = { reeve: 11, slinger: 11 };                          // the rhythm the player has probably learnt
  let mode = 'beat', since = 0, mood = 'calm', moodAt = -999, moodLog = [];
  let mineLands = -1, lastWind = 14, met = 0, slipped = 0,  lastHeard = -99, yieldBlow = false, faced = 0, engaged = 0, wind = null, lastSay = -99, want = null, lastRest = -999;
  let next = 0, goal = null, claim = { x: 0, y: 0, t: -999 }, lookCool = 0;

  // ---- moving ---------------------------------------------------------------------------------------------------------
  let path = null, pi = 0, gx = -99, gy = -99, pathAt = -999, waitGate = -1, noWay = false, throughGates = false;
  let bumps = 0, side = 0, sideTill = 0, stuck = 0, ox = 0, oy = 0, yielding = null, passAt = -999;
  const mine = () => t % N === ID;                                 // my turn for anything dear: one path per tick in the squad
  const tile = (x, y) => (y | 0) * W + (x | 0);
  const drop = () => { path = null; gx = -99; };
  function shutNow() { const a = []; for (const g of GATES) if (t - shutAt[g.id] < 130) a.push(g.id); return a; }
  function plan(x, y) {
    const avoid = shutNow();
    let q = api.path(me, { x, y }, { avoid: throughGates ? [] : avoid });
    if (!q && avoid.length && !throughGates) { throughGates = true; return; } // no way round: next turn, find the gate to wait at
    noWay = !q; waitGate = -1; gx = x; gy = y; pathAt = t; pi = 0;
    if (q && throughGates) for (let i = 0; i < q.length; i++) {
      const g = gateAt[tile(q[i].x, q[i].y)]; if (g < 0 || t - shutAt[g] >= 130) continue;
      waitGate = g; const G = GATES[g]; let k = i - 1; while (k > 0 && Math.abs(q[k].x - G.x) + Math.abs(q[k].y - G.y) < 1.6) k--;
      q = q.slice(0, k + 1); const e = q[k], d = Math.hypot(me.x - G.x, me.y - G.y);
      if (!e || Math.hypot(e.x - G.x, e.y - G.y) < 1.3) q = [{ x: G.x + (me.x - G.x) / (d || 1) * 1.6, y: G.y + (me.y - G.y) / (d || 1) * 1.6 }];
      break;
    }
    throughGates = false; path = q; if (q && q.length > 1) pi = 1;
  }
  // Walk to (x, y). `slack`: how far the goal may drift before the way is worked out again. True on arrival.
  function go(x, y, run, slack) {
    const d = Math.hypot(x - me.x, y - me.y); if (d < .4) return true;
    if (mine() && (!path || throughGates || Math.hypot(x - gx, y - gy) > slack || (waitGate >= 0 && t - pathAt > 40))) plan(x, y);
    if (!path) return false;
    let q = path[pi]; while (pi < path.length - 1 && Math.hypot(q.x - me.x, q.y - me.y) < .36) q = path[++pi];
    if (waitGate >= 0 && pi === path.length - 1 && Math.hypot(q.x - me.x, q.y - me.y) < .4) { out.face = GATES[waitGate]; return false; }
    out.move = q; out.speed = run ? 'run' : 'walk'; return false;
  }
  function straight(x, y, run) { out.move = { x, y }; out.speed = run ? 'run' : 'walk'; }

  // Nearest place to step aside, not going past `o`. {x, y, d} or null. Same sum for both wardens in a lane, so they agree.
  const stamp = new Int32Array(W * H), from = new Int32Array(W * H); let mark = 0;
  function aside(a, o, far) {
    const s = tile(a.x, a.y); let b = tile(o.x, o.y); if (b === s) { const l = Math.hypot(o.x - a.x, o.y - a.y) + .01; b = tile(o.x + (o.x - a.x) / l * .6, o.y + (o.y - a.y) / l * .6); if (b === s) b = -1; }
    const hx = Math.abs(a.x - o.x) > Math.abs(a.y - o.y); mark++; if (b >= 0) stamp[b] = mark; stamp[s] = mark; from[s] = 0;
    const q = [s]; let spare = null;
    for (let k = 0; k < q.length && k < 110; k++) {
      const i = q[k], x = i % W + .5, y = ((i / W) | 0) + .5, d = from[i];
      if (roomy[i] && d > 0) { const off = hx ? Math.abs(y - o.y) : Math.abs(x - o.x), r = Math.hypot(x - o.x, y - o.y); if (off >= 1.8 && r > far) return { x, y, d }; if (r > far && (!spare || (off >= .95 && spare.d === 98))) spare = { x, y, d: off >= .95 ? d + 2 : 98 }; }
      let j = i + 1; if (!solid[j] && stamp[j] !== mark && !(gateAt[j] >= 0 && t - shutAt[gateAt[j]] < 130)) { stamp[j] = mark; from[j] = d + 1; q.push(j); }
      j = i - 1; if (!solid[j] && stamp[j] !== mark && !(gateAt[j] >= 0 && t - shutAt[gateAt[j]] < 130)) { stamp[j] = mark; from[j] = d + 1; q.push(j); }
      j = i + W; if (!solid[j] && stamp[j] !== mark && !(gateAt[j] >= 0 && t - shutAt[gateAt[j]] < 130)) { stamp[j] = mark; from[j] = d + 1; q.push(j); }
      j = i - W; if (!solid[j] && stamp[j] !== mark && !(gateAt[j] >= 0 && t - shutAt[gateAt[j]] < 130)) { stamp[j] = mark; from[j] = d + 1; q.push(j); }
    }
    return spare;
  }

  // ---- talking ----------------------------------------------------------------------------------------------------------
  const r1 = v => Math.round(v * 10) / 10, r2 = v => Math.round(v * 100) / 100;
  // Every shout carries the whole of what matters, so one that is missed is mended by the next.
  function shout(k, extra) {
    if (t - lastSay < 5) { if (k !== 'near') want = [k, extra]; return false; }
    lastSay = t; want = null;
    out.say = { k, p: t - T.t < 200 ? [r1(T.x), r1(T.y), r2(T.vx), r2(T.vy), T.t] : 0, l: lost, lh: lastHit, w: waveAt, wl: waveLive, r: restTill, a: arrive, sv: shaveAt, s: taken, n: [r1(met), r1(slipped)], h: mode === 'hunt' ? 1 : 0, e: extra || 0 };
    return true;
  }
  function listen(heard) {
    for (const h of heard) {
      const m = h.msg; if (!m || !m.k) continue; lastHeard = t;
      if (m.p && m.p[4] > T.t) { T.x = m.p[0]; T.y = m.p[1]; T.vx = m.p[2]; T.vy = m.p[3]; T.t = m.p[4]; T.act = 'walk'; }
      if (m.lh > lastHit + 6) { hitBefore = lastHit; lastHit = m.lh; lost = Math.max(lost + 1, m.l); } else if (m.l > lost) lost = m.l;
      if (m.wl > waveLive) { waveLive = m.wl; waveAt = waveAt && t - waveAt < 300 ? Math.min(waveAt, m.w || t) : m.w; }
      if (m.r > restTill) { restTill = m.r; waveAt = 0; }
      if (m.a > arrive) arrive = m.a; if (m.sv > shaveAt) shaveAt = m.sv; taken |= m.s; huntAt[h.from] = m.h ? t : -999;
      tally[h.from] = m.n;
      if ((m.k === 'hit' || m.k === 'dodged') && m.e) learn(kindOf[h.from], m.e);
      if (m.k === 'wind') { if (wind && wind.at === h.t && h.from < ID && Math.abs(m.a - wind.lands) < TUNE.oneTwo) yieldBlow = true; } // we both began at once: the lower number keeps the blow
      else if (m.k === 'look') claim = { x: m.e[0], y: m.e[1], t };
      else if (m.k === 'lost' && m.e) seekAt[h.from] = { x: m.e[0], y: m.e[1], t };
      else if (m.k === 'pass' && m.e[0] === ID) asked(h, m.e[1]);
    }
  }
  // A player learns the rhythm of the blows that reach them, hit or dodged; so do we, to stay off the beat they expect.
  function learn(kind, w) { est[kind] += (w - est[kind]) * .35; }

  // ---- giving way in a lane -----------------------------------------------------------------------------------------------
  function asked(h, theirs) {
    if (yielding || me.state !== 'ready') return; const a = aside(me, h, 0), d = a ? a.d : 99;
    if (a && (d < theirs || (d === theirs && ID > h.from))) yielding = { ...a, id: h.from, at: t, there: 0 };
    else passAt = t - 21; // I have the right of way: say so soon if we are still nose to nose
  }
  function jam() { // a mate stopped my last step
    const b = me.bumped; if (!b || b[0] !== 'n') { if (bumps > 0) bumps -= .5; return; }
    bumps++; const id = +b.slice(4); let m = null; for (const q of sense.mates) if (q.id === id) m = q;
    if (!m) return;
    if (roomy[tile(me.x, me.y)] && bumps < 14) { if (t > sideTill) { side = 1; sideTill = t + 5; } return; } // room here: both step to their right
    if (bumps >= 3 && t - passAt > 25 && waitGate < 0) { const a = aside(me, m, 0); passAt = t; shout('pass', [id, a ? a.d : 99]); }
  }
  function giveWay() {
    const y = yielding; let m = null, d = 9; for (const q of sense.mates) { const e = Math.hypot(q.x - me.x, q.y - me.y); if (e < d) { d = e; m = q; } }
    if (Math.hypot(y.x - me.x, y.y - me.y) < .3) { if (!y.there) y.there = t; if (m) out.face = { x: m.x, y: m.y }; if ((t - y.there > 10 && d > 1.6) || t - y.there > 60) { yielding = null; drop(); } }
    else { if (t - y.at > 90) { yielding = null; drop(); return; } go(y.x, y.y, true, .1); }
  }

  // ---- reading the player ---------------------------------------------------------------------------------------------------
  function observe() {
    const s = sense;
    for (const g of s.gates) { if (g.open) { if (t - shutAt[g.id] < 130 && (waitGate === g.id || path)) drop(); shutAt[g.id] = -999; } else { if (t - shutAt[g.id] >= 130) drop(); shutAt[g.id] = t; } }
    if (me.bumped && me.bumped[0] === 'g') { const g = +me.bumped.slice(5); if (t - shutAt[g] >= 130) drop(); shutAt[g] = t; }
    for (const m of s.mates) if (m.mood === 'hunting') huntAt[m.id] = t; else huntAt[m.id] = -999;
    if (t % 7 === ID % 7) for (let i = 0; i < SHELLS.length; i++) { if (taken >> i & 1) continue; const dx = SHELLS[i].x - me.x, dy = SHELLS[i].y - me.y, d = Math.hypot(dx, dy); if (d < 9 && (dx * Math.cos(me.facing) + dy * Math.sin(me.facing)) > .6 * d && !s.shells.includes(i) && api.sight(me, SHELLS[i])) taken |= 1 << i; }
    for (const q of s.noises) if (q.kind === 'shell') { for (let i = 0; i < SHELLS.length; i++) if (Math.hypot(SHELLS[i].x - q.x, SHELLS[i].y - q.y) < 1.6) taken |= 1 << i; }
    if (s.last) { if (s.last === 'hit') { hitSeen(); learn(info.kind, lastWind); shout('hit', lastWind); } else if (s.last === 'dodged') { learn(info.kind, lastWind); shout('dodged', lastWind); } else if (s.last === 'countered') { met++; slipped++; } else if (s.last === 'missed' && arrive === mineLands) arrive = t - 8; }
    if (p) {
      T.x = p.x; T.y = p.y; T.t = t; T.act = p.act; look = p.look;
      if (p.act !== 'reel' || t % 4 === 0) { const k = p.act === 'dodge' ? 1 : .5; T.vx += (p.vx - T.vx) * k; T.vy += (p.vy - T.vy) * k; }
      if (p.act === 'dodge') { if (t - dodgeSeen > 1) dodgeFrom = t; dodgeSeen = t; }
      if (p.act === 'reel' && t - lastHit > 6) hitSeen();
      const lo = look === 'fresh' ? 0 : look === 'hurt' ? 2 : 4; lost = Math.max(lo, Math.min(lo + 1, lost));
      if (mood === 'hunting' && Math.abs(p.x - me.x) < 9.5 && Math.abs(p.y - me.y) < 6.6) faced++;
      if (p.act === 'still') { // standing on a shell: it will be gone in a moment
        still++; if (still === 9) { stillAt = -1; for (let i = 0; i < SHELLS.length; i++) if (Math.hypot(SHELLS[i].x - p.x, SHELLS[i].y - p.y) < .8) stillAt = i; }
      } else { if (stillAt >= 0) taken |= 1 << stillAt; stillAt = -1; still = 0; }
      if (t % 4 === ID % 4) nextShell();
    } else { still = 0; stillAt = -1; }
  }
  function hitSeen() { if (t - lastHit > 6) { lost++; hitBefore = lastHit; lastHit = t; if (arrive < t) arrive = t; } }
  function nextShell() { // where are they heading?
    const sp = Math.hypot(T.vx, T.vy); let best = null, bs = 1e9, left = 0;
    for (let i = 0; i < SHELLS.length; i++) {
      if (taken >> i & 1) continue; left++; const dx = SHELLS[i].x - T.x, dy = SHELLS[i].y - T.y, d = Math.hypot(dx, dy);
      const c = d - (sp > .05 ? (dx * T.vx + dy * T.vy) / (d * sp + .01) * 5 : 0); if (c < bs) { bs = c; best = SHELLS[i]; }
    }
    aimShell = left ? best : M.boat;
  }
  // The way they would walk to that shell. Good for guessing round corners, and for getting to a door before them.
  let route = null, routeAt = -999, ri = 0;
  function study() { if (aimShell && mine() && pathAt !== t && t - routeAt > 9) { route = api.path(T, aimShell, { avoid: shutNow() }); routeAt = t; ri = 0; } }
  function onRoute() { // still on it, and still heading along it?
    if (!route || t - routeAt > 40 || route.length < 2) return false;
    let d = Math.hypot(route[ri].x - T.x, route[ri].y - T.y);
    while (ri < route.length - 2) { const e = Math.hypot(route[ri + 1].x - T.x, route[ri + 1].y - T.y); if (e > d) break; d = e; ri++; }
    if (d > 1.5) return false; const n = route[Math.min(route.length - 1, ri + 2)], dx = n.x - T.x, dy = n.y - T.y; return dx * T.vx + dy * T.vy > .3 * Math.hypot(dx, dy) * Math.hypot(T.vx, T.vy);
  }
  // Where the player will probably be in k ticks.
  function ahead(k) {
    if (T.act === 'dodge') k = Math.min(k, Math.max(0, dodgeFrom + 5 - t)); else if (T.act === 'reel') k = Math.min(k, 3);
    const sp = Math.hypot(T.vx, T.vy); if (sp < .06 || (p && p.act === 'still')) return { x: T.x, y: T.y };
    if (k > 3 && onRoute()) {
      let left = k * sp, x = T.x, y = T.y;
      for (let i = ri + 1; i < route.length; i++) { const dx = route[i].x - x, dy = route[i].y - y, d = Math.hypot(dx, dy); if (d >= left) return { x: x + dx / d * left, y: y + dy / d * left }; left -= d; x = route[i].x; y = route[i].y; }
      return { x: aimShell.x, y: aimShell.y };
    }
    if (aimShell) { const dx = aimShell.x - T.x, dy = aimShell.y - T.y, d = Math.hypot(dx, dy); if (d < 7 && k * sp >= d && (dx * T.vx + dy * T.vy) > .75 * d * sp) return { x: aimShell.x, y: aimShell.y }; }
    let x = T.x + T.vx * k, y = T.y + T.vy * k; if (solid[tile(x, y)] !== 0) { x = T.x + T.vx * k * .5; y = T.y + T.vy * k * .5; if (solid[tile(x, y)] !== 0) return { x: T.x, y: T.y }; }
    return { x, y };
  }
  // Behind pace: fewer hearts lost than the time gone, or the shells gone, would lead you to expect.
  let slack = false;
  function judge() { const k = skill(), to = k > 2.5 ? 1 : k > .8 ? .5 : 0; level += Math.max(-.12, Math.min(TUNE.up, to - level)) * N / 10; let n = 0; for (let k = taken; k; k &= k - 1) n++; slack = lost < 3 && t < TUNE.late && (lost < t / TUNE.pace || lost < (n + .5) / SHELLS.length * 3.5); }
  const behind = () => slack;
  // May a blow land at tick a, if it can be called off until tick `sure`? Never on a limping player.
  // How well do they dodge? Up for each blow they slip, down rather more for each they never answered, so a first-timer who
  // dodges half of them sinks below zero and an expert is known after three or four.
  let level = 0; // 0 = treat as a newcomer, 1 = as an expert; moves slowly, so each warden keeps a rhythm
  function windFor() { const slow = HOT ? 13 : FOX ? 15.5 : 18.5, fast = HOT ? 8 : FOX ? 10.5 : 13; return Math.round(slow + (fast - slow) * level); }
  function skill() { let n = 2 * slipped - 1.3 * met; for (const q of tally) if (q) n += 2 * q[1] - 1.3 * q[0]; return n; }
  // One-two: against somebody who dodges well (or when behind pace) a second blow may follow close on the first, but only
  // if its owner will see how the first one ended before committing. If the first one hits, the second is called off.
  const combo = () => slack || skill() > 0;
  let shaveAt = -999, hitBefore = -999;
  function mayLand(a, sure) {
    if (a < hitBefore + 152) return false; // never three hits in one breath
    if (lost >= 4) return (lost < 5 || (!REEVE && finale())) && a >= Math.max(lastHit + 50, shaveAt + (finale() ? 70 : TUNE.shave)) && a >= arrive + 30;
    const wait = HOT ? 0 : hotNear() ? 26 : 8; if (a < arrive + TUNE.arriveGap + wait && !(combo() && a >= arrive + TUNE.oneTwo && sure > arrive + 1)) return false;
    return (a >= arrive + TUNE.arriveGap || (combo() && a >= arrive + TUNE.oneTwo && sure > arrive + 1)) && a >= lastHit + (finale() && taken === (1 << SHELLS.length) - 1 ? 16 : lost === 3 && !finale() ? TUNE.lastHeartWait : behind() ? TUNE.hitGapBehind : TUNE.hitGap); }

  // ---- states -----------------------------------------------------------------------------------------------------------------
  function enter(m) { mode = m; since = t; goal = null; drop(); engaged = t; }
  function face(m, now) {
    if (m === mood) return; if (!now && t - moodAt < 25) return;
    mood = m; moodAt = t; if (m !== 'hunting') faced = Math.min(faced, 5);
  }
  function hotNear() { for (let i = 0; i < N; i++) if (i !== ID && temperOf[i] === 'hothead' && t - huntAt[i] < 10) return true; return false; }
  function pack() { let n = 0; for (let i = 0; i < N; i++) if (i !== ID && t - huntAt[i] < 45) n++; return n; }
  const finale = () => { let n = 0; for (let k = taken; k; k &= k - 1) n++; return n >= SHELLS.length - (N < 3 || !SENTRY && ID % 2 ? 1 : TUNE.early); };
  const waveLen = () => t > TUNE.last ? 90 : lost >= 4 || t > TUNE.late ? TUNE.waveEasy : behind() ? TUNE.waveBehind : TUNE.wave;
  const restLen = () => t > TUNE.last ? 280 : lost >= 4 || t > TUNE.late ? TUNE.restEasy : behind() ? (N < 4 ? 20 : TUNE.restBehind) : TUNE.rest;
  const cap0 = () => lost >= 4 || t > TUNE.last ? 2 : lost >= 3 ? 2 : 3;

  const cap = () => finale() ? 3 : cap0();
  const ground = q => { let d = 99; for (const b of info.beat) d = Math.min(d, Math.hypot(b.x - q.x, b.y - q.y)); return d; };
  function decide() {
    if (restTill > t + 25 && finale() && lost < 5) restTill = t + 25;
    if (SENTRY && (mode === 'hunt' || mode === 'search') && t - since > 20 && ground(T) > 13) { enter('beat'); return; }
    if (mode === 'hunt') {
      waveLive = t;
      if (t < restTill) return rest();
      if (t - waveAt > waveLen()) { restTill = t + restLen(); if (t - lastHeard > 5) shout('rest'); waveAt = 0; return rest(); }
      if (!p && t - T.t > TUNE.lose) enter('search');
      return;
    }
    if (t >= restTill && t - T.t < 20) {
      const seen = !!p; if (!seen && !mine()) return;
      const far = Math.hypot(T.x - me.x, T.y - me.y);
      if (far < (seen ? 11 : 15) && !(SENTRY && ground(T) > 11) && (t - engaged > 25 || mode !== 'fall') && pack() < cap()) {
        if (!waveAt || t - waveLive > 50) waveAt = t; waveLive = t; const news = seen && (t - lastHeard > 25 || pack() === 0); enter('hunt'); if (!FOX) face('hunting', true); if (news) shout('see'); return;
      }
    }
    if (!SENTRY && (mode === 'beat' || (mode === 'search' && t - since > 50) || (mode === 'fall' && t - since > 20)) && finale()) { enter('guard'); return; }
    if (mode === 'guard') return;
    if (mode === 'fall' && t >= restTill + 60 && !(behind() && t - T.t < 250)) return enter('beat');
    if (mode === 'search' && t - since > TUNE.search) { enter('beat'); return; }
    if (mode === 'look' && (t - since > 160 || (goal && goal.done && t - goal.done > 18))) { lookCool = t + 100; enter('beat'); return; }
    if ((mode === 'beat' || mode === 'search') && t >= restTill && t >= lookCool && sense.noises.length && mine()) {
      const q = sense.noises[0]; if (q.kind === 'gate' && t - T.t > 400) { /* still worth a look */ }
      if (t - claim.t > 50 || Math.hypot(claim.x - q.x, claim.y - q.y) > 6) { enter('look'); goal = { x: q.x, y: q.y, done: 0 }; shout('look', [r1(q.x), r1(q.y)]); }
    }
  }
  function rest() { lastRest = t; enter('fall'); }

  // --- hunting ---
  function strike() {
    if (!p || faced < 8 || t - lastSay < 5) return false;
    const adx = Math.abs(p.x - me.x), ady = Math.abs(p.y - me.y), d = Math.hypot(adx, ady); if (adx > 9 || ady > 6.3) return false;
    const w = windFor();
    if (REEVE) {
      if (d > 4.6) return false; const q = ahead(w), r = Math.hypot(q.x - me.x, q.y - me.y); if (lost >= 4 ? r < 2.6 || r > 3.4 : r > (level > .4 || slack ? 2.4 : 2.15) && !(d < 2 && t - engaged > 35)) return false;
      if (!mayLand(t + w, t + w - 4) || barred(q)) return false;
      const solo = arrive < t; mineLands = arrive = t + w; wind = { solo, at: t, end: t + w, lands: arrive }; out.face = q;
    } else {
      if (d > 8 || d < 1.2) return false; const q = ahead(w + d / .8), r = Math.hypot(q.x - me.x, q.y - me.y); if (r > TUNE.range || !mayLand(Math.floor(t + w + r / .8), t + w - 1) || barred(q)) return false;
      if (!api.sight(me, q)) return false;
      const solo = arrive < t; mineLands = arrive = Math.ceil(t + w + r / .8); wind = { solo, at: t, end: t + w, lands: arrive }; out.face = q;
    }
    if (lost >= 4) shaveAt = t;
    out.strike = { windup: w }; lastWind = w; engaged = t; shout('wind', w); return true;
  }
  function barred(q) { // a shut gate, or (for a stone) a mate, between me and there
    const dx = q.x - me.x, dy = q.y - me.y, L = dx * dx + dy * dy + .01;
    for (const g of sense.gates) if (!g.open) { const G = GATES[g.id], k = Math.max(0, Math.min(1, ((G.x - me.x) * dx + (G.y - me.y) * dy) / L)); if (Math.hypot(me.x + dx * k - G.x, me.y + dy * k - G.y) < .75) return true; }
    if (!REEVE) for (const m of sense.mates) { const k = Math.max(0, Math.min(1.1, ((m.x - me.x) * dx + (m.y - me.y) * dy) / L)); if (k > 0 && Math.hypot(me.x + dx * k - m.x, me.y + dy * k - m.y) < .8) return true; }
    return false;
  }
  function winding() {
    if (p && !wind.told && wind.solo && arrive === mineLands) { // only when mine is the one blow they have to answer
      const f = .82; if (p.act === 'dodge') { wind.told = 1; slipped = slipped * f + 1; met = met * f + 1; } else if (t - wind.at > 12) { wind.told = 1; slipped *= f; met = met * f + 1; }
    }
    const left = wind.end - t; if (yieldBlow && left > 3) { out.cancel = true; yieldBlow = false; return; } yieldBlow = false;
    if (left > (REEVE ? 3 : 0) && lastHit > wind.at && wind.lands < lastHit + TUNE.arriveGap) { out.cancel = true; return; }
    if (REEVE) {
      const q = ahead(Math.max(0, left)); out.face = q;
      if (left > 3 && ((!p && t - T.t > 12) || lost >= (REEVE ? 5 : 6) || (left < 5 && Math.hypot(q.x - me.x, q.y - me.y) > 5))) { out.cancel = true; if (arrive === mineLands) arrive = t - 8; }
    } else {
      let f = Math.hypot(T.x - me.x, T.y - me.y) / .8, q = ahead(Math.max(0, left) + f); f = Math.hypot(q.x - me.x, q.y - me.y) / .8; q = ahead(Math.max(0, left) + f);
      if (lost >= 4) { const l = Math.hypot(q.x - me.x, q.y - me.y) + .01, k = ID % 2 ? .85 : -.85; q = { x: q.x - (q.y - me.y) / l * k, y: q.y + (q.x - me.x) / l * k }; } // a close shave
      out.face = q; out.aim = q; if (left > 0 && ((!p && t - T.t > 12) || lost >= (REEVE ? 5 : 6) || (left === 1 && barred(q)))) { out.cancel = true; if (arrive === mineLands) arrive = t - 8; }
    }
  }
  function inFront(k) { // k tiles further along their way
    if (onRoute()) { let left = k, x = T.x, y = T.y; for (let i = ri + 1; i < route.length; i++) { const d = Math.hypot(route[i].x - x, route[i].y - y); if (d >= left) return { x: route[i].x, y: route[i].y }; left -= d; x = route[i].x; y = route[i].y; } return { x, y }; }
    const sp = Math.hypot(T.vx, T.vy); if (sp > .06) for (const f of [k, k * .6]) { const x = T.x + T.vx / sp * f, y = T.y + T.vy / sp * f; if (solid[tile(x, y)] === 0) return { x, y }; }
    return aimShell || T;
  }
  let shown = -99;
  // A side of my own: push round the player away from the other hunters, and aim where they will be.
  function flank(r) {
    const q0 = Math.hypot(T.x - me.x, T.y - me.y), f = Math.min(36, q0 * 3.5), sp = Math.hypot(T.vx, T.vy); let c = { x: T.x + T.vx * f, y: T.y + T.vy * f }; if (solid[tile(c.x, c.y)] !== 0) c = inFront(sp * f);
    if (q0 > r + 2.5) return c;
    let a = Math.atan2(me.y - T.y, me.x - T.x), push = 0;
    for (const m of sense.mates) { if (m.mood !== 'hunting' && m.kind !== 'fox') continue; if (Math.hypot(m.x - T.x, m.y - T.y) > 9) continue; const b = a - Math.atan2(m.y - T.y, m.x - T.x), k = Math.atan2(Math.sin(b), Math.cos(b)), g = Math.max(0, 1.9 - Math.abs(k)); push += (Math.abs(k) < .02 ? (ID > m.id ? 1 : -1) : k > 0 ? 1 : -1) * g; }
    a += Math.max(-1.2, Math.min(1.2, push)); const q = ahead(6);
    for (const o of [0, .5, -.5, 1, -1]) { const x = q.x + Math.cos(a + o) * r, y = q.y + Math.sin(a + o) * r; if (solid[tile(x, y)] === 0) return { x, y }; } return T;
  }
  function hunt() {
    if (FOX) { const sp = Math.hypot(T.vx, T.vy), f = sp < .06 || ((me.x - T.x) * T.vx + (me.y - T.y) * T.vy) > .3 * sp * Math.hypot(me.x - T.x, me.y - T.y); if (f) shown = t; if (mood !== 'hunting') face(f && p && Math.hypot(me.x - T.x, me.y - T.y) < 7.5 ? 'hunting' : 'searching'); else if (t - shown > 12) face('searching'); }
    else face('hunting', true);
    if (mood === 'hunting' && strike()) return;
    const d = Math.hypot(T.x - me.x, T.y - me.y);
    if (p && t - lastSay > 60 && t - lastHeard > 40 && mine()) shout('near');
    let rank = 0; for (let i = 0; i < ID; i++) if (t - huntAt[i] < 45 && kindOf[i] === info.kind) rank++;
    const gentle = lost >= 4;
    if (!p) { const q = t - T.t > 14 && aimShell && rank % 2 === 0 ? aimShell : ahead(Math.min(14, t - T.t + 4)); if (go(q.x, q.y, true, 1.5)) out.face = { x: T.x + T.vx * 40, y: T.y + T.vy * 40 }; return; }
    let near = null, nd = 9; for (const m of sense.mates) if (m.mood === 'hunting') { const q = Math.hypot(m.x - T.x, m.y - T.y); if (q < nd) { nd = q; near = m; } }
    if (FOX) { // never follow: get ahead, turn round, and give ground so as to stay ahead
      const sp = Math.hypot(T.vx, T.vy), front = sp > .06 && ((me.x - T.x) * T.vx + (me.y - T.y) * T.vy) > .35 * sp * d; const q = inFront(front ? (REEVE ? 2.6 : 5) : 8 + d * .4);
      if (!front || Math.hypot(q.x - me.x, q.y - me.y) > .8) go(q.x, q.y, true, 1.8); if (d < 7) out.face = T; return;
    }
    if (REEVE) {
      const ring = gentle && mayLand(t + 14, t) ? 2.9 : gentle || (lost === 3 && t < lastHit + TUNE.lastHeartWait - 25) ? 3.1 : mayLand(t + 14, t + 10) ? 1.3 : 2;
      if (d < 3.4) { // close work: hold a side of my own
        let a = Math.atan2(me.y - T.y, me.x - T.x); if (near) { const b = Math.atan2(near.y - T.y, near.x - T.x); let c = Math.atan2(Math.sin(a - b), Math.cos(a - b)); if (Math.abs(c) < 1.9) a += c >= 0 ? .5 : -.5; }
        const q = ahead(3), x = q.x + Math.cos(a) * ring, y = q.y + Math.sin(a) * ring; out.face = q;
        if (Math.hypot(x - me.x, y - me.y) > .25 && !solid[tile(x, y)]) straight(x, y, true); else if (d > ring + .5) go(T.x, T.y, true, 1); return;
      }
      if (rank === 0 && !FOX) { const q = ahead(Math.min(10, d / RUN * .5)); go(q.x, q.y, true, 1.2); return; }
      { const q = flank(3); if (d < 9) out.face = T; if (Math.hypot(q.x - me.x, q.y - me.y) > .5) go(q.x, q.y, true, 1.8); return; }
      // the others get in front
      if (onRoute()) {
        const sp = Math.max(.25, Math.hypot(T.vx, T.vy)); let far = 0, c = null;
        for (let i = ri + 1; i < route.length; i++) { far++; if (far >= 2 + rank && (Math.hypot(route[i].x - me.x, route[i].y - me.y) * 1.15 + .5) / RUN < far / sp) { c = route[i]; break; } }
        if (c && c !== route[route.length - 1]) { if (Math.hypot(c.x - me.x, c.y - me.y) < .8) out.face = T; else go(c.x, c.y, true, 2.5); return; }
      }
      const g = aimShell || T, gd = Math.hypot(g.x - T.x, g.y - T.y), f = Math.min(1, (3 + rank * 2) / (gd + .1)); let x = T.x + (g.x - T.x) * f, y = T.y + (g.y - T.y) * f;
      if (f === 1 || solid[tile(x, y)]) { const gm = Math.hypot(me.x - g.x, me.y - g.y); if (gm < 5) { const k = 1.6 / Math.max(.4, gm); x = g.x + (me.x - g.x) * k; y = g.y + (me.y - g.y) * k; if (solid[tile(x, y)]) { x = g.x; y = g.y; } } else { x = g.x; y = g.y; } }
      if (Math.hypot(x - me.x, y - me.y) < 1) { out.face = T; } else go(x, y, true, 2); return;
    }
    // slinger: four to six tiles off, with a clear line, away from the others
    out.face = T;
    if (d >= 3 && d < 12 && !gentle) { const q = flank(4.8); if (Math.hypot(q.x - me.x, q.y - me.y) > .6) go(q.x, q.y, true, 1.8); return; }
    if (d < 3) { const a = Math.atan2(me.y - T.y, me.x - T.x), x = me.x + Math.cos(a), y = me.y + Math.sin(a); if (!solid[tile(x, y)]) straight(x, y, true); }
    else if (d > (gentle ? 7 : TUNE.stand)) go(T.x, T.y, true, 2);
    else if (near && Math.hypot(near.x - me.x, near.y - me.y) < 2.2) { const a = Math.atan2(me.y - near.y, me.x - near.x), x = me.x + Math.cos(a), y = me.y + Math.sin(a); if (!solid[tile(x, y)]) straight(x, y, false); }
  }

  // --- the rest ---
  function guard() { // nearly done: they must come to the boat
    face('searching'); const B = M.boat, a = ID * 2.4, x = B.x + Math.cos(a) * 2.5, y = B.y + Math.sin(a) * 2.5, q = tile(x, y) >= 0 && solid[tile(x, y)] === 0 ? { x, y } : B;
    if (Math.hypot(q.x - me.x, q.y - me.y) < 1.3) { const k = t * .06 + ID * 2; out.face = { x: me.x + Math.cos(k), y: me.y + Math.sin(k) }; } else go(q.x, q.y, true, .5);
  }
  function fall() { // the wave is over: back off, and be somewhere useful for the next
    face('searching');
    if (!goal) {
      let b = 0, bs = -1e9; const far = Math.hypot(T.x - me.x, T.y - me.y);
      if (behind()) { for (let i = 0; i < SHELLS.length; i++) { if (taken >> i & 1) continue; const s = SHELLS[i], d = Math.hypot(s.x - T.x, s.y - T.y), v = -Math.abs(d - 8 - ID % 3 * 3) - Math.hypot(s.x - me.x, s.y - me.y) * .4; if (d > 4 && v > bs) { bs = v; goal = { x: s.x, y: s.y }; } } if (!goal && far > 5) goal = { ...M.boat }; }
      if (!goal) { for (let i = 0; i < info.beat.length; i++) { const q = info.beat[i], v = Math.min(9, Math.hypot(q.x - T.x, q.y - T.y)) * 2 - Math.hypot(q.x - me.x, q.y - me.y) * .5; if (v > bs) { bs = v; b = i; } } next = b; goal = info.beat[b]; }
    }
    const near = p && Math.hypot(p.x - me.x, p.y - me.y) < 5;
    if (Math.hypot(goal.x - me.x, goal.y - me.y) < 2.6) out.face = p || T; else go(goal.x, goal.y, near || behind(), .5);
  }
  function search() {
    face('searching');
    if (!goal) {
      if (!mine()) return; const age = t - T.t; let b = null, bs = -1e9; const others = []; for (let i = 0; i < N; i++) if (i !== ID && seekAt[i] && t - seekAt[i].t < 120 && others.length < 2) others.push(seekAt[i]);
      for (const q of posts) {
        const dx = q.x - T.x, dy = q.y - T.y, d = Math.hypot(dx, dy), c = Math.hypot(q.x - me.x, q.y - me.y); if (d > 6 + age * .09 || c < 2 || t - q.at < 250) continue;
        let v = -c * .5 - Math.abs(d - 3 - age * .05) * .6 + (dx * T.vx + dy * T.vy) * 3 / (d + 1); for (const o of others) { const e = Math.hypot(o.x - q.x, o.y - q.y); if (e < 8) v -= (8 - e) * 1.5; }
        if (v > bs) { bs = v; b = q; }
      }
      if (!b) b = posts[(Math.random() * posts.length) | 0]; b.at = t; goal = { x: b.x, y: b.y, done: 0 }; if (t - since < 10) shout('lost', [r1(b.x), r1(b.y)]); return;
    }
    if (goal.done) { out.face = { x: me.x + Math.cos(goal.a + (t - goal.done) * .12), y: me.y + Math.sin(goal.a + (t - goal.done) * .12) }; if (t - goal.done > 12) goal = null; return; }
    if (go(goal.x, goal.y, t - since < 120, .1) || (noWay && t - pathAt < 3) || waitGate >= 0) { goal.done = t; goal.a = me.facing; }
  }
  function goLook() {
    face('curious');
    for (const q of sense.noises) if (Math.hypot(q.x - goal.x, q.y - goal.y) > 2 && !goal.done) { goal.x = q.x; goal.y = q.y; }
    if (goal.done) { out.face = { x: me.x + Math.cos(goal.a + (t - goal.done) * .12), y: me.y + Math.sin(goal.a + (t - goal.done) * .12) }; return; }
    if (Math.hypot(goal.x - me.x, goal.y - me.y) < 1.2 || go(goal.x, goal.y, true, 1.5) || (noWay && t - pathAt < 3)) { goal.done = t; goal.a = me.facing; }
  }
  let visit = null; const checked = SHELLS.map(() => -999);
  function beat() {
    face(t - T.t < 330 && T.t > 0 ? 'searching' : 'calm'); // still uneasy for a while
    if (!SENTRY && t > 900 && (taken || lost)) { // the player is about: look in on shells between the points of the beat
      if (!visit && next % 2 === 1) { let bs = 1e9; for (let i = 0; i < SHELLS.length; i++) { if (taken >> i & 1 || t - checked[i] < 250) continue; const v = Math.hypot(SHELLS[i].x - me.x, SHELLS[i].y - me.y) + ((i + ID) % 3) * 4; if (v < bs) { bs = v; visit = { i, till: t + 200 }; } } }
      if (visit) { const S = SHELLS[visit.i]; if (taken >> visit.i & 1 || t > visit.till || Math.hypot(S.x - me.x, S.y - me.y) < 3) { checked[visit.i] = t; visit = null; next = (next + 1) % info.beat.length; drop(); } else { go(S.x, S.y, false, .1); return; } }
    }
    const q = info.beat[next]; if (Math.hypot(q.x - me.x, q.y - me.y) < .6 || (noWay && t - pathAt < 2)) { next = (next + 1) % info.beat.length; noWay = false; drop(); return; }
    go(q.x, q.y, false, .1);
  }

  // Not hunting, or hunting a limping player: do not be the wall they cannot get past.
  let dodgeTo = null;
  function clearPath() {
    if (dodgeTo) { if (t - dodgeTo.t > 25 || Math.hypot(dodgeTo.x - me.x, dodgeTo.y - me.y) < .3) dodgeTo = null; else { go(dodgeTo.x, dodgeTo.y, true, .1); if (path) out.face = undefined; return true; } }
    if (!p || Math.hypot(p.x - me.x, p.y - me.y) > 2.2 || t % 4 !== ID % 4) return false;
    if (roomy[tile(me.x, me.y)]) { const a = Math.atan2(me.y - p.y, me.x - p.x), c = Math.cos(a) * p.vy - Math.sin(a) * p.vx > 0 ? -1 : 1, x = me.x + Math.cos(a + c) * 1.2, y = me.y + Math.sin(a + c) * 1.2; if (!solid[tile(x, y)]) { straight(x, y, true); return true; } }
    const a = aside(me, p, 1.6); if (a) { dodgeTo = { x: a.x, y: a.y, t }; go(a.x, a.y, true, .1); return true; }
    return false;
  }
  let back = null; // wedged with somebody in a doorway: take a step or two back, for a time that differs from theirs
  function unwedge() {
    let m = null, d = 1.3; for (const q of sense.mates) { const e = Math.hypot(q.x - me.x, q.y - me.y); if (e < d) { d = e; m = q; } } if (!m) return;
    const a = Math.atan2(me.y - m.y, me.x - m.x);
    for (const k of [0, .8, -.8, 1.5, -1.5]) { const x = me.x + Math.cos(a + k) * 1.4, y = me.y + Math.sin(a + k) * 1.4; if (!solid[tile(x, y)]) { back = { x, y, till: t + 6 + ((Math.random() * 14) | 0) }; return; } }
  }
  function spread() { // do not walk up a mate's back
    if (SENTRY && out.move) { const g = ground(me); if (g > 9 && mode !== 'beat' && ground({ x: me.x + (out.move.x - me.x) * .3, y: me.y + (out.move.y - me.y) * .3 }) >= g) { out.move = undefined; out.face = T; return; } }
    if (!out.move) { if (mode !== 'hunt') stuck = 0; return; }
    if (back) { if (t < back.till) { out.move = { x: back.x, y: back.y }; return; } back = null; }
    if (t < sideTill) { const a = Math.atan2(out.move.y - me.y, out.move.x - me.x) + 1.3 * side, x = me.x + Math.cos(a), y = me.y + Math.sin(a); if (!solid[tile(x, y)]) out.move = { x, y }; return; }
    if (mode === 'hunt') for (const m of sense.mates) {
      const dx = m.x - me.x, dy = m.y - me.y, d = Math.hypot(dx, dy); if (d > 1.8 || m.mood !== 'hunting') continue;
      if (Math.hypot(m.x - T.x, m.y - T.y) > Math.hypot(me.x - T.x, me.y - T.y) || ++stuck > 25) continue; // the nearer one goes on
      const x = me.x - dx / d, y = me.y - dy / d; out.face = T; if (d < 1.55 && !solid[tile(x, y)]) straight(x, y, false); else if (dx * (out.move.x - me.x) + dy * (out.move.y - me.y) > 0) out.move = undefined; return;
    }
    if (Math.abs(me.x - ox) + Math.abs(me.y - oy) < .03) { if (++stuck > 12) { stuck = 0; drop(); unwedge(); } } else stuck = 0;
  }

  return {
    tick(s) {
      t = s.t; me = s.me; p = s.player; sense = s; out = {};
      if (s.heard.length) listen(s.heard);
      observe();
      if (me.state === 'windup' && wind) { winding(); out.mood = mood; if (want) shout(want[0], want[1]); return out; }
      wind = null;
      if (me.state !== 'ready') { if (me.state === 'stagger') yielding = null; engaged = t; if (want) shout(want[0], want[1]); if (p) out.face = p; return out; }
      if (want) shout(want[0], want[1]);
      jam(); if (mine()) judge(); decide();
      if (yielding) giveWay();
      else if ((mode !== 'hunt' || lost >= 4) && clearPath()) { if (mode === 'hunt') face('hunting', true); }
      else if (mode === 'hunt') { hunt(); if (p) study(); } else if (mode === 'guard') guard(); else if (mode === 'fall') fall(); else if (mode === 'search') search(); else if (mode === 'look') goLook(); else beat();
      spread(); ox = me.x; oy = me.y; out.mood = mood; return out;
    },
  };
};
