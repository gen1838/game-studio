// One flight: a simulated player, 1 to 4 foes and sometimes a wingman, in one sky. Same inputs, same flight, always.
import { RULES as R, chance, dot, sub, add, mul, len, unit, cross, clamp, angle, airAt, rockAt, hiddenBy, facing, makeSky } from './sky.mjs';
import { makePlayer } from './players.mjs';
import { makeMind } from './host.mjs';

export const CHARACTERS = ['gannet', 'wren', 'heron', 'owl'];
export const FOE_HULL = [0, 14, 8, 6, 5]; // by number of foes
export const LONE_BOLT = 2; // a foe who flies alone carries a heavier bow: each hit costs 2 hull, not 1
export const PLAYER_HULL = 16, FRIEND_HULL = 8, BARGE_HULL = 20;
const BARGE_SPEED = 15, BARGE_RADIUS = 6;
const DEG = Math.PI / 180, r1 = x => Math.round(x * 10) / 10, r3 = x => Math.round(x * 1000) / 1000;
const v1 = v => [r1(v[0]), r1(v[1]), r1(v[2])], v3 = v => [r3(v[0]), r3(v[1]), r3(v[2])];

class Kite {
  constructor(id, side, hull, pos, dir) {
    Object.assign(this, { id, side, hull, full: hull, pos, dir, speed: 32, vel: mul(dir, 32), turn: [0, 0], steer: dir, aim: null, brake: 0, fire: false, warn: false, stalled: false, load: 0, force: 1, gone: '', warnFrom: -1, warnLast: -9, heardFrom: -1, bumped: -9, rocked: -9, errors: 0 });
  }
}

