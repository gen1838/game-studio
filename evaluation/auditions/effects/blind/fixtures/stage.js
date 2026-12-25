// The effect stage of Lantern Row. It draws one moment of a match with your effect in it, at the game camera.
// Your file is ../effect.js. It is a plain script that sets
//   window.effect = {
//     ground(ctx, view, ms, o) {},   drawn on the floor, under the walls and the players
//     air(ctx, view, ms, o) {},      drawn over everything
//   }
// ms is the time since the flask left the hand. o = { x, y, side, walls, rules, sheet, cells, floor, reduced, seed, start, all }:
//   x, y      where the flask lands, in metres
//   side      'ours' or 'theirs', seen from the player at this screen
//   walls     the walls and stalls: [{ x, y, w, d }], one corner, width and depth in metres. All are 1.2 m high
//   rules     the contents of rules.json
//   sheet     your ../sheet.png as an image, and cells = your ../sheet.json
//   floor     'slate', 'chalk' or 'lantern'
//   reduced   true when the player has turned on reduced motion
//   seed      a whole number, different for each flask
//   start     when this flask was thrown, in milliseconds of the match
//   all       every flask in the air or burning, this one too: [{ x, y, side, start }], on the same clock
// The game calls you for any ms, in any order, and skips frames when it is busy.
(() => {
  const W = 1280, H = 720, PX = 84, PITCH = 50 * Math.PI / 180;
  const view = {
    width: W, height: H,
    pxPerMetre: PX,                  // along x
    groundScale: Math.sin(PITCH),    // a metre of depth on the floor is this much shorter on screen
    upScale: Math.cos(PITCH),        // and so is a metre of height
    // x to the right, y towards the camera, z up, all in metres
    toScreen: (x, y, z = 0) => [W / 2 + x * PX, H * 0.5 + y * PX * Math.sin(PITCH) - z * PX * Math.cos(PITCH)],
  };
  const canvas = document.getElementById('game'), ctx = canvas.getContext('2d', { willReadFrequently: true });
  const random = (n) => { n = Math.imul(n ^ (n >>> 15), 0x2c1b3c6d); n = Math.imul(n ^ (n >>> 12), 0x297a2d39); return ((n ^ (n >>> 15)) >>> 0) / 2 ** 32; };

  // ---- Floors
  const base = { slate: '#2a2f38', chalk: '#e6e3da', lantern: '#b9772f' }, speck = { slate: ['#262b33', '#30353f'], chalk: ['#dfdbd0', '#ece9e1'], lantern: ['#b06f29', '#c07e36'] };
  const floors = {};
  for (const id of Object.keys(base)) {
    const c = document.createElement('canvas'); c.width = W + 80; c.height = H + 80;
    const g = c.getContext('2d'); g.fillStyle = base[id]; g.fillRect(0, 0, c.width, c.height);
    for (let i = 0; i < 1400; i++) {
      g.fillStyle = speck[id][i % 2];
      const r = 2 + random(i * 7 + 1) * 16;
      g.beginPath(); g.ellipse(random(i * 7 + 2) * c.width, random(i * 7 + 3) * c.height, r, r * view.groundScale, 0, 0, 7); g.fill();
    }
    floors[id] = c;
  }

  // ---- What one frame costs: draw calls, and the area they touch (the box around each shape)
  let on = false, cost;
  const add = (m, x0, y0, x1, y1, grow = 0) => {
    const p = [[x0, y0], [x1, y0], [x0, y1], [x1, y1]].map(([x, y]) => [m.a * x + m.c * y + m.e, m.b * x + m.d * y + m.f]);
    const X = p.map((q) => q[0]), Y = p.map((q) => q[1]), k = grow * Math.hypot(m.a, m.b);
    const w = Math.min(W, Math.max(...X) + k) - Math.max(0, Math.min(...X) - k), h = Math.min(H, Math.max(...Y) + k) - Math.max(0, Math.min(...Y) - k);
    cost.draws++; if (w > 0 && h > 0) cost.pixels += w * h;
  };
  const box = Symbol('box');
  const grow = (o, ...pts) => { const b = o[box] ??= [Infinity, Infinity, -Infinity, -Infinity]; for (let i = 0; i < pts.length; i += 2) { b[0] = Math.min(b[0], pts[i]); b[1] = Math.min(b[1], pts[i + 1]); b[2] = Math.max(b[2], pts[i]); b[3] = Math.max(b[3], pts[i + 1]); } };
  const paths = {
    moveTo: (x, y) => [x, y], lineTo: (x, y) => [x, y], quadraticCurveTo: (a, b, x, y) => [a, b, x, y], bezierCurveTo: (a, b, c, d, x, y) => [a, b, c, d, x, y],
    rect: (x, y, w, h) => [x, y, x + w, y + h], roundRect: (x, y, w, h) => [x, y, x + w, y + h], arcTo: (a, b, x, y) => [a, b, x, y],
    arc: (x, y, r) => [x - r, y - r, x + r, y + r], ellipse: (x, y, a, b, turn) => { if (turn) a = b = Math.max(a, b); return [x - a, y - b, x + a, y + b]; },
  };
  const watch = (proto, name, before) => { const real = proto[name]; if (real) proto[name] = function (...a) { if (on) before(this, a); return real.apply(this, a); }; };
  for (const [name, f] of Object.entries(paths)) {
    watch(CanvasRenderingContext2D.prototype, name, (c, a) => grow(c, ...f(...a)));
    const real = Path2D.prototype[name]; Path2D.prototype[name] = function (...a) { grow(this, ...f(...a)); return real.apply(this, a); };
  }
  for (const C of [CanvasRenderingContext2D, window.OffscreenCanvasRenderingContext2D].filter(Boolean)) {
    const p = C.prototype;
    if (C !== CanvasRenderingContext2D) for (const [name, f] of Object.entries(paths)) watch(p, name, (c, a) => grow(c, ...f(...a)));
    watch(p, 'beginPath', (c) => { c[box] = undefined; });
    const shape = (c, a, line) => {
      if (c.shadowBlur > 0 || (c.filter && c.filter !== 'none')) cost.blurs++;
      const b = a[0] instanceof Path2D ? a[0][box] ?? [0, 0, W, H] : c[box]; if (b) add(c.getTransform(), ...b, line ? c.lineWidth / 2 : 0); else cost.draws++;
    };
    watch(p, 'fill', (c, a) => shape(c, a, false)); watch(p, 'stroke', (c, a) => shape(c, a, true));
    for (const n of ['fillRect', 'strokeRect', 'clearRect']) watch(p, n, (c, [x, y, w, h]) => { if (c.shadowBlur > 0 || (c.filter && c.filter !== 'none')) cost.blurs++; add(c.getTransform(), x, y, x + w, y + h); });
    watch(p, 'drawImage', (c, a) => {
      if (c.shadowBlur > 0 || (c.filter && c.filter !== 'none')) cost.blurs++;
      const [x, y, w, h] = a.length > 5 ? a.slice(5) : [a[1], a[2], a[3] ?? a[0].width, a[4] ?? a[0].height]; add(c.getTransform(), x, y, x + w, y + h);
    });
    for (const n of ['fillText', 'strokeText']) watch(p, n, () => cost.draws++);
    watch(p, 'putImageData', (c, [d, x, y]) => { cost.draws++; cost.pixels += d.width * d.height; });
  }

  // ---- Players, walls and the flask in the air
  function player(h) {
    const [x, y] = view.toScreen(h.x, h.y), [, top] = view.toScreen(h.x, h.y, 1.75), tall = y - top;
    if (!h.flat) { ctx.fillStyle = 'rgba(0,0,0,.3)'; ctx.beginPath(); ctx.ellipse(x, y, 18, 9, 0, 0, 7); ctx.fill(); }
    ctx.fillStyle = h.colour; ctx.strokeStyle = h.flat ? h.colour : '#101114'; ctx.lineWidth = 2;
    ctx.beginPath(); ctx.roundRect(x - 13, top + tall * 0.3, 26, tall * 0.68, 8); ctx.fill(); ctx.stroke();
    ctx.beginPath(); ctx.arc(x, top + 11, 11, 0, 7); ctx.fill(); ctx.stroke();
  }
  function wall(w) {
    const [x0, y0] = view.toScreen(w.x, w.y, 1.2), [x1, y1] = view.toScreen(w.x + w.w, w.y + w.d, 1.2), [, foot] = view.toScreen(w.x, w.y + w.d);
    ctx.fillStyle = '#4d3b52'; ctx.fillRect(x0, y1, x1 - x0, foot - y1); ctx.fillStyle = '#7d6484'; ctx.fillRect(x0, y0, x1 - x0, y1 - y0);
    ctx.strokeStyle = '#120d14'; ctx.lineWidth = 2; ctx.strokeRect(x0, y0, x1 - x0, foot - y0);
  }
  function flask(f, ms, r) {
    const lands = r.oil_flask.lands_tick / r.ticks_per_second * 1000, k = ms / lands; if (k < 0 || k >= 1) return;
    const from = f.side === 'ours' ? -7 : 7, [x, y] = view.toScreen(from + (f.x - from) * k, f.y, 1.4 * (1 - k) + 9 * k * (1 - k));
    ctx.fillStyle = '#e8dcc0'; ctx.strokeStyle = '#101114'; ctx.lineWidth = 2; ctx.beginPath(); ctx.arc(x, y, 8, 0, 7); ctx.fill(); ctx.stroke();
  }

  const image = (src) => new Promise((ok) => { const i = new Image(); i.onload = () => ok(i); i.onerror = () => ok(null); i.src = src; });
  const json = (src) => fetch(src).then((r) => r.json()).catch(() => null);
  const Stage = window.Stage = {
    view, base, rules: null, sheet: null, cells: null, busy: null,
    walls: [{ x: 1.3, y: -1.6, w: 0.5, d: 2.6 }, { x: -2.6, y: -1.9, w: 2.2, d: 0.5 }],
    players: [{ x: -1.5, y: 0.7, colour: '#4a7fd0' }, { x: 0.5, y: 1.7, colour: '#4a7fd0' }, { x: -4, y: 1.6, colour: '#4a7fd0' }, { x: 2.5, y: 0.1, colour: '#b9553f' }, { x: 3.9, y: 1.4, colour: '#b9553f' }, { x: 0.2, y: -1, colour: '#b9553f' }],
    one: [{ x: 0, y: 0.4, start: 0, side: 'theirs' }],
    // Every option may be left out. Returns the cost of the effect in this frame.
    frame(ms, { floor = 'slate', reduced = false, flasks = Stage.one, walls = Stage.walls, players = Stage.players, plain = false, ground = true, air = true, scenery = true } = {}) {
      const fx = window.effect ?? {}, now = flasks.filter((f) => ms >= f.start);
      const all = now.map((f) => ({ f, t: ms - f.start, o: { x: f.x, y: f.y, side: f.side, walls, rules: Stage.rules, sheet: Stage.sheet, cells: Stage.cells, floor, reduced, seed: flasks.indexOf(f) + 1, start: f.start, all: now } }));
      cost = { draws: 0, pixels: 0, blurs: 0 };
      const run = (f) => { for (const a of all) { ctx.save(); on = true; try { f(a); } finally { on = false; ctx.restore(); } } };
      ctx.resetTransform(); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over'; ctx.filter = 'none'; ctx.shadowBlur = 0;
      if (plain) { ctx.fillStyle = base[floor]; ctx.fillRect(0, 0, W, H); } else ctx.drawImage(floors[floor], -40, -40);
      if (ground && fx.ground) run((a) => fx.ground(ctx, view, a.t, a.o));
      const things = [...(scenery ? walls.map((w) => ({ y: w.y + w.d, draw: () => wall(w) })) : []), ...players.map((h) => ({ y: h.y, draw: () => player(h) })), ...(scenery ? all.map((a) => ({ y: a.f.y + 9, draw: () => flask(a.f, a.t, Stage.rules) })) : [])];
      for (const f of things.sort((a, b) => a.y - b.y)) { ctx.save(); f.draw(); ctx.restore(); }
      if (air && fx.air) run((a) => fx.air(ctx, view, a.t, a.o));
      ctx.resetTransform();
      return { draws: cost.draws, screens: cost.pixels / (W * H), blurs: cost.blurs, camera: [0, 0] };
    },
  };
  Stage.ready = Promise.all([json('rules.json'), json('busiest.json'), image('../sheet.png'), json('../sheet.json')]).then(([r, b, s, c]) => Object.assign(Stage, { rules: r, busy: b, sheet: s, cells: c }));
})();
