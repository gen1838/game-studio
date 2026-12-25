// Throwaway duel simulation for Kitewake's first rival. Reads the designer's numbers.json.
// Differs from the designer's check: late reactions, bank lag, wandering aim, bolts leave along the nose,
// real stalls, a rival who must obey the same air, and whole fights instead of one prepared attack.
import fs from 'node:fs';
const root = '/home/user/game-studio/project/';
const J = JSON.parse(fs.readFileSync(root + 'kitewake/design/numbers.json', 'utf8'));
const F = J.flight, A = J.player_arms, D = J.dodge, R = J.first_rival, val = o => o.value;
export const BASE = {
  dt: 1 / 60, g: val(F.gravity_along_path), level: val(F.level_speed), k: val(F.drag), pull: val(F.steady_pull),
  stall: val(F.stall_speed), recover: val(F.stall_recovery_speed), peak: val(F.best_turn_rate), peakV: val(F.best_turn_speed),
  slowTurn: val(F.turn_rate_at_stall), turnCost: val(F.full_turn_cost), brake: val(F.spread_brake),
  spring: val(A.spring_size), gap: val(A.shot_gap), bolt: val(A.bolt_speed), life: val(A.bolt_life), dmg: val(A.bolt_damage),
  openMul: val(A.open_multiplier), hitR: val(A.hit_radius_on_rival),
  slip: val(D.slip_distance), slipT: val(D.slip_time), slipCost: val(D.slip_cost), slipWait: val(D.slip_wait),
  cleanMax: val(D.clean_dodge_max_hits), refill: val(D.clean_dodge_refill), open: val(D.open_time_after_pass),
  warn: val(R.warning_time), dMin: val(R.attack_distance_min), dMax: val(R.attack_distance_max), side: val(R.attack_side),
  diveV: val(R.dive_speed), n: val(R.volley_size), rGap: val(R.volley_gap), rDmg: val(R.bolt_damage), follow: val(R.aim_follow),
  hitP: val(R.hit_radius_on_you), climb: val(R.climb_out_angle), cycle: val(R.time_between_attacks), rHull: val(R.hull), hull: val(J.player_kite.hull),
  bank: 0.2,        // s for a kite to start turning. Not in numbers.json: my assumption
  assist: 0,        // degrees: a shot fired within this angle of the right aim goes to the right aim. Not in numbers.json
  assistOpenOnly: 1,
  noStall: 0, brakeTo: 22,
  help: 0,          // extra pull for the rival while he climbs and gets behind, m/s2
  freeze: 0,        // 1: a slip after the pennant fixes his aim where it was
  passLevel: 0,     // s he flies level after passing before he climbs
  wind0: 20, windPer: 14, fast: 0, faceTime: 3, openBrake: 1, openTo: 26, jAbove: 15, flatTurn: 1, jink: 0, joust: 0, jMin: 180, jMax: 220, jNose: 40, jFar: 280, tailWait: 8, viewClock: 0, openMax: 9, wide: 0,
  above: 45, back: 200, room: 300,
};
// The proposed rival, read from the file that will be handed to the programmer.
const K = JSON.parse(fs.readFileSync(root + 'npc/kitewake-first-rival.json', 'utf8')), C = K.changes_asked, W = K.new, FA = W.front_attack;
export const NEW = { side: C.attack_side.to, climb: C.climb_out_angle.to, freeze: 1, fast: 1, help: W.extra_pull.value, bank: W.bank_time.value, viewClock: 1, openMax: W.opening_max.value,
  back: W.behind_point.back, above: W.behind_point.above - 40, joust: 1, jMin: FA.distance_min, jMax: FA.distance_max, jFar: FA.draw_off_to, jNose: FA.nose_angle_max, jAbove: FA.above,
  faceTime: W.chased_for.value, tailWait: W.tail_wait.value, jink: W.jink.angle };