// setup: { seed, weather, player: kind or { kind, skill, mood }, hull: of the player, 16 when left out, foes: [characters], late: [second each foe joins, 0 or more], barge: true or false, friend: character or null, source: text of the minds file }
export class Flight {
  static async make(setup) {
    const f = new Flight(); f.setup = setup;
    const r = f.r = chance(setup.seed * 104729 + 7);
    const sky = f.sky = makeSky(setup.seed, setup.weather);
    f.t = 0; f.tick = 0; f.bolts = []; f.log = []; f.says = []; f.over = ''; f.thinks = 0;
    const clear = p => sky.islands.every(o => rockAt(o, p) > 1.6);
    const place = (x, y, z) => { let p = [x, y, z]; for (let i = 0; i < 40 && !clear(p); i++) p = [x + r.range(-90, 90), y + r.range(-60, 90), z + r.range(-90, 90)]; return p; };
    const h = r.range(0, 6.2832), pd = [Math.cos(h), 0, Math.sin(h)], pp = place(0, r.range(260, 420), 0);
    f.player = new Kite('player', 'friend', setup.hull || PLAYER_HULL, pp, pd);
    f.kites = [f.player];
    f.pilot = makePlayer(setup.player, chance(setup.seed * 31 + 5), sky, f.player);
    const b = r.range(0, 6.2832);
    setup.foes.forEach((c, i) => {
      const a = b + (i - (setup.foes.length - 1) / 2) * r.range(0.25, 0.9), d = r.range(330, 470);
      const p = place(pp[0] + Math.cos(a) * d, clamp(pp[1] + r.range(-90, 130), 120, 600), pp[2] + Math.sin(a) * d);
      const k = new Kite('foe' + (i + 1), 'foe', FOE_HULL[setup.foes.length], p, unit([pp[0] - p[0], 0, pp[2] - p[2]])); k.character = c; if (setup.foes.length === 1) k.force = LONE_BOLT; k.joins = setup.late?.[i] || 0; if (k.joins) k.gone = 'waiting'; f.kites.push(k);
    });
    if (setup.friend) { const s = cross(pd, [0, 1, 0]), k = new Kite('wing', 'friend', FRIEND_HULL, place(pp[0] + s[0] * 60, pp[1] + 15, pp[2] + s[2] * 60), pd); k.character = setup.friend; f.kites.push(k); }
    f.foes = f.kites.filter(k => k.side === 'foe');
    if (setup.barge) f.addBarge(r); f.wing = f.kites.find(k => k.id === 'wing');
    for (const k of f.kites) if (k !== f.player && k !== f.barge) {
      const mates = f.kites.filter(o => o.side === k.side && o !== k);
      const about = { id: k.id, side: k.side, character: k.character, hull: k.full, bolt: k.force, joins: k.joins || 0, mates: mates.filter(o => o !== f.barge).map(o => ({ id: o.id, character: o.character || '', hull: o.full, joins: o.joins || 0 })), enemies: k.side === 'foe' ? (f.wing ? 2 : 1) : f.foes.length, barge: f.barge ? { id: 'barge', hull: BARGE_HULL } : null, sky: { ...sky, seed: undefined, weather: undefined } };
      try { k.mind = await makeMind(setup.source, about, setup.seed * 977 + f.kites.indexOf(k)); } catch (e) { k.mind = null; f.note('error', { who: k.id, what: String(e && e.message || e) }); }
    }
    return f;
  }
  // A barge of the foes' side: slow and unarmed, it goes round the middle of the sky at one height, clear of rock.
  addBarge(r) {
    let best = null;
    for (let i = 0; i < 60; i++) {
      const c = { x: r.range(-120, 120), z: r.range(-120, 120), y: r.range(220, 460), r: r.range(230, 420), way: r() < 0.5 ? 1 : -1 }; let room = 9;
      for (let a = 0; a < 6.28; a += 0.1) for (const o of this.sky.islands) room = Math.min(room, rockAt(o, [c.x + Math.cos(a) * c.r, c.y, c.z + Math.sin(a) * c.r]));
      if (!best || room > best.room) best = { ...c, room }; if (room > 1.5) break;
    }
    const f = this.foes[0].pos, k = this.barge = new Kite('barge', 'foe', BARGE_HULL, [0, 0, 0], [1, 0, 0]);
    this.ring = { ...best, a: Math.atan2(f[2] - best.z, f[0] - best.x) }; k.speed = BARGE_SPEED; this.sail(k, 0); this.kites.push(k);
  }
  sail(k, dt) {
    const c = this.ring; c.a += c.way * BARGE_SPEED / c.r * dt; k.dir = [-Math.sin(c.a) * c.way, 0, Math.cos(c.a) * c.way]; k.vel = mul(k.dir, BARGE_SPEED);
    k.pos = [c.x + Math.cos(c.a) * c.r, c.y, c.z + Math.sin(c.a) * c.r];
  }
  // A foe who was not there from the start comes in 400 m or more from the player: at his time, or as soon as the others are gone.
  join(k) {
    const p = this.player.pos, r = this.r; let q = null;
    for (let i = 0; i < 60; i++) { const a = r.range(0, 6.2832), d = r.range(400, 480); q = [p[0] + Math.cos(a) * d, clamp(p[1] + r.range(-60, 120), 150, 600), p[2] + Math.sin(a) * d]; if (Math.hypot(q[0], q[2]) < 740 && this.sky.islands.every(o => rockAt(o, q) > 1.6)) break; }
    k.pos = q; k.dir = unit([p[0] - q[0], 0, p[2] - q[2]]); k.steer = k.dir; k.vel = mul(k.dir, k.speed); k.gone = ''; this.note('join', { who: k.id });
  }
  note(type, more) { const e = { t: r3(this.t), type, ...more }; this.log.push(e); return e; }

