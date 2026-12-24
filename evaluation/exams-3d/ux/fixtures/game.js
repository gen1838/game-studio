// Kitewake: the flight logic. It knows nothing about the screen.
// Fixed steps, seeded, no clocks of its own. See API.md for the parts an interface uses.

const G = 9.8;
export const ACTIONS = ['fire', 'line', 'spill', 'pause'];
export const SETTINGS = {
  textSize: [1, 1.5, 2],
  captions: ['off', 'speech', 'all'],
  motion: ['full', 'reduced'],
  hold: ['hold', 'toggle'],
  hand: ['right', 'left'],
};
const DEFAULTS = { textSize: 1, captions: 'all', motion: 'full', hold: 'hold', hand: 'right' };
const KEYS = { fire: 'Space', line: 'KeyE', spill: 'ShiftLeft', pause: 'Escape' };
const PAD = { fire: 'RT', line: 'X', spill: 'LB', pause: 'Start' };
const PAD_CODES = ['A', 'B', 'X', 'Y', 'LB', 'RB', 'LT', 'RT', 'Back', 'Start', 'LS', 'RS', 'Up', 'Down', 'Left', 'Right', 'Guide'];

export function rng(seed) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}
const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
const len = (v) => Math.hypot(v[0], v[1], v[2]);
const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const forward = (yaw, pitch) => [-Math.sin(yaw) * Math.cos(pitch), Math.sin(pitch), -Math.cos(yaw) * Math.cos(pitch)];
const wrap = (a) => Math.atan2(Math.sin(a), Math.cos(a));

