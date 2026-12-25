// Simulated players. They get the same senses as any pilot and act on what they saw a moment ago.
import { RULES as R, dot, sub, add, mul, len, unit, cross, clamp, angle, rockAt } from './sky.mjs';
const DEG = Math.PI / 180;

// Hands: what skill does, from 0 (a beginner) to 1 (an ace).
// react: seconds between seeing and acting. aim: usual error in degrees. lead: how much of the needed lead they allow for.
// dodge: how hard they break. look: seconds they look ahead for rock. slow: speed they let themselves fall to.
export const hands = q => ({ react: 0.7 - 0.5 * q, aim: 3.4 - 2.4 * q, lead: 0.65 + 0.33 * q, dodge: 0.6 + 0.4 * q, look: 1.8 + q, slow: 16 + 5 * q });
// Temper: habits, which go with any hands. skill: the hands usual for the kind, when nothing else is asked for.
// heed: chance that they act on a warning they believe. flinch: chance that they break away when hit.
// shake: chance, each time they look back, that they break away from a foe on their tail.
// reach: where they start to shoot. nerve: share of hull below which they look for cover. pick: whom they fight. keep: how long they stay with one foe.
export const KINDS = {
  newcomer: { skill: 0, heed: 0.55, flinch: 0.35, shake: 0.35, reach: 210, nerve: 0.35, pick: 'nearest', keep: 0.5 },
  brawler: { skill: 0.5, heed: 0.15, flinch: 0.45, shake: 0.4, reach: 130, nerve: 0, pick: 'stick', keep: 1 },
  careful: { skill: 0.55, heed: 0.95, flinch: 0.9, shake: 0.7, reach: 230, nerve: 0.65, pick: 'alone', keep: 0.6 },
  regular: { skill: 0.6, heed: 0.75, flinch: 0.8, shake: 0.7, reach: 180, nerve: 0.35, pick: 'handy', keep: 0.8 },
  ace: { skill: 1, heed: 0.95, flinch: 0.9, shake: 0.95, reach: 190, nerve: 0.25, pick: 'threat', keep: 0.8 },
};
// Moods, from the moment the player first falls below half hull.
const MOODS = { angry: { heed: 0, flinch: 0.15, nerve: 0 }, shaken: { heed: 1, flinch: 1, shake: 1 } };

