'use strict';
const { rng, dist, Grid } = require('./geometry');
const { Player } = require('./player');
const { Room } = require('./host');
const KIND = {
  reeve: { walk: .16, run: .34, reach: 1.3, lunge: 3, recover: 10, min: 4, max: 25 },
  slinger: { walk: .16, run: .30, reach: 9, lunge: 0, recover: 14, min: 4, max: 25 },
};
const VIEW = 10, CONE = Math.PI / 3, NEAR = 2, HEARTS = 6, SHOUT = 14, R = .35;
const MOODS = ['calm', 'curious', 'hunting', 'searching'];
const num = v => typeof v === 'number' && isFinite(v), pt = q => q && num(q.x) && num(q.y);

class World {
  // level: {rows, boat, shells, npcs}; traits: a scripted player, or opt.puppet(world,t) -> player command
  constructor(level, traits, seed, script, opt = {}) {
    this.grid = new Grid(level.rows); this.level = level; this.opt = opt; this.t = 0; this.events = []; this.frames = [];
    this.rnd = rng(seed * 31 + 7); this.prng = rng(seed * 101 + 3);
    this.boat = level.boat; this.shells = level.shells.map(s => ({ ...s, taken: false }));
    this.p = { ...(level.player || level.boat), facing: 0, vx: 0, vy: 0, hearts: HEARTS, state: 'free', until: 0, dodgeReady: 0, stamina: 45, safeUntil: 0, act: 'still' };
    this.npcs = level.npcs.map(n => ({ id: n.id, kind: n.kind, temper: n.temper, x: n.x, y: n.y, facing: Math.atan2(n.beat[1 % n.beat.length].y - n.y, n.beat[1 % n.beat.length].x - n.x), state: 'ready', until: 0, mood: 'calm', bumped: null, last: null, inbox: [], sayAt: -99, spawn: n }));
    this.player = opt.puppet ? null : new Player(this, traits); this.noises = []; this.stones = []; this.over = null; this.errors = [];
    const map = { w: this.grid.w, h: this.grid.h, rows: level.rows, gates: this.grid.gates.map(g => ({ id: g.id, x: g.x, y: g.y })), shells: level.shells.map(s => ({ x: s.x, y: s.y })), boat: { ...level.boat } };
    const squad = level.npcs.map(n => ({ id: n.id, kind: n.kind, temper: n.temper }));
    this.rooms = script ? level.npcs.map(n => new Room(script, { id: n.id, kind: n.kind, temper: n.temper, spawn: { x: n.x, y: n.y }, beat: n.beat, squad, map }, this.grid, seed * 53 + n.id)) : null;
    if (this.rooms) this.rooms.forEach((q, i) => { if (q.err) this.errors.push({ t: 0, id: i, err: q.err }); });
  }
  event(type, d = {}) { this.events.push({ t: this.t, type, ...d }); }
  noise(at, kind, radius) { this.noises.push({ x: at.x, y: at.y, kind, radius }); }
  sees(n, q) {
    const d = dist(n, q); if (d > VIEW) return false;
    if (d > NEAR) { let a = Math.atan2(q.y - n.y, q.x - n.x) - n.facing; a = Math.abs(Math.atan2(Math.sin(a), Math.cos(a))); if (a > CONE) return false; }
    return this.grid.sight(n, q);
  }
  sense(n) {
    const p = this.p, s = { t: this.t, me: { x: n.x, y: n.y, facing: n.facing, state: n.state, bumped: n.bumped }, player: null, mates: [], noises: [], heard: n.inbox, gates: [], shells: [], last: n.last };
    n.inbox = []; n.last = null;
    if (this.sees(n, p)) s.player = { x: p.x, y: p.y, vx: p.vx, vy: p.vy, facing: p.facing, look: p.hearts > 4 ? 'fresh' : p.hearts > 2 ? 'hurt' : 'limping', act: p.act };
    for (const m of this.npcs) if (m !== n && this.sees(n, m)) s.mates.push({ id: m.id, kind: m.kind, x: m.x, y: m.y, state: m.state, mood: m.mood });
    for (const q of this.noisesNow) { const d = Math.hypot(q.x - n.x, q.y - n.y); if (d <= q.radius && !(q.kind === 'steps' && s.player)) { const j = d * .15; s.noises.push({ kind: q.kind, x: q.x + (this.rnd() * 2 - 1) * j, y: q.y + (this.rnd() * 2 - 1) * j }); } }
    for (const g of this.grid.gates) if (this.sees(n, g)) s.gates.push({ id: g.id, open: g.open });
    this.shells.forEach((q, i) => { if (!q.taken && this.sees(n, q)) s.shells.push(i); });
    return s;
  }
  body(o, nx, ny, self) { // try to move o to nx,ny; returns what stopped it
    if (!this.grid.fits(nx, ny, R)) { for (const g of this.grid.gates) if (!g.open && Math.abs(g.x - nx) < .5 + R && Math.abs(g.y - ny) < .5 + R) return 'gate:' + g.id; return 'wall'; }
    for (const m of this.npcs) if (m !== self) { const d = Math.hypot(m.x - nx, m.y - ny); if (d < .7 && d < Math.hypot(m.x - o.x, m.y - o.y)) return 'npc:' + m.id; }
    if (self !== this.p) { const d = Math.hypot(this.p.x - nx, this.p.y - ny); if (d < .7 && d < Math.hypot(this.p.x - o.x, this.p.y - o.y)) return 'player'; }
    return null;
  }
  shift(o, dx, dy) {
    let b = this.body(o, o.x + dx, o.y + dy, o); if (!b) { o.x += dx; o.y += dy; return null; }
    if (Math.abs(dx) > .02 && !this.body(o, o.x + dx, o.y, o)) { o.x += dx; return Math.abs(dx) > Math.abs(dy) ? null : b; }
    if (Math.abs(dy) > .02 && !this.body(o, o.x, o.y + dy, o)) { o.y += dy; return Math.abs(dy) > Math.abs(dx) ? null : b; }
    return b;
  }
  hurt(n, how) {
    const p = this.p; if (this.t < p.safeUntil) return 'missed';
    p.hearts--; p.safeUntil = this.t + 8; p.state = 'reel'; p.until = this.t + 4; p.act = 'reel';
    this.event('hit', { id: n.id, how, windStart: n.windStart, wind: n.wind, hearts: p.hearts, react: this.player ? this.player.k.react : 6 }); this.noise(p, 'fight', 10); if (p.hearts <= 0) this.over = 'downed'; return 'hit';
  }
  step() {
    const t = this.t, p = this.p, G = this.grid;
    for (const g of G.gates) if (!g.open && t >= g.until && dist(p, g) > .9 && this.npcs.every(n => dist(n, g) > .9)) { g.open = true; this.event('gate-open', { gate: g.id }); this.noise(g, 'gate', 9); }
    // wardens think
    this.noisesNow = this.noises; this.noises = []; let work = 0; const acts = [];
    for (const n of this.npcs) {
      if (!this.rooms) { acts.push(null); continue; }
      const sense = this.sense(n); n.saw = !!sense.player; const r = this.rooms[n.id].tick(sense); work += r.used; if (r.err && this.errors.length < 50) this.errors.push({ t, id: n.id, err: r.err }); acts.push(r.act && typeof r.act === 'object' ? r.act : null);
    }
    // player acts
    const cmd = this.opt.puppet ? this.opt.puppet(this, t) : this.player.step(t); let ox = p.x, oy = p.y;
    if (p.state !== 'free' && t >= p.until) p.state = 'free';
    if (cmd.teleport) { ox = p.x = cmd.teleport.x; oy = p.y = cmd.teleport.y; } // staged situations only
    if (p.state === 'dodge') this.shift(p, p.dx * .42, p.dy * .42);
    else if (p.state === 'free') {
      p.act = 'still';
      if (cmd.dodge && t >= p.dodgeReady) { p.state = 'dodge'; p.until = t + 5; p.dodgeReady = t + 15; p.dx = cmd.dodge.x; p.dy = cmd.dodge.y; p.act = 'dodge'; this.event('dodge'); }
      else if (cmd.swing !== null && cmd.swing !== undefined) { const n = this.npcs[cmd.swing]; p.state = 'swing'; p.act = 'swing'; p.until = t + 4; if (dist(n, p) < 1.7) { n.state = 'stagger'; n.until = t + 22; n.last = 'countered'; this.event('countered', { id: n.id }); this.noise(p, 'fight', 10); } }
      else if (cmd.move) {
        const d = Math.hypot(cmd.move.x - p.x, cmd.move.y - p.y); let run = cmd.run && p.stamina > 0 && !p.winded; p.stamina = Math.max(0, p.stamina - (run ? 1 : 0)); if (p.stamina <= 0) p.winded = true;
        const v = Math.min(d, cmd.speed || (run ? .4 : .25)); if (d > .01) { const a = Math.atan2(cmd.move.y - p.y, cmd.move.x - p.x); p.facing = a; if (this.shift(p, Math.cos(a) * v, Math.sin(a) * v)) { const s = (t >> 3) % 2 ? 1 : -1; this.shift(p, Math.cos(a + s * 1.57) * v, Math.sin(a + s * 1.57) * v); } p.act = run ? 'run' : 'walk'; }
        if (t % 5 === 0) this.noise(p, 'steps', run ? 8 : 2.5);
      }
      if (pt(cmd.pebble)) { this.noise(cmd.pebble, 'steps', 8); this.event('pebble', { x: cmd.pebble.x, y: cmd.pebble.y }); }
      if (cmd.gate !== null && cmd.gate !== undefined) { const g = G.gates[cmd.gate]; if (g.open && dist(p, g) > .9 && this.npcs.every(n => dist(n, g) > .9)) { g.open = false; g.until = t + (cmd.gateFor || 250); this.event('gate-shut', { gate: g.id }); this.noise(g, 'gate', 9); } }
    }
    if (p.act !== 'run') p.stamina = Math.min(45, p.stamina + .7); if (p.stamina > 25) p.winded = false; p.vx = p.x - ox; p.vy = p.y - oy;
    // wardens act
    this.npcs.forEach((n, i) => this.act(n, acts[i] || {}, t));
    // stones
    this.stones = this.stones.filter(s => {
      for (let k = 0; k < 4; k++) {
        if (s.near > 1) { s.near = dist(p, s); if (s.near <= 1) this.event('honest', { id: s.n.id }); }
        s.x += s.dx * .2; s.y += s.dy * .2; s.left -= .2;
        if (G.solid(Math.floor(s.x), Math.floor(s.y)) || s.left <= 0) { s.n.last = s.n.last || 'missed'; return false; }
        const m = this.npcs.find(m => m !== s.n && dist(m, s) < .4); if (m) { if (m.state !== 'stagger') { m.state = 'stagger'; m.until = t + 12; } s.n.last = 'hit-mate'; this.event('friendly', { id: s.n.id, mate: m.id }); return false; }
        if (dist(p, s) < .45) { const dodged = p.state === 'dodge'; if (dodged) { s.n.last = 'dodged'; this.event('dodged', { id: s.n.id }); this.player && this.player.learn(s.n, s.n.wind); return false; } s.n.last = this.hurt(s.n, 'stone'); this.player && this.player.learn(s.n, s.n.wind); return false; }
      } return true;
    });
    // record
    const shown = this.npcs.map(n => Math.abs(n.x - p.x) <= 10 && Math.abs(n.y - p.y) <= 7 && G.sight(p, n, false) ? 1 : 0);
    this.frames.push({ px: p.x, py: p.y, act: p.act, hearts: p.hearts, work, n: this.npcs.map((n, i) => [n.x, n.y, n.state, n.mood, n.saw ? 1 : 0, shown[i], n.bumped, n.wants ? 1 : 0]) });
    if (!this.opt.puppet && this.shells.every(s => s.taken) && dist(p, this.boat) < .8) this.over = 'home';
    this.t++;
  }
  act(n, a, t) {
    const K = KIND[n.kind], p = this.p; n.bumped = null; n.wants = false;
    if (MOODS.includes(a.mood) && a.mood !== n.mood) { n.mood = a.mood; this.event('mood', { id: n.id, mood: a.mood }); }
    if (a.say !== undefined && a.say !== null && t - n.sayAt >= 5) { const msg = JSON.stringify(a.say); if (msg && msg.length <= 300) { n.sayAt = t; this.event('shout', { id: n.id }); for (const m of this.npcs) if (m !== n && dist(m, n) <= SHOUT) m.inbox.push({ from: n.id, x: n.x, y: n.y, t, msg: JSON.parse(msg) }); } }
    if ((n.state === 'recover' || n.state === 'stagger') && t >= n.until) n.state = 'ready';
    if (n.state === 'windup') {
      if (a.cancel === true && t < n.until - K.lunge) { n.state = 'recover'; n.until = t + 5; this.event('cancel', { id: n.id }); return; }
      if (t < n.until - K.lunge) { if (pt(a.face)) this.turn(n, Math.atan2(a.face.y - n.y, a.face.x - n.x), .35); return; }
      if (n.kind === 'reeve') { this.shift(n, Math.cos(n.facing) * .42, Math.sin(n.facing) * .42); if (t < n.until) return; }
      this.release(n, a, t); return;
    }
    if (n.state !== 'ready') return;
    if (a.strike && typeof a.strike === 'object') {
      n.wind = Math.max(K.min, Math.min(K.max, Math.round(num(a.strike.windup) ? a.strike.windup : 10))); n.state = 'windup'; n.windStart = t; n.until = t + n.wind; n.judged = false; if (pt(a.face)) this.turn(n, Math.atan2(a.face.y - n.y, a.face.x - n.x), .6); this.event('windup', { id: n.id, wind: n.wind }); return;
    }
    if (pt(a.move)) {
      const d = Math.hypot(a.move.x - n.x, a.move.y - n.y); if (d > .02) { n.wants = true; const v = Math.min(d, a.speed === 'run' ? K.run : K.walk), h = Math.atan2(a.move.y - n.y, a.move.x - n.x); n.bumped = this.shift(n, Math.cos(h) * v, Math.sin(h) * v); if (!pt(a.face)) this.turn(n, h, .6); }
    }
    if (pt(a.face)) this.turn(n, Math.atan2(a.face.y - n.y, a.face.x - n.x), .6);
  }
  turn(n, to, max) { let d = Math.atan2(Math.sin(to - n.facing), Math.cos(to - n.facing)); n.facing += Math.max(-max, Math.min(max, d)); }
  release(n, a, t) {
    const p = this.p, K = KIND[n.kind]; n.state = 'recover'; n.until = t + K.recover; this.event('blow', { id: n.id, wind: n.wind });
    if (n.kind === 'slinger') { const h = pt(a.aim) ? Math.atan2(a.aim.y - n.y, a.aim.x - n.x) : n.facing; this.stones.push({ n, x: n.x, y: n.y, dx: Math.cos(h), dy: Math.sin(h), left: 10, near: 99 }); return; }
    const off = Math.atan2(p.y - n.y, p.x - n.x) - n.facing; if (dist(n, p) <= K.reach + 1) this.event('honest', { id: n.id });
    if (dist(n, p) <= K.reach && Math.abs(Math.atan2(Math.sin(off), Math.cos(off))) < 1.05 && this.grid.clear(n, p, .05)) { this.player && this.player.learn(n, n.wind); if (p.state === 'dodge') { n.last = 'dodged'; this.event('dodged', { id: n.id }); } else n.last = this.hurt(n, 'hook'); }
    else n.last = 'missed';
  }
  run(max = 3000) { while (!this.over && this.t < max) this.step(); return { result: this.over || 'dawn', ticks: this.t, hearts: this.p.hearts, shells: this.shells.filter(s => s.taken).length, load: this.rooms ? this.rooms.map(r => r.loadUsed) : [], errors: this.errors, events: this.events, frames: this.frames }; }
}
module.exports = { World, KIND, HEARTS };
