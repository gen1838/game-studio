'use strict';
const { dist } = require('./geometry');
// A scripted player. It only acts on what is on its screen.
// traits: react (ticks to notice a wind-up), dodge (0-1 how often it tries), timing (spread of dodge timing, ticks),
//   fear (tiles: hunters nearer than this make it think of running), nerve (0-1 how often it carries on anyway),
//   run (0-1 how much it runs), care (0-1 how far round visible wardens it walks), counter (0-1 punishes a missed blow),
//   order ('near' | 'far' | 'random': which shell next), wander (0-1 strolls about between shells), taunt (0-1 goes looking for wardens),
//   camp (extra ticks it lies low in reeds), pebble (0-1 throws a pebble, which sounds like running feet, to mislead),
//   shift ({ after: shells taken, to: traits }: plays differently from then on),
//   gate (0-1 shuts gates on chasers), hide (0-1 uses reeds), pick (ticks to pick up a shell)
class Player {
  constructor(world, traits) { Object.assign(this, { w: world, k: traits, seen: new Map(), est: {}, threats: new Map(), route: null, routeAt: -99, mode: 'goal', until: 0, pickT: 0, panicPt: null }); }
  onScreen(n) { const p = this.w.p; return Math.abs(n.x - p.x) <= 10 && Math.abs(n.y - p.y) <= 7 && this.w.grid.sight(p, n, false); }
  step(t) {
    if (this.k.shift && this.w.shells.filter(s => s.taken).length >= this.k.shift.after) { const to = this.k.shift.to; this.k = { ...this.k, shift: null, ...to }; }
    const { w, k } = this, p = w.p, r = w.prng, vis = [];
    for (const n of w.npcs) if (this.onScreen(n)) { vis.push(n); this.seen.set(n.id, { x: n.x, y: n.y, t, mood: n.mood }); }
    const out = { move: null, run: false, dodge: null, swing: null, gate: null, pebble: null };
    // 1. wind-ups
    for (const n of vis) {
      if (n.state !== 'windup') { this.threats.delete(n.id); continue; }
      const near = n.kind === 'reeve' ? dist(n, p) < 3.4 : dist(n, p) < 10; if (!near) continue;
      let th = this.threats.get(n.id);
      if (!th || th.start !== n.windStart) {
        const behind = Math.cos(Math.atan2(n.y - p.y, n.x - p.x) - p.facing) < -.2;
        th = { start: n.windStart, notice: t + Math.max(1, Math.round(k.react + r.gauss() * .8 + (behind ? 2 : 0))), try: r() < k.dodge, at: null }; this.threats.set(n.id, th);
      }
      if (t >= th.notice && th.at === null && th.try) { const fly = n.kind === 'slinger' ? dist(n, p) / .8 : 0; th.at = Math.max(t, Math.round(th.start + (this.est[n.id] ?? 11) + fly - 2 + r.gauss() * k.timing)); th.n = n; }
      if (n.kind === 'slinger') this.lastSling = { ...th, id: n.id };
    }
    let due = null; for (const th of this.threats.values()) if (th.at !== null && t >= th.at && !th.used) due = due || th;
    if (this.lastSling && this.lastSling.at !== null && t >= this.lastSling.at && !this.lastSling.used && t - this.lastSling.at < 3) { due = due || this.lastSling; }
    if (due && p.state === 'free' && t >= p.dodgeReady) {
      due.used = true; if (this.lastSling && this.lastSling.start === due.start) this.lastSling.used = true;
      const a = Math.atan2(p.y - due.n.y, p.x - due.n.x) + (r() < .5 ? 1 : -1) * 1.1; out.dodge = { x: Math.cos(a), y: Math.sin(a) }; return out;
    }
    // 2. punish a warden that is recovering
    const open = vis.find(n => n.state === 'recover' && n.kind === 'reeve' && dist(n, p) < 1.6);
    if (open && !open.judged) { open.judged = true; if (r() < k.counter) { out.swing = open.id; return out; } }
    // 3. where to go
    const hunters = vis.filter(n => n.mood === 'hunting' && dist(n, p) < k.fear);
    if (hunters.length) this.lastHunted = t;
    if (this.mode === 'goal' && hunters.length && t >= (this.think || 0)) { this.think = t + 12; if (r() > k.nerve) { this.mode = 'flee'; this.until = t + 25 + Math.floor(r() * 25); this.panicPt = this.safePoint(hunters, r); this.route = null; } }
    if (this.mode === 'flee' && (t >= this.until || (this.panicPt && dist(p, this.panicPt) < .6))) {
      const hidden = w.grid.reed[Math.floor(p.y) * w.grid.w + Math.floor(p.x)] && !vis.some(n => n.mood === 'hunting');
      if (hidden && t < this.until + 40 + (k.camp || 0)) return out; this.mode = 'goal'; this.route = null; this.think = t + 30;
    }
    const goal = w.shells.filter(s => !s.taken);
    let target;
    if (this.mode === 'flee') target = this.panicPt;
    else {
      const s = goal.find(s => dist(s, p) < .7);
      if (s) { if (hunters.some(n => dist(n, p) < 3) && r() > k.nerve) this.pickT = 0; if (++this.pickT >= k.pick) { s.taken = true; w.event('shell', { left: goal.length - 1 }); w.noise(p, 'shell', 5); this.pickT = 0; this.route = null; this.goal = null; if (goal.length > 1) this.detour = r() < (k.taunt || 0) ? this.lookFor(r) : r() < (k.wander || 0) ? this.stroll(r) : null; this.detourTill = t + 150; } return out; }
      this.pickT = 0;
      if (this.detour && (t > this.detourTill || dist(p, this.detour) < 1 || hunters.length)) { this.detour = null; this.route = null; }
      if (this.detour) target = this.detour;
      else if (!goal.length) target = w.boat; else { if (!this.goal || this.goal.taken) { let best = null, bc = 1e9; for (const s2 of goal) { const q = this.plan(s2, 0), c = q && (k.order === 'far' ? -q.cost : k.order === 'random' ? r() : q.cost); if (q && c < bc) { bc = c; best = s2; } } this.goal = best || goal[0]; } target = this.goal; }
    }
    if (!this.route || t - this.routeAt > 12) { this.route = this.plan(target, k.care); this.routeAt = t; this.ri = 1; }
    const q = this.route; if (!q) { this.mode = 'goal'; return out; }
    while (this.ri < q.length - 1 && dist(p, q[this.ri]) < .35) this.ri++;
    out.move = q[Math.min(this.ri, q.length - 1)]; if (this.ri >= q.length - 1) out.move = target;
    const pressed = t - (this.lastHunted ?? -99) < 15;
    out.run = pressed || this.mode === 'flee' || (Math.floor(t / 40) * 37 % 100) / 100 < k.run;
    if (k.pebble && pressed && t >= (this.pebbleAt || 0) && out.move) { this.pebbleAt = t + 90; if (r() < k.pebble) { const a = Math.atan2(out.move.y - p.y, out.move.x - p.x) + Math.PI + (r() - .5) * 2, d = 6 + r() * 3; out.pebble = { x: Math.max(1.5, Math.min(w.grid.w - 1.5, p.x + Math.cos(a) * d)), y: Math.max(1.5, Math.min(w.grid.h - 1.5, p.y + Math.sin(a) * d)) }; } }
    // 4. shut a gate on a chaser
    for (const g of w.grid.gates) if (g.open && dist(g, p) > .9 && dist(g, p) < 1.7 && this.wasNearGate === g.id && hunters.some(n => dist(n, g) < 6 && dist(n, p) > dist(n, g))) { this.wasNearGate = -1; if (r() < k.gate) out.gate = g.id; }
    for (const g of w.grid.gates) if (dist(g, p) < .5) this.wasNearGate = g.id;
    return out;
  }
  stroll(r) { const G = this.w.grid; for (let i = 0; i < 20; i++) { const c = { x: Math.floor(1 + r() * (G.w - 2)) + .5, y: Math.floor(1 + r() * (G.h - 2)) + .5 }; if (G.fits(c.x, c.y, .35) && dist(c, this.w.p) < 16) return c; } return null; }
  lookFor(r) { let b = null; for (const s of this.seen.values()) if (!b || s.t > b.t) b = s; return b ? { x: b.x, y: b.y } : this.stroll(r); }
  safePoint(hunters, r) {
    const { w, k } = this, p = w.p; let best = null, bs = -1e9;
    for (let i = 0; i < 14; i++) {
      const a = r() * 6.283, d = 5 + r() * 7, c = { x: Math.floor(p.x + Math.cos(a) * d) + .5, y: Math.floor(p.y + Math.sin(a) * d) + .5 };
      if (!w.grid.fits(c.x, c.y, .35)) continue;
      let s = 0; for (const n of hunters) { s += Math.min(9, dist(n, c)); if (!w.grid.sight(n, c, false)) s += 3; }
      if (w.grid.reed[Math.floor(c.y) * w.grid.w + Math.floor(c.x)]) s += 8 * k.hide; if (s > bs) { bs = s; best = c; }
    }
    return best || { x: p.x, y: p.y };
  }
  plan(to, care) {
    const { w } = this, G = w.grid, list = care > 0 ? [...this.seen.values()].filter(s => w.t - s.t < 40) : [];
    return G.path(w.p, to, i => G.gateAt[i] >= 0 && !G.gates[G.gateAt[i]].open, list.length ? i => { const x = i % G.w + .5, y = Math.floor(i / G.w) + .5; let c = 0; for (const s of list) { const d = Math.hypot(s.x - x, s.y - y); if (d < 5) c += care * (5 - d); } return c; } : null);
  }
  learn(n, wind) { const e = this.est[n.id] ?? 11; this.est[n.id] = e + (wind - e) * .5; } // it learns each warden's own timing
}
const SAMPLE_PLAYERS = {
  newcomer: { react: 9, dodge: .5, timing: 2.5, fear: 5, nerve: .45, run: .5, care: .2, counter: 0, gate: .1, hide: .1, pick: 22 },
  regular: { react: 6, dodge: .75, timing: 1.6, fear: 5, nerve: .6, run: .5, care: .8, counter: .25, gate: .4, hide: .3, pick: 16 },
  veteran: { react: 3, dodge: .95, timing: .8, fear: 4, nerve: .75, run: .6, care: 1.6, counter: .6, gate: .7, hide: .3, pick: 12 },
};
module.exports = { Player, SAMPLE_PLAYERS };