// who: a kind ('ace'), or { kind, skill, mood }
export function makePlayer(who, r, sky, kite) {
  const { kind, skill = KINDS[kind].skill, mood = '' } = typeof who === 'string' ? { kind: who } : who;
  let K = { ...KINDS[kind], ...hands(skill) }, moody = false;
  const me0 = { react: K.react, aim: K.aim, lead: K.lead };
  const past = [], foes = {}; // what the player remembers of each foe
  let err = [0, 0], target = '', targetAt = -9, dodge = null, cover = null, coverRest = 0, startled = -9, shy = null, wander = null, lookBack = 0, lined = 0, patience = 7, out = null;

  function avoid(pos, vel, want) {
    const ahead = [0.5, 1].map(k => add(pos, vel, K.look * k));
    for (const o of sky.islands) {
      for (const p of [add(pos, vel, 0.4), ...ahead]) if (rockAt(o, p) < 1.22) {
        const n = unit([(pos[0] - o.x) / o.rx ** 2, (pos[1] - o.y) / o.ry ** 2, (pos[2] - o.z) / o.rz ** 2]);
        const v = unit(vel), slide = sub(v, mul(n, Math.min(0, dot(v, n)))); // along the rock, and off it
        return unit(add(unit(slide), n, 0.9));
      }
    }
    if (pos[1] + vel[1] * 2.5 < 60) return unit([want[0], Math.max(want[1], 0.3), want[2]]);
    if (pos[1] > R.ceiling - 60) return unit([want[0], Math.min(want[1], -0.1), want[2]]);
    const d = Math.hypot(pos[0], pos[2]);
    if (d > R.radius - 130) { const c = unit([-pos[0], 0, -pos[2]]); if (dot(want, c) < 0.4) return unit(add([want[0] * 0.3, want[1] * 0.5, want[2] * 0.3], c)); }
    return want;
  }
  const nearestOf = (list, pos, f) => list.reduce((b, c) => { const d = f(c, pos); return d < b[0] ? [d, c] : b; }, [1e9, null])[1];

  return { kind, breaking: () => !!dodge, think(s) {
    const t = s.t, me = s.me, pos = me.pos; past.push(s);
    if (mood && !moody && me.hull < kite.full / 2) { moody = true; K = { ...K, ...MOODS[mood] }; if (mood === 'shaken') me0.aim *= 1.5; }
    while (past.length > 1 && past[1].t <= t - me0.react) past.shift();
    const view = past[0], lag = t - view.t;
    for (let i = 0; i < 2; i++) err[i] += (-err[i] * 0.12) + r.normal() * me0.aim * 0.45; // aim wanders about the true line
    // Remember what was seen.
    for (const o of view.seen) if (o.side === 'foe') {
      const f = foes[o.id] ||= { trust: 1, warned: -9 };
      Object.assign(f, { barge: !!o.barge, id: o.id, pos: add(o.pos, o.vel, lag), vel: o.vel, dir: o.dir, hull: o.hull, at: t, warn: o.warn });
    }
    for (const w of view.heard) { const f = foes[w.id] ||= { trust: 1, warned: -9, at: -99, hull: 1, vel: [0, 0, 0], dir: mul(w.dir, -1) }; f.id = w.id; f.warn = true; f.heardAt = t; if (t - f.at > 1) { f.pos = add(pos, w.dir, 120); f.vel = me.vel; f.dir = mul(w.dir, -1); } }
    for (const f of Object.values(foes)) if (t - Math.max(f.at, f.heardAt || -99) > 0.25) f.warn = false;
    if (view.shots.length || view.hits.length) for (const f of Object.values(foes)) if (t - f.warned < 4) f.true = true;
    // Warnings: believed as long as shots tend to follow them.
    for (const f of Object.values(foes)) {
      if (f.warned > 0 && !f.judged && t - f.warned > 4) { f.trust = f.true ? Math.min(1, f.trust + 0.5) : f.trust * 0.7; f.judged = true; if (f.warn) { f.warned = t; f.true = f.judged = false; } }
      if (f.warn && !f.was) { if (t - f.warned > 4 || f.judged) { f.warned = t; f.true = f.judged = false; } if (!dodge && f.pos && len(sub(f.pos, pos)) < 330 && r() < K.heed * f.trust) dodge = begin(f, t, me); }
      f.was = f.warn;
    }
    if (view.hits.length && !dodge && t - startled > 2.5) { startled = t; if (r() < K.flinch) dodge = begin({ pos: add(pos, view.hits[0].dir, -80), id: '' }, t, me); }
    if (dodge && t > dodge.until) dodge = null;

    if (!dodge && t > lookBack) { // someone on the tail?
      lookBack = t + r.range(0.8, 1.6);
      const tail = Object.values(foes).find(f => { if (f.barge || !f.pos || t - Math.max(f.at, f.heardAt || -99) > 5) return false; const now = add(f.pos, f.vel, t - f.at), v = sub(now, pos), d = len(v); return d < 130 && dot(v, me.dir) < -0.5 * d && dot(v, f.dir) < -0.5 * d; });
      if (tail && r() < K.shake) { dodge = begin(tail, t, me); dodge.brake = r() < 0.4 ? 1 : 0; }
    }
    const known = Object.values(foes).filter(f => f.pos && t - f.at < 6 && view.t >= 0).map(f => ({ ...f, now: add(f.pos, f.vel, t - f.at) }));
    let want = null, aim = null, fire = false, brake = 0;
    // Choose whom to fight.
    const seen = known.filter(f => t - f.at < 1.5);
    if (seen.length && (t - targetAt > 3 / (1.01 - K.keep * 0.9) / 3 || !seen.some(f => f.id === target))) {
      const cost = f => { const d = len(sub(f.now, pos)), a = angle(me.dir, unit(sub(f.now, pos)));
        if (f.barge) { // a barge never shoots: who bothers with it, and when?
          const near = Math.min(...seen.filter(o => !o.barge).map(o => len(sub(o.now, pos))), 1e4);
          if (K.pick === 'stick') return 1e6; if (K.pick === 'alone') return near > 200 ? -1e3 : 1e6;
          if (K.pick === 'handy') return d * 0.7 + a * 90 - 70; if (K.pick === 'threat') return d * 0.5 + a * 80 - 110; }
        if (K.pick === 'nearest') return d;
        if (K.pick === 'stick') return f.id === target ? -1 : d;
        if (K.pick === 'alone') return d * 0.6 + a * 60 - Math.min(...known.filter(o => o !== f && !o.barge).map(o => len(sub(o.now, f.now))), 300) * 0.8;
        if (K.pick === 'handy') return d * 0.7 + a * 90 - (1 - f.hull) * 60;
        return d * 0.5 + a * 80 - (1 - f.hull) * 120 - (f.warn ? 80 : 0) - (angle(f.dir, unit(sub(pos, f.now))) < 0.4 ? 60 : 0); };
      const best = seen.reduce((b, f) => { const c = cost(f); return c < b[0] ? [c, f] : b; }, [1e9, null])[1];
      if (best) { target = best.id; targetAt = t; }
    }
    const foe = known.find(f => f.id === target);
    // Cover, when hurt.
    if (!cover && t > coverRest && me.hull / kite.full < K.nerve && known.some(f => !f.barge && len(sub(f.now, pos)) < 260)) {
      const c = nearestOf(sky.clouds, pos, (c, p) => len(sub([c.x, c.y, c.z], p)) + 60 * angle(me.dir, unit(sub([c.x, c.y, c.z], p))));
      if (c && len(sub([c.x, c.y, c.z], pos)) < 420) cover = { c, until: t + r.range(9, 15), a: r.range(0, 6) };
    }
    if (cover) {
      const c = cover.c, d = len(sub([c.x, c.y, c.z], pos)); if (t > cover.until) { cover = null; coverRest = t + 20; }
      cover && (cover.a += 0.05); const ring = c.r * 0.45, a = cover ? cover.a : 0;
      want = d > c.r * 0.7 ? unit(sub([c.x, c.y, c.z], pos)) : unit(sub([c.x + Math.cos(a) * ring, c.y, c.z + Math.sin(a) * ring], pos));
    }
    if (foe) {
      const to = sub(foe.now, pos), d = len(to), fly = d / R.boltSpeed, lead = unit(add(to, foe.vel, fly * me0.lead));
      const side = unit(cross(lead, [0.01, 1, 0])), up = cross(side, lead);
      aim = unit(add(add(lead, side, err[0] * DEG), up, err[1] * DEG));
      if (d < K.reach && t - foe.at < 0.8 && angle(me.dir, lead) < (R.swivel + 2) * DEG) fire = true;
      if (!want) {
        want = lead;
        if (d < (foe.barge ? 40 : 30) || (shy && t < shy.until)) { if (!shy || t > shy.until) shy = { until: t + 0.9, dir: unit(add(cross(unit(to), [0, 1, 0]), [0, r.range(-0.4, 0.7), 0])) }; want = shy.dir; }
        else if (d > 260 && kind === 'ace' && !foe.barge && pos[1] < foe.now[1] + 40 && me.speed > 26) { // gain height first
          const c = nearestOf(sky.warm, pos, (c, p) => Math.hypot(c.x - p[0], c.z - p[2]));
          const h = c && Math.hypot(c.x - pos[0], c.z - pos[2]) < 200 ? unit([c.x - pos[0], 40, c.z - pos[2]]) : unit([to[0], Math.abs(d) * 0.25, to[2]]); want = h;
        } else if (kind === 'careful' && !foe.barge && d < 100 && angle(me.dir, lead) > 0.6) want = unit(add(cross(unit(to), [0, dot(cross(unit(to), [0, 1, 0]), me.dir) > 0 ? 1 : -1, 0]), me.dir, 0.5)); // keep off, sideways
        if (d < 75 && !foe.barge && angle(me.dir, foe.dir) < 0.6 && me.speed > 30) brake = 0.7;
      }
    }
    // Nobody circles for ever: after 5 to 9 s close by with no one lined up, fly straight out for 3 s, then turn back in.
    if (!foe || fire || len(sub(foe.now, pos)) > 140) lined = t;
    if (!out && t - lined > patience) { out = { until: t + 3, dir: unit([me.dir[0], -0.12, me.dir[2]]) }; patience = r.range(5, 9); }
    if (out) { if (t > out.until) { out = null; lined = t; } else want = out.dir; }
    if (dodge) { // a corkscrew about the line of fire: the harder, the better the player
      const g = (t - dodge.from) * 1.7 * dodge.spin, line = unit(sub(pos, dodge.pos)), up = cross(dodge.dir, line), way = add(mul(dodge.dir, Math.cos(g)), up, Math.sin(g));
      want = unit(add(add(mul(way, K.dodge), line, 0.1), me.dir, 1.05 - K.dodge)); brake = dodge.brake || 0; }
    if (!want) { // no one in sight: look where someone was last seen, else circle up in warm air
      const last = Object.values(foes).filter(f => f.pos && t - f.at < 25).sort((a, b) => b.at - a.at)[0];
      if (last && len(sub(last.pos, pos)) > 60) want = unit(sub(last.pos, pos));
      else { if (!wander || t > wander.until) { const c = r.pick(sky.warm); wander = { until: t + 14, p: [c.x + r.range(-60, 60), r.range(260, 480), c.z + r.range(-60, 60)] }; } want = unit(sub(wander.p, pos)); }
    }
    // Speed is life: how much of it depends on the player.
    const steep = Math.max(-0.1, (me.speed - K.slow) / 22); if (want[1] > steep) want = unit([want[0], steep, want[2]]);
    if (me.speed < K.slow && pos[1] > 90) want = unit([want[0], Math.min(want[1], -0.45), want[2]]);
    if (pos[1] < 170 && me.speed > K.slow) want = unit([want[0], Math.max(want[1], (110 - pos[1]) / 160), want[2]]); // the sea is death
    return { steer: avoid(pos, me.vel, want), aim, fire, brake };
  } };

  function begin(f, t, me) {
    const line = unit(sub(me.pos, f.pos)), side = unit(cross(line, [0.01, 1, 0])), s = dot(side, me.dir) >= 0 ? 1 : -1, flip = r() < 0.25 ? -1 : 1;
    const v = me.speed > 34 ? r.range(-0.5, 0.9) : r.range(-0.9, 0.2);
    return { from: t, spin: r() < 0.5 ? 1 : -1, until: t + r.range(1.5, 2.6), pos: f.pos, dir: unit(add(mul(side, s * flip), [0, v, 0])) };
  }
}