export const PEOPLE = {
  clumsy: { react: 1.1, spread: .3, miss: .3, lag: .4, gain: 2, wander: 6, lead: .3, cone: 9, nose: 16, spend: 16, cruise: 22, view: 55 },
  // react: mean and spread of the time to answer the pennant; miss: chance of not noticing; lag: delay in tracking; wander: aim error, degrees
  beginner: { react: .8, spread: .25, miss: .15, lag: .3, gain: 2.5, wander: 4, lead: .5, cone: 7, nose: 16, spend: 16, cruise: 24, view: 55 },
  expert: { react: .5, spread: .12, miss: .02, lag: .17, gain: 5, wander: 1.2, lead: .9, cone: 3, nose: 20, spend: 15.2, cruise: 31, view: 55 },
};
const RAD = Math.PI / 180;
const add = (a, b, s = 1) => [a[0] + b[0] * s, a[1] + b[1] * s, a[2] + b[2] * s], sub = (a, b) => add(a, b, -1);
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2], len = a => Math.sqrt(dot(a, a)), mul = (a, s) => [a[0] * s, a[1] * s, a[2] * s];
const norm = a => { const l = len(a) || 1; return [a[0] / l, a[1] / l, a[2] / l]; };
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const ang = (a, b) => Math.acos(Math.max(-1, Math.min(1, dot(a, b)))) / RAD;
const flat = d => norm([d[0], 0, d[2]]);
const pitch = (d, deg) => { const f = flat(d); return norm([f[0], Math.tan(deg * RAD), f[2]]); };
function rot(d, w, dt) { const a = len(w) * dt; if (a < 1e-7) return d; const u = norm(w), c = Math.cos(a * RAD), s = Math.sin(a * RAD); return norm(add(add(mul(d, c), cross(u, d), s), u, dot(u, d) * (1 - c))); }
export function rng(seed) { let s = (seed * 2654435761) >>> 0 || 1; return () => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s / 4294967296; }; }
const gauss = r => (r() + r() + r() + r() + r() + r() - 3) / Math.SQRT1_2;
const rate = (N, v) => v < N.peakV ? N.slowTurn + (N.peak - N.slowTurn) * Math.max(0, v - N.stall) / (N.peakV - N.stall) : N.peak * N.peakV / v;

const kite = (p, d, v) => ({ p, d: norm(d), v, w: [0, 0, 0], stalled: false, stalls: 0 });
function step(N, k, want, gain, o = {}) {
  const dt = N.dt, max = rate(N, k.v);
  if (N.noStall) k.v = Math.max(14, k.v); else if (!k.stalled && k.v < N.stall) { k.stalled = true; k.stalls++; }
  if (k.stalled) { want = [k.d[0] * .1, -1, k.d[2] * .1]; gain = 10; if (k.v >= N.recover) k.stalled = false; }
  let err = ang(k.d, want), ax = cross(k.d, want); if (len(ax) < 1e-6) ax = [0, 1, 0];
  const go = Math.min(max, err * gain); const target = mul(norm(ax), err < .05 ? 0 : go);
  k.w = add(k.w, sub(target, k.w), Math.min(1, dt / N.bank));
  k.d = rot(k.d, k.w, dt);
  const use = Math.min(1, len(k.w) / max);
  k.v += (N.pull + (o.help || 0) - N.k * k.v * k.v - N.g * k.d[1] - N.turnCost * use * use - (o.brake ? N.brake : 0)) * dt;
  k.v = Math.max(8, k.v); k.p = add(k.p, k.d, k.v * dt);
}
const segHit = (b, prev, q, rad) => { const s = sub(b, prev), l = dot(s, s) || 1, t = Math.max(0, Math.min(1, dot(sub(q, prev), s) / l)); return len(sub(q, add(prev, s, t))) < rad; };