export function createGame(flight, { store = null } = {}) {
  const rand = rng(flight.seed);
  const settings = { ...DEFAULTS, ...(store?.load('settings') ?? {}) };
  const start = flight.me;
  const me = {
    pos: [...start.pos], yaw: start.yaw ?? 0, pitch: start.pitch ?? 0, roll: 0, vel: [0, 0, 0],
    speed: start.speed ?? 32, stallSpeed: 16, topSpeed: 62, stalled: false,
    height: 0, lowHeight: 60, air: 0,
    hurt: { left: 0, right: 0, tail: 0, ...(start.hurt ?? {}) },
    bolts: 6, boltsMax: 6,
    line: { state: 'ready', target: null },
    spilling: false,
  };
  const kites = flight.kites.map((k, i) => ({
    id: k.id ?? `k${i}`, name: k.name, side: k.side, sail: k.sail ?? i,
    pos: [...k.pos], yaw: k.yaw ?? 0, pitch: 0, roll: 0, vel: [0, 0, 0], speed: k.speed ?? 30,
    dist: 0, aim: 0, seen: true, lastSeen: { pos: [...k.pos], t: 0 },
    _mood: k.mood ?? 'lane', _wait: 1 + rand() * 2, _round: k.round ?? k.pos, _r: k.radius ?? 140,
  }));
  const state = {
    t: 0, paused: false, me, kites, bolts: [], captions: [], prompt: null,
    goal: flight.goal ? { ...flight.goal, dist: 0 } : null,
    lifts: flight.lifts.map((l) => ({ ...l })),
    sun: flight.sun,
  };
  let boltId = 0, capId = 0, wind = 0;

  // ---------------------------------------------------------------- input
  const held = { fire: false, line: false, spill: false };
  const raw = new Set();
  const stick = { x: 0, y: 0 };
  const navs = [], pads = [];
  let catcher = null;
  const input = {
    device: 'keys',
    bindings: { keys: { ...KEYS, ...(store?.load('keys') ?? {}) }, pad: { ...PAD, ...(store?.load('pad') ?? {}) } },
    held,
    steer(x, y) { stick.x = clamp(x, -1, 1); stick.y = clamp(y, -1, 1); },
    get stick() { return { ...stick }; },
    press(action) {
      if (action === 'pause') return game.pause(!state.paused);
      if (state.paused) return;
      if (settings.hold === 'toggle' && action !== 'line') held[action] = !held[action];
      else held[action] = true;
      if (action === 'line') throwLine();
    },
    release(action) {
      if (action in held && (settings.hold !== 'toggle' || action === 'line')) held[action] = false;
    },
    bind(device, action, code, { swap = false } = {}) {
      const b = input.bindings[device];
      const clash = ACTIONS.find((a) => a !== action && b[a] === code) ?? null;
      if (clash && !swap) return { ok: false, clash };
      if (clash) b[clash] = b[action];
      b[action] = code;
      store?.save(device, b);
      return { ok: true, clash };
    },
    capture(fn) { catcher = fn; },
    label: (device, action) => codeLabel(input.bindings[device][action]),
    onNav(fn) { navs.push(fn); },
    // Called by the host with each raw press and release.
    raw(device, code, down) {
      if (down) input.device = device;
      if (down && catcher) {
        const fn = catcher; catcher = null;
        const stop = code === 'Escape' || code === 'Start';
        fn(stop ? null : { device, code, label: codeLabel(code) });
        return;
      }
      if (down) raw.add(code); else raw.delete(code);
      const action = ACTIONS.find((a) => input.bindings[device][a] === code);
      if (state.paused) {
        if (!down) return;
        const nav = { ArrowUp: 'up', ArrowDown: 'down', ArrowLeft: 'left', ArrowRight: 'right', Enter: 'ok', Space: 'ok', Escape: 'back',
          Up: 'up', Down: 'down', Left: 'left', Right: 'right', A: 'ok', B: 'back', Start: 'back' }[code];
        if (nav) navs.forEach((f) => f(nav));
        return;
      }
      if (device === 'keys') keySteer();
      if (action) down ? input.press(action) : input.release(action);
    },
  };
  function keySteer() {
    const on = (...c) => c.some((k) => raw.has(k));
    stick.x = (on('ArrowRight', 'KeyD') ? 1 : 0) - (on('ArrowLeft', 'KeyA') ? 1 : 0);
    stick.y = (on('ArrowUp', 'KeyW') ? 1 : 0) - (on('ArrowDown', 'KeyS') ? 1 : 0);
  }

  // ---------------------------------------------------------------- flight
  function airAt(p) {
    let v = 0;
    for (const l of state.lifts) {
      const d = Math.hypot(p[0] - l.pos[0], p[2] - l.pos[2]) / l.radius;
      if (d < 1) v += l.strength * (1 - d * d);
    }
    for (const i of flight.islands) {
      const d = Math.hypot(p[0] - i.pos[0] - i.size * 0.9, p[2] - i.pos[2]) / (i.size * 1.1);
      if (d < 1 && Math.abs(p[1] - i.pos[1]) < i.size) v -= 7 * (1 - d * d);
    }
    return v;
  }
  function flyMe(dt) {
    const y = me.stalled ? -1 : stick.y;
    me.roll += (-stick.x * 0.95 - me.roll) * Math.min(1, dt * 3);
    me.yaw = wrap(me.yaw + me.roll * 0.85 * dt);
    me.pitch += (y * (y < 0 ? 0.95 : 0.6) - me.pitch) * Math.min(1, dt * 1.6);
    me.spilling = held.spill;
    const lift = 1 - 0.25 * (me.hurt.left + me.hurt.right);
    const push = 7.2 * lift, drag = me.speed * me.speed * (me.spilling ? 0.02 : 0.007);
    me.speed = clamp(me.speed + (push - drag - G * Math.sin(me.pitch)) * dt, 4, me.topSpeed);
    if (me.speed < me.stallSpeed) me.stalled = true;
    if (me.stalled && me.speed > me.stallSpeed * 1.4) me.stalled = false;
    me.air = airAt(me.pos);
    const f = forward(me.yaw, me.pitch);
    me.vel = [f[0] * me.speed, f[1] * me.speed + me.air - (me.stalled ? 9 : 0), f[2] * me.speed];
    for (let i = 0; i < 3; i++) me.pos[i] += me.vel[i] * dt;
    if (me.pos[1] < 12) { me.pos[1] = 12; me.pitch = 0.4; me.speed = Math.max(me.speed, 26); }
    me.height = me.pos[1];
    if (me.bolts < me.boltsMax && (wind += dt) > 1.8) { wind = 0; me.bolts++; }
  }
  let shotWait = 0;
  function shoot(dt) {
    shotWait -= dt;
    if (!held.fire || shotWait > 0 || me.bolts < 1) return;
    shotWait = 0.35; me.bolts--; wind = 0;
    addBolt('me', me.pos, forward(me.yaw, me.pitch));
  }
  function addBolt(from, pos, dir) {
    state.bolts.push({ id: `b${boltId++}`, from, pos: [...pos], vel: dir.map((d) => d * 150), life: 2.6, hitsIn: null });
  }
  function reachable() {
    const f = forward(me.yaw, me.pitch);
    let best = null;
    for (const k of kites) {
      if (!k.seen) continue;
      const d = sub(k.pos, me.pos), r = len(d);
      if (r < 110 && dot(d, f) / r > 0.88 && (!best || r < best.r)) best = { r, k };
    }
    return best?.k ?? null;
  }
  let lineTime = 0;
  function throwLine() {
    if (me.line.state !== 'ready') return;
    const k = reachable();
    me.line = { state: k ? 'out' : 'winding', target: k?.id ?? null };
    lineTime = k ? 3 : 1.5;
  }
  function flyKite(k, dt) {
    let want = k.yaw, climb = 0;
    if (k._mood === 'hunt') {
      const lead = sub(me.pos, k.pos), r = len(lead);
      want = Math.atan2(-lead[0], -lead[2]);
      if (r < 45) want += 1.4;
      climb = clamp(lead[1] / Math.max(r, 1), -0.7, 0.6);
      k.speed += ((r > 160 ? me.speed + 9 : me.speed - 2) - k.speed) * dt;
    } else if (k._mood === 'circle') {
      const o = sub(k.pos, k._round), r = Math.hypot(o[0], o[2]);
      want = Math.atan2(-o[2], o[0]) + (r > k._r ? 0.5 : -0.3);
      climb = clamp((k._round[1] - k.pos[1]) / 60, -0.4, 0.4);
    }
    const turn = clamp(wrap(want - k.yaw), -0.8, 0.8);
    k.yaw = wrap(k.yaw + turn * dt * 1.1);
    k.roll += (turn - k.roll) * dt * 3;
    k.pitch += (climb - k.pitch) * dt * 2;
    const f = forward(k.yaw, k.pitch);
    k.vel = f.map((c) => c * k.speed);
    for (let i = 0; i < 3; i++) k.pos[i] += k.vel[i] * dt;
    const d = sub(me.pos, k.pos);
    k.dist = len(d);
    k.seen = !flight.clouds.some((c) => len(sub(k.pos, c.pos)) < c.size * 0.9);
    if (k.seen) k.lastSeen = { pos: [...k.pos], t: state.t };
    const on = k.side === 'foe' && k.seen && k.dist < 280 && dot(d, f) / k.dist > 0.95;
    k.aim = clamp(k.aim + (on ? dt / 1.6 : -dt / 0.6), 0, 1);
    k._wait -= dt;
    if (k.aim >= 0.95 && k._wait < 0) {
      k._wait = 1.8 + rand();
      const lead = k.dist / 150, miss = () => (rand() - 0.5) * 9;
      const at = me.pos.map((p, i) => p + me.vel[i] * lead + miss());
      const to = sub(at, k.pos), r = len(to);
      addBolt(k.id, k.pos, to.map((c) => c / r));
      sound('bolt loosed', k.pos);
    }
  }
  function flyBolts(dt) {
    for (const b of state.bolts) {
      for (let i = 0; i < 3; i++) b.pos[i] += b.vel[i] * dt;
      b.life -= dt;
      if (b.from === 'me') {
        const k = kites.find((o) => len(sub(o.pos, b.pos)) < 6);
        if (k) { b.life = 0; k.aim = 0; k._wait = 4; }
        continue;
      }
      const rel = sub(b.pos, me.pos), v = sub(b.vel, me.vel);
      const when = -dot(rel, v) / dot(v, v);
      const miss = len(rel.map((r, i) => r + v[i] * when));
      b.hitsIn = when > 0 && miss < 5 ? when : null;
      if (len(rel) < 5) {
        b.life = 0;
        const part = ['left', 'right', 'tail'][Math.floor(rand() * 3)];
        me.hurt[part] = Math.min(1, me.hurt[part] + 0.34);
        sound(part === 'tail' ? 'tail cloth tears' : `${part} wing tears`, null);
      }
    }
    state.bolts = state.bolts.filter((b) => b.life > 0);
  }

  // ---------------------------------------------------------------- words
  function sound(text, pos) {
    if (state.captions.filter((c) => c.kind === 'sound').length > 1) return;
    state.captions.push({ id: `c${capId++}`, kind: 'sound', who: null, text, pos: pos ? [...pos] : null, until: state.t + 1.8 });
  }
  function words() {
    state.captions = state.captions.filter((c) => c.until > state.t);
    for (const s of flight.says) {
      if (s.done || s.t > state.t) continue;
      s.done = true;
      const k = kites.find((o) => o.id === s.from);
      state.captions = state.captions.filter((c) => c.kind !== (s.kind ?? 'speech'));
      state.captions.push({ id: `c${capId++}`, kind: s.kind ?? 'speech', who: k?.name ?? s.who ?? null, text: s.text, pos: k ? [...k.pos] : null, until: s.t + (s.long ?? 4) });
    }
    const target = me.line.state === 'ready' ? reachable() : null;
    me.line.target = me.line.state === 'out' ? me.line.target : target?.id ?? null;
    const set = flight.prompts?.find((p) => p.t <= state.t && p.until > state.t);
    state.prompt = set ? { action: set.action, text: set.text } : target ? { action: 'line', text: `Throw a line to ${target.name}` } : null;
  }

  flight.says = flight.says.map((s) => ({ ...s, done: false }));
  const game = {
    state, settings, input, flight,
    set(name, value) {
      if (!SETTINGS[name]?.includes(value)) throw new Error(`no such setting: ${name} = ${value}`);
      settings[name] = value;
      store?.save('settings', settings);
    },
    pause(on) {
      state.paused = on;
      held.fire = held.line = held.spill = false;
      stick.x = stick.y = 0; raw.clear();
    },
    step(dt) {
      if (state.paused) return;
      state.t += dt;
      flyMe(dt); shoot(dt);
      for (const k of kites) flyKite(k, dt);
      flyBolts(dt);
      if (me.line.state !== 'ready' && (lineTime -= dt) < 0) {
        me.line = me.line.state === 'out' ? { state: 'winding', target: null } : { state: 'ready', target: null };
        lineTime = 1.5;
      }
      if (state.goal) {
        const k = kites.find((o) => o.id === state.goal.kite);
        if (k) state.goal.pos = [...k.pos];
        state.goal.dist = len(sub(state.goal.pos, me.pos));
      }
      words();
    },
  };
  game.step(1e-6);
  return game;
}

export function codeLabel(code) {
  const named = { Space: 'Space', ShiftLeft: 'Left Shift', ShiftRight: 'Right Shift', ControlLeft: 'Left Ctrl', Escape: 'Esc', Enter: 'Enter',
    ArrowUp: 'Up', ArrowDown: 'Down', ArrowLeft: 'Left', ArrowRight: 'Right', Tab: 'Tab', Backspace: 'Backspace' };
  return named[code] ?? code.replace(/^Key|^Digit/, '');
}
export { PAD_CODES };