  // What one kite can see, hear and feel. The same for minds and for simulated players.
  senses(k) {
    const seen = [], heard = [], shots = [];
    for (const o of this.kites) if (o !== k && !o.gone) {
      const d = len(sub(o.pos, k.pos)), see = facing(k.pos, k.dir, o.pos) && !hiddenBy(this.sky, k.pos, o.pos);
      if (see) seen.push({ id: o.id, side: o.side, player: o === this.player, pos: v1(o.pos), vel: v1(o.vel), dir: v3(o.dir), hull: Math.ceil(o.hull / o.full * 5) / 5, warn: o.warn, stalled: o.stalled, ...(o === this.barge ? { barge: true } : {}) });
      if (o.warn && !see && o.side !== k.side && d < R.whistle) heard.push({ id: o.id, dir: v3(unit(sub(o.pos, k.pos))) });
    }
    for (const b of this.bolts) { const to = sub(k.pos, b.pos), d = len(to); if (b.by !== k.id && b.side !== k.side && d < 160 && dot(to, b.dir) > 0.985 * d && facing(k.pos, k.dir, b.pos)) shots.push({ pos: v1(b.pos), dir: v3(b.dir) }); }
    const air = airAt(this.sky, k.pos);
    const s = { t: r1(this.t), me: { pos: v1(k.pos), vel: v1(k.vel), dir: v3(k.dir), speed: r1(k.speed), hull: k.hull, stalled: k.stalled, loaded: k.load <= 0, lift: r1(air[1]) }, seen, heard, shots, hits: k.hits || [], said: k.side === 'foe' || k === this.wing ? this.says.filter(q => q.id !== k.id && q.side === k.side).map(({ id, text }) => ({ id, text })) : [] };
    k.hits = [];
    return s;
  }
  command(k, c) {
    const v = x => Array.isArray(x) && x.length === 3 && x.every(Number.isFinite) && len(x) > 1e-6 ? unit(x) : null;
    if (c.steer !== undefined) k.steer = v(c.steer) || k.steer;
    k.aim = v(c.aim); k.fire = c.fire === true; k.warn = c.warn === true; k.brake = clamp(+c.brake || 0, 0, 1);
    return typeof c.say === 'string' ? c.say.slice(0, 120) : '';
  }
  think() {
    const says = [];
    for (const k of this.kites) if (!k.gone) {
      if (k === this.player) { this.command(k, this.pilot.think(this.senses(k))); continue; }
      if (!k.mind) continue;
      this.thinks++;
      try { const c = k.mind(this.senses(k)); if (c) { const text = this.command(k, c); if (text) says.push({ id: k.id, side: k.side, text }); } }
      catch (e) { if (++k.errors === 1) this.note('error', { who: k.id, what: String(e && e.message || e) }); if (k.errors >= 20) k.mind = null; }
    }
    this.says = says;
  }
  hurt(k, n, how, by) {
    k.hull -= n;
    if (k.hull <= 0 && !k.gone) { k.gone = 'down'; k.warn = false; this.note('down', { who: k.id, how, by }); }
  }
  move(k, dt) {
    if (k === this.barge) return this.sail(k, dt);
    const sky = this.sky, v = k.speed;
    if (!k.stalled && v < R.stall) { k.stalled = true; this.note('stall', { who: k.id }); }
    if (k.stalled && v > R.unstall) k.stalled = false;
    // Heading and pitch each go the short way to where the pilot steers, together no faster than the kite can turn.
    const want = k.stalled ? [k.dir[0], -9, k.dir[2]] : k.steer, best = k.stalled ? 0.9 : Math.min(1.3 * v / 30, 40 / v);
    let yaw = Math.atan2(k.dir[0], k.dir[2]), pitch = Math.asin(clamp(k.dir[1], -1, 1)); const flat = Math.max(0.15, Math.cos(pitch));
    let dy = Math.hypot(want[0], want[2]) < 0.02 ? 0 : Math.atan2(want[0], want[2]) - yaw; dy = Math.atan2(Math.sin(dy), Math.cos(dy)) * flat;
    const dp = clamp(Math.atan2(want[1], Math.hypot(want[0], want[2])), -1.4, 1.4) - pitch, off = Math.hypot(dy, dp) + 1e-9, rateTo = Math.min(best, off / 0.25), e = Math.min(1, dt / 0.2);
    k.turn = [k.turn[0] + (dy / off * rateTo - k.turn[0]) * e, k.turn[1] + (dp / off * rateTo - k.turn[1]) * e];
    const rate = Math.hypot(k.turn[0], k.turn[1]); yaw += k.turn[0] / flat * dt; pitch = clamp(pitch + k.turn[1] * dt, -1.45, 1.45);
    k.dir = [Math.sin(yaw) * Math.cos(pitch), Math.sin(pitch), Math.cos(yaw) * Math.cos(pitch)];
    k.speed = Math.max(4, v + dt * ((k.stalled ? 0 : R.thrust) - (R.drag * (1 + 3 * k.brake)) * v * v - R.gravity * k.dir[1] - 2.6 * (rate / 1.3) ** 2 * (v / 30)));
    const air = airAt(sky, k.pos), last = k.vel;
    k.vel = [k.dir[0] * k.speed + air[0], k.dir[1] * k.speed + air[1], k.dir[2] * k.speed + air[2]];
    if (k.stalled) k.vel[1] -= 8;
    if (k.pos[1] > R.ceiling && k.vel[1] > 0) k.vel[1] = 0;
    k.gain = sub(k.vel, last); k.pos = add(k.pos, k.vel, dt); k.load -= dt;
    if (k.pos[1] < 0) { k.hull = 0; k.gone = 'down'; k.warn = false; this.note('sea', { who: k.id }); this.note('down', { who: k.id, how: 'sea' }); return; }
    for (const o of sky.islands) if (rockAt(o, k.pos) < 1) {
      const n = unit([(k.pos[0] - o.x) / o.rx ** 2, (k.pos[1] - o.y) / o.ry ** 2, (k.pos[2] - o.z) / o.rz ** 2]);
      const q = 1.03 / rockAt(o, k.pos); k.pos = [o.x + (k.pos[0] - o.x) * q, o.y + (k.pos[1] - o.y) * q, o.z + (k.pos[2] - o.z) * q];
      const into = dot(k.dir, n); if (into < 0) k.dir = unit(add(k.dir, n, 0.3 - into)); k.turn = [0, 0]; k.speed = Math.max(R.stall + 2, k.speed * 0.6);
      if (this.t - k.rocked > 2) { k.rocked = this.t; this.note('rock', { who: k.id }); this.hurt(k, 3, 'rock'); }
    }
    if (Math.hypot(k.pos[0], k.pos[2]) > R.radius && !k.gone && k !== this.player) { k.gone = 'left'; k.warn = false; this.note('left', { who: k.id }); }
  }
  shoot(k) {
    let d = k.dir;
    if (k.aim) { const a = angle(k.dir, k.aim), m = R.swivel * DEG; d = a <= m ? k.aim : unit(add(mul(k.dir, Math.sin(a - m)), k.aim, Math.sin(m))); }
    k.load = R.reload;
    // Whom was it meant for? The enemy nearest to the line, allowing for its flight.
    let to = null, off = 12 * DEG, range = 0;
    for (const o of this.kites) if (o.side !== k.side && !o.gone) { const l = len(sub(o.pos, k.pos)), a = angle(d, unit(sub(add(o.pos, o.vel, l / R.boltSpeed), k.pos))); if (l < 300 && a < off) { off = a; to = o; range = l; } }
    const n = this.r.normal, side = unit(cross(d, [0.01, 1, 0])), up = cross(side, d), s = R.spread * DEG;
    const dir = unit(add(add(d, side, n() * s), up, n() * s));
    const shot = { who: k.id, at: to ? to.id : '', range: r1(range) };
    if (to === this.player) {
      shot.broke = this.pilot.breaking();
      const rel = unit(sub(k.pos, to.pos));
      const since = this.t - k.heardFrom; shot.foretold = k.heardFrom >= 0 && since >= 0.7 && since <= 6; // a warning that never stops is none
      shot.from = angle(to.dir, rel) / DEG | 0; shot.rise = Math.asin(rel[1]) / DEG | 0; shot.above = r1(k.pos[1] - to.pos[1]);
    }
    const entry = this.note('shot', shot);
    this.bolts.push({ by: k.id, side: k.side, pos: k.pos, dir, life: R.boltLife, force: k.force, shot: entry, to, start: k.pos });
    if (to) entry.miss = 99; // becomes how close the bolt came, in metres
  }
  step() {
    const dt = R.step;
    for (const k of this.foes) if (k.gone === 'waiting' && (this.t >= k.joins || this.foes.every(o => o.gone))) this.join(k);
    if (this.tick % 2 === 0) this.think();
    // Warnings the player can see or hear, and since when.
    for (const k of this.foes) if (!k.gone) {
      const w = k.warn, near = len(sub(k.pos, this.player.pos));
      if (w && k.warnFrom < 0) { k.warnFrom = this.t; this.note('warn', { who: k.id, on: true, range: r1(near) }); }
      if (!w && k.warnFrom >= 0) { k.warnFrom = -1; this.note('warn', { who: k.id, on: false }); }
      const heard = w && (near < R.whistle || (facing(this.player.pos, this.player.dir, k.pos) && !hiddenBy(this.sky, this.player.pos, k.pos)));
      if (heard) { k.warnLast = this.t; if (k.heardFrom < 0) k.heardFrom = this.t; } else if (this.t - k.warnLast > 0.4) k.heardFrom = -1;
    }
    for (const k of this.kites) if (!k.gone) { this.move(k, dt); if (!k.gone && k.fire && k.load <= 0 && !k.stalled) this.shoot(k); }
    for (const b of this.bolts) {
      const p = b.pos, q = add(p, b.dir, R.boltSpeed * dt); b.life -= dt;
      if (b.to) { const v = sub(b.to.pos, p), m = len(sub(v, mul(b.dir, clamp(dot(v, b.dir), 0, R.boltSpeed * dt)))); if (m < b.shot.miss) b.shot.miss = r1(m); }
      for (const o of this.kites) if (!o.gone && o.id !== b.by) {
        const rel = sub(o.pos, p), k = clamp(dot(rel, b.dir), 0, R.boltSpeed * dt);
        if (len(sub(rel, mul(b.dir, k))) < (o === this.barge ? BARGE_RADIUS : b.by === 'player' ? R.helpedRadius : R.hitRadius)) {
          b.life = 0;
          this.note('hit', { who: b.by, at: o.id, foretold: b.shot.foretold && b.shot.at === o.id, range: r1(len(sub(o.pos, b.start))), cost: b.force });
          (o.hits ||= []).push({ dir: v3(b.dir) });
          this.hurt(o, b.force, 'bolt', b.by); break;
        }
      }
      if (b.life > 0) for (const o of this.sky.islands) if (rockAt(o, q) < 1) b.life = 0;
      b.pos = q;
    }
    this.bolts = this.bolts.filter(b => b.life > 0);
    for (let i = 0; i < this.kites.length; i++) for (let j = i + 1; j < this.kites.length; j++) {
      const a = this.kites[i], b = this.kites[j]; if (a.gone || b.gone || this.t - a.bumped < 2 || this.t - b.bumped < 2) continue;
      const v = sub(b.pos, a.pos); if (len(v) > 5) continue;
      a.bumped = b.bumped = this.t; this.note('bump', { who: a.id, with: b.id });
      const n = unit(v); a.pos = add(a.pos, n, -3); b.pos = add(b.pos, n, 3); this.hurt(a, 1, 'bump', b.id); this.hurt(b, 1, 'bump', a.id);
    }
    if (this.tick % 4 === 0) this.watch();
    this.t += dt; this.tick++;
    if (this.player.gone) this.over = 'lost'; else if (this.barge?.gone || this.foes.every(k => k.gone && k.gone !== 'waiting')) this.over = 'won'; else if (this.t >= R.flight) this.over = 'time';
    if (this.over) this.note('end', { how: this.over, hull: Math.max(0, this.player.hull), foes: this.foes.map(k => k.gone === 'left' ? 'left' : Math.max(0, k.hull)) });
    return !this.over;
  }
  // Five times a second: where everyone is, for whoever studies the log.
  watch() {
    const p = this.player, row = {};
    for (const k of this.kites) if (!k.gone) {
      row[k.id] = { pos: v1(k.pos), dir: v3(k.dir), speed: r1(k.speed), warn: k.warn, hull: k.hull };
      if (k !== p) { const h = hiddenBy(this.sky, p.pos, k.pos); row[k.id].hidden = h; row[k.id].seen = !h && facing(p.pos, p.dir, k.pos); }
    }
    this.note('at', { kites: row });
  }
  run() { while (this.step()); return { setup: { ...this.setup, source: undefined }, how: this.over, time: r1(this.t), hull: Math.max(0, this.player.hull), thinks: this.thinks, log: this.log }; }
}