// policy.answer: none | turn | brake | slip | slipbrake ; policy.between: wait | hunt
// one: true = a single prepared attack from the designer's starting place
export function fight(over, person, policy, seed, one = false, limit = 180) {
  const N = { ...BASE, ...over }, H = { ...PEOPLE[person], ...(policy.person || {}) }, r = rng(seed), dt = N.dt;
  const P = kite([0, 150, 0], [0, 0, 1], N.level), a0 = (r() * 2 - 1) * N.side * RAD;
  let E;
  const S = { t: 0, state: 'gain', since: 0, attacks: 0, clean: 0, taken: 0, dealt: 0, shots: 0, hits: 0, starts: [], log: [], openShots: 0, stallsInOpen: 0, openTime: 0, onTarget: 0, stateTime: {}, taken1: [], dealt1: [], passAt: [], startV: [], tooLong: 0, height: [], openHits: 0, pStall: 0 };
  const lead = (from, k) => add(k.p, k.d, k.v * len(sub(k.p, from)) / N.bolt);
  if (one) { const back = Math.sqrt(112 * 112 - 45 * 45); E = kite([Math.sin(a0) * back, 195, -Math.cos(a0) * back], [0, 0, 1], N.diveV); E.d = norm(sub(lead(E.p, P), E.p)); }
  else E = kite([40, 230, 120], [0, 0, 1], N.level);
  let hullP = N.hull, hullE = N.rHull, spring = one ? 6 : N.spring, next = 0, bolts = [], slipAt = -99, slipDir = [0, 0, 0], open = false, cur = null, wander = [0, 0], wanderW = [0, 0], hist = [], seenLag = 0;
  let facing = 0, jinkNext = 0, jinkSide = 1, rested = 0, outbound = true, aim = [0, 0, 1], noticed = null, answered = false, seen = false, lastState = 'gain', chased = 0;
  const go = s => { S.state = s; S.since = S.t; };
  const startAttack = (front = false) => { S.fronts = (S.fronts || 0) + (front ? 1 : 0); aim = norm(sub(lead(E.p, P), E.p)); cur = { front, seenOpen: 0, t: S.t, fired: 0, hits: 0, dealt: 0, pass: null, lastD: 1e9, pd: hullP }; S.attacks++; S.starts.push(S.t); S.startV.push(E.v); S.height.push(E.p[1] - P.p[1]);
    seen = r() > H.miss; noticed = S.t + Math.max(.25, H.react + H.spread * gauss(r)); answered = false; go('warn'); };
  if (one) startAttack();
  const side = r() < .5 ? 1 : -1;
  while (S.t < limit && hullP > 0 && hullE > 0) {
    const el = S.t - S.since, toP = sub(P.p, E.p), dist = len(toP); S.stateTime[S.state] = (S.stateTime[S.state] || 0) + dt;
    // ---- rival
    let want = E.d, gain = 6, help = 0, rBrake = false;
    const tailAng = ang(mul(P.d, -1), norm(mul(toP, -1)));
    if (S.state === 'gain') { // climb away until rested
      help = N.help; want = pitch(E.d, E.v > 26 ? 20 : 3); if (E.p[1] - P.p[1] > N.above + 40 || el > 4) go('behind');
    } else if (S.state === 'behind') { // go to a place high behind the player's tail
      help = N.help; const gate = add(add(P.p, flat(P.d), -N.back), [0, N.above + 40, 0]), g = sub(gate, E.p);
      want = norm(g); const cap = E.v > 26 ? .35 : -.05; if (want[1] > cap) want = pitch(want, Math.asin(cap) / RAD);
      const ahead = add(P.p, P.d, P.v * 1.2);
      facing = tailAng > 90 ? facing + dt : Math.max(0, facing - dt); if (N.joust && S.t - rested > N.tailWait && facing > N.faceTime) facing = 0, go('turnin');
      else if (S.t - (S.starts.at(-1) ?? -99) > N.cycle - 5 && dist > N.dMax && tailAng < N.side && dist < 330) go('dive');
    } else if (S.state === 'dive') {
      help = N.help; want = norm(sub(add(lead(E.p, P), [0, 0, 0]), E.p));
      const okA = tailAng < N.side, nose = ang(E.d, want) < 12;
      if (dist < N.dMin || !okA && dist < 200) go('gain'), S.tooLong++;
      else if (dist <= N.dMax && nose && E.v > P.v + 8) startAttack();
      else if (el > 15) go('gain'), S.tooLong++;
    } else if (S.state === 'turnin') { // no tail to be had: come at him from in front
      help = N.help; const nose = ang(P.d, norm(mul(toP, -1)));
      if (el < dt * 1.5) outbound = true; if (outbound && dist > N.jFar) outbound = false;
      if (outbound) { const away = flat(sub(E.p, P.p)); const dy = P.p[1] + N.jAbove - E.p[1] - E.v * E.d[1] * 1.5; want = pitch(away, Math.max(-25, Math.min(20, dy * .4))); }
      else { want = norm(sub(dist > 230 ? P.p : lead(E.p, P), E.p));
        if (dist >= N.jMin && dist <= N.jMax && nose < N.jNose && ang(E.d, want) < 12) startAttack(true);
        else if (dist < N.jMin) { outbound = true; S.tooLong++; if (tailAng < 70) go('behind'), rested = S.t; } }
    } else if (S.state === 'warn' || S.state === 'volley') {
      const tt = S.t - cur.t; want = norm(sub(lead(E.p, P), E.p));
      if (tt >= N.warn) S.state = 'volley';
      if (cur.frozen) { /* aim stays where it was */ }
      else if (tt < N.warn) aim = want;
      else { const e = ang(aim, want); aim = e <= N.follow * dt ? want : rot(aim, mul(norm(cross(aim, want)), N.follow), dt); }
      if (tt >= N.warn) {
        if (cur.fired < N.n && tt >= N.warn + cur.fired * N.rGap) { bolts.push({ p: E.p, d: aim, own: 0, t: S.t, c: cur }); cur.fired++; }
        S.first ??= null; if (cur.fired >= N.n) { go('pass'); } }
    } else if (S.state === 'pass') {
      if (cur.front) want = pitch(E.d, 8); else want = norm(sub(add(add(P.p, P.d, P.v * .5), [0, 14, 0]), E.p));
      if (!open && !cur.judged && S.t > cur.t + N.warn + (N.n - 1) * N.rGap + (N.fast && cur.frozen ? .05 : .8)) { cur.judged = true; if (cur.hits <= N.cleanMax) { open = true; S.clean++; spring = Math.min(N.spring, spring + N.refill); } }
      const ahead = dot(sub(E.p, P.p), P.d);
      if ((cur.front ? ahead < 0 : ahead > 0 && cur.judged) || el > 7) { cur.pass = S.t; S.passAt.push(S.t - cur.t); go('leave'); }
    } else if (S.state === 'leave') {
      want = pitch(E.d, el < N.passLevel ? 0 : N.climb); if (E.v < 20) want = pitch(E.d, 0);
      if (!cur.judged && S.t > cur.t + N.warn + (N.n - 1) * N.rGap + (N.fast && cur.frozen ? .05 : .8)) { cur.judged = true; if (cur.hits <= N.cleanMax) { open = true; S.clean++; spring = Math.min(N.spring, spring + N.refill); } }
      if (!N.viewClock || ang(P.d, norm(sub(E.p, P.p))) < 50) cur.seenOpen += dt;
      if (cur.front && open && N.openBrake) { want = pitch(E.d, 0); rBrake = E.v > N.openTo; }
      if (cur.seenOpen > N.open || el > N.openMax) { open = false; rested = S.t; S.taken1.push(cur.hits * N.rDmg); S.dealt1.push(cur.dealt); if (one) break; go('gain'); }
    }
    if (over.trace && Math.round(S.t/dt)%60===0) console.log(S.t.toFixed(0),S.state,'dist',dist.toFixed(0),'tail',tailAng.toFixed(0),'v',E.v.toFixed(0),'above',(E.p[1]-P.p[1]).toFixed(0),'Pv',P.v.toFixed(0));
    if (N.jink && (S.state === 'gain' || S.state === 'behind' || S.state === 'turnin' && outbound) && dist < 230 && ang(P.d, norm(mul(toP, -1))) < 12) {
      if (S.t > jinkNext) { jinkSide = -jinkSide; jinkNext = S.t + .7 + .4 * r(); S.jinks = (S.jinks || 0) + 1; } want = rot(want, [0, jinkSide * N.jink, 0], 1); }
    if (!['warn','volley','pass'].includes(S.state) && E.v < 24 && want[1] > 0) want = pitch(want, 0);
    if (N.flatTurn && !['warn','volley','pass'].includes(S.state) && ang(E.d, want) > 80) { const f1 = flat(E.d), y = cross(f1, want)[1] >= 0 ? 1 : -1; want = pitch(rot(f1, [0, y * 80, 0], 1), 3); }
    if (E.v > N.diveV) help = 0;
    step(N, E, want, gain, { help, brake: rBrake });
    // ---- player: sees late, aims with a wandering hand
    hist.push([E.p, E.d, E.v]); const inView = ang(P.d, norm(sub(E.p, P.p))) < H.view; seenLag += ((inView ? H.lag : H.lag + .35) - seenLag) * dt / .2;
    const old = hist[Math.max(0, hist.length - 1 - Math.round(seenLag / dt))]; const guess = add(old[0], old[1], old[2] * seenLag * .7);
    for (const i of [0, 1]) wander[i] += -wander[i] * dt / .4 + H.wander * Math.sqrt(2 * dt / .4) * gauss(r);
    const danger = (S.state === 'warn' || S.state === 'volley') && seen && S.t >= noticed;
    const gd = len(sub(guess, P.p)), aimAt = norm(sub(add(guess, old[1], old[2] * gd / N.bolt * H.lead), P.p));
    const right = norm(cross([0, 1, 0], P.d)), up = cross(P.d, right);
    const shaky = norm(add(add(aimAt, right, wander[0] * RAD), up, wander[1] * RAD));
    let pw = pitch(P.d, 0), pg = 1.5, brake = false; const passed = dot(sub(E.p, P.p), P.d) > 0;
    const ans = policy.answer, chase = (S.state === 'leave' || S.state === 'pass' && (passed || cur.front)) || policy.between === 'hunt' && (!['warn', 'volley', 'pass'].includes(S.state) || cur && cur.front && S.state !== 'pass') || (ans === 'turn' && (danger || answered) && ['warn', 'volley', 'pass'].includes(S.state));
    if (danger && !answered) { answered = true; if (ans.startsWith('slip') && S.t > slipAt + N.slipWait) { slipAt = S.t; slipDir = mul(right, side * (S.attacks % 2 ? 1 : -1)); P.v -= N.slipCost; if (N.freeze) cur.frozen = true; } }
    if (chase) { pw = shaky; pg = H.gain; if (['gain', 'behind', 'dive', 'turnin'].includes(S.state) && gd > 150 && policy.between === 'hunt' && P.v < H.cruise && pw[1] > .03) pw = pitch(pw, 2); }
    else pw = norm(add(add(pw, right, wander[0] * RAD * .4), up, wander[1] * RAD * .4));
    if (pw[1] > 0 && P.v < (S.state === 'leave' ? H.spend : H.nose)) pw = pitch(pw, -12);
    if (P.p[1] < 40 && pw[1] < 0) pw = pitch(pw, 3);
    if (answered && ans.endsWith('brake') && ['warn', 'volley', 'pass'].includes(S.state) && !cur.front && !passed && P.v > N.brakeTo) brake = true;
    if (S.t < slipAt + N.slipT) P.p = add(P.p, slipDir, N.slip / N.slipT * dt);
    const was = P.stalls; step(N, P, pw, pg, { brake }); if (P.stalls > was) { S.pStall++; if (S.state === 'leave') S.stallsInOpen++; }
    spring = Math.min(N.spring, spring + Math.min(3, Math.max(0, (P.v - N.wind0) / N.windPer)) * dt);
    if (open) { S.openTime += dt; if (ang(P.d, norm(sub(lead(P.p, E), P.p))) < 2.6) S.onTarget += dt; }
    if (chase && !P.stalled && inView && S.t >= next && spring >= 1 && gd < 220 && ang(P.d, aimAt) < H.cone) {
      next = S.t + N.gap; spring--; S.shots++; let d = P.d; const best = norm(sub(add(E.p, E.d, E.v * len(sub(E.p, P.p)) / N.bolt), P.p));
      if (N.assist && (open || !N.assistOpenOnly) && ang(d, best) < N.assist) d = best;
      bolts.push({ p: P.p, d, own: 1, t: S.t, c: cur }); }
    // ---- bolts
    for (const b of bolts) { const q = b.p; b.p = add(b.p, b.d, N.bolt * dt); if (S.t - b.t > N.life) b.x = 1;
      if (!b.own) { if (segHit(b.p, q, P.p, N.hitP)) { b.x = 1; S.minHit = Math.min(S.minHit ?? 99, S.t - b.c.t); b.c.hits++; hullP -= N.rDmg; S.taken += N.rDmg; if (b.c.hits > N.cleanMax) open = false; } }
      else if (segHit(b.p, q, E.p, N.hitR)) { b.x = 1; const m = N.dmg * (open ? N.openMul : 1); hullE -= one ? 0 : m; S.dealt += m; S.hits++; if (b.c) b.c.dealt += m; } }
    bolts = bolts.filter(b => !b.x); S.t += dt; S.quiet = Math.max(S.quiet || 0, S.t - (S.starts.at(-1) ?? 0));
  }
  if (cur && S.dealt1.length < S.attacks && !one) { S.taken1.push(cur.hits * N.rDmg); S.dealt1.push(cur.dealt); }
  S.a0 = Math.abs(a0) / RAD; S.won = hullE <= 0; S.lost = hullP <= 0; S.hullP = hullP; S.hullE = hullE; S.pStalls = P.stalls; S.eStalls = E.stalls; return S;
}
export const mean = a => a.length ? a.reduce((x, y) => x + y, 0) / a.length : NaN;
export const q = (a, f) => { const s = [...a].sort((x, y) => x - y); return s[Math.floor(f * (s.length - 1))]; };
export function many(over, person, policy, n, one, limit) { const o = []; for (let i = 1; i <= n; i++) o.push(fight(over, person, policy, i * 7 + 3, one, limit)); return o; }
