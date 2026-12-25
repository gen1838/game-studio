// The effect stage of Hob Quarry. It draws one moment of the fight with your effect in it, at the game camera.
// Your file is ../effect.js. It is a plain script that sets
//   window.effect = {
//     ground(ctx, view, ms, o) {},   drawn on the floor, under the heroes and the Warden
//     air(ctx, view, ms, o) {},      drawn over everything
//     camera(ms, o) { return { x: 0, y: 0 } },   optional: moves the whole picture, in pixels
//   }
// ms is the time since the wind-up began. o = { x, y, rules, floor, reduced, seed }:
//   x, y      where the hammer lands, in metres (the middle of the circle that hurts)
//   rules     the contents of rules.json
//   floor     'salt' or 'coal'
//   reduced   true when the player has turned on reduced motion
//   seed      a whole number, different for each Warden
// The game calls you for any ms, in any order, and skips frames when it is busy.
(() => {
  const W = 1280, H = 720, PX = 56, PITCH = 52 * Math.PI / 180;
  const view = {
    width: W, height: H,
    pxPerMetre: PX,                  // along x
    groundScale: Math.sin(PITCH),    // a metre of depth on the floor is this much shorter on screen
    upScale: Math.cos(PITCH),        // and so is a metre of height
    // x to the right, y towards the camera, z up, all in metres
    toScreen: (x, y, z = 0) => [W / 2 + x * PX, H * 0.55 + y * PX * Math.sin(PITCH) - z * PX * Math.cos(PITCH)],
  };
  const canvas = document.getElementById('game'), ctx = canvas.getContext('2d', { willReadFrequently: true });
  const random = (n) => { n = Math.imul(n ^ (n >>> 15), 0x2c1b3c6d); n = Math.imul(n ^ (n >>> 12), 0x297a2d39); return ((n ^ (n >>> 15)) >>> 0) / 2 ** 32; };

  // ---- Floors
  const base = { salt: '#e9e2d0', coal: '#24262b' }, speck = { salt: ['#ded6c1', '#f1ebdc'], coal: ['#1f2125', '#2b2d33'] };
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

  // ---- Figures
  function hero(h) {
    const [x, y] = view.toScreen(h.x, h.y), [, top] = view.toScreen(h.x, h.y, 1.75), tall = y - top;
    if (!h.flat) { ctx.fillStyle = 'rgba(0,0,0,.3)'; ctx.beginPath(); ctx.ellipse(x, y, 17, 9, 0, 0, 7); ctx.fill(); }
    ctx.fillStyle = h.colour; ctx.strokeStyle = h.flat ? h.colour : '#101114'; ctx.lineWidth = 2;
    ctx.beginPath(); ctx.roundRect(x - 12, top + tall * 0.3, 24, tall * 0.68, 8); ctx.fill(); ctx.stroke();
    ctx.beginPath(); ctx.arc(x, top + 10, 10, 0, 7); ctx.fill(); ctx.stroke();
  }
  function warden(c, ms, r) {
    const t = ms / 1000 * r.ticks_per_second, s = r.hammer_slam, hit = s.hurts_from_tick;
    const [hx, hy] = view.toScreen(c.x, c.y), [bx, by] = view.toScreen(c.x, c.y - 2.6), [, bt] = view.toScreen(c.x, c.y - 2.6, 3.2);
    // The hammer goes up slowly, hangs, and comes down in the last two ticks.
    const up = t < hit - 2 ? 1 - (1 - Math.min(1, t / (hit - 4 > 0 ? hit - 4 : 1))) ** 2 : t < hit ? 1 - ((t - hit + 2) / 2) ** 2 : 0;
    ctx.strokeStyle = '#0c0d10'; ctx.lineWidth = 3; ctx.fillStyle = '#5b5a60';
    ctx.beginPath(); ctx.roundRect(bx - 46, bt, 92, by - bt, 26); ctx.fill(); ctx.stroke();
    ctx.fillStyle = '#b9b4a6'; ctx.fillRect(bx - 16, bt + 22, 10, 6); ctx.fillRect(bx + 6, bt + 22, 10, 6);
    const [, high] = view.toScreen(c.x, c.y - 1.4, 5), x = hx, y = hy - 22 + (high - hy) * up;
    ctx.lineWidth = 12; ctx.strokeStyle = '#3a3128'; ctx.beginPath(); ctx.moveTo(bx + 34, bt + 50); ctx.lineTo(x, y); ctx.stroke();
    ctx.lineWidth = 3; ctx.strokeStyle = '#0c0d10'; ctx.fillStyle = '#77757c'; ctx.beginPath(); ctx.roundRect(x - 34, y - 22, 68, 44, 8); ctx.fill(); ctx.stroke();
  }

  const Stage = window.Stage = {
    view, base, rules: null,
    heroes: [{ x: -2.1, y: 0.9, colour: '#4a7fd0' }, { x: 1.5, y: 1.9, colour: '#8a5bc4' }, { x: 4.3, y: 0.5, colour: '#3f9a6a' }, { x: -5.6, y: 2.4, colour: '#b04a72' }],
    one: [{ x: 0, y: 0.6, start: 0 }],
    three: [{ x: 0, y: 1.4, start: 0 }, { x: -7, y: -0.4, start: 250 }, { x: 7, y: -0.4, start: 500 }],
    ready: fetch('rules.json').then((r) => r.json()).then((r) => { Stage.rules = r; }),
    // Every option may be left out. Returns the cost of the effect in this frame.
    frame(ms, { floor = 'coal', reduced = false, casts = Stage.one, heroes = Stage.heroes, wardens = true, plain = false, ground = true, air = true, camera = true } = {}) {
      const fx = window.effect ?? {}, all = casts.map((c, i) => ({ c, t: ms - c.start, o: { x: c.x, y: c.y, rules: Stage.rules, floor, reduced, seed: i + 1 } })).filter((a) => a.t >= 0);
      cost = { draws: 0, pixels: 0, blurs: 0 };
      const run = (f) => { for (const a of all) { ctx.save(); on = true; try { f(a); } finally { on = false; ctx.restore(); } } };
      let sx = 0, sy = 0;
      if (camera && fx.camera) for (const a of all) { const s = fx.camera(a.t, a.o) ?? {}; sx += s.x || 0; sy += s.y || 0; }
      ctx.resetTransform(); ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over'; ctx.filter = 'none'; ctx.shadowBlur = 0;
      if (plain) { ctx.fillStyle = base[floor]; ctx.fillRect(0, 0, W, H); } else ctx.drawImage(floors[floor], sx - 40, sy - 40);
      ctx.translate(sx, sy);
      if (ground && fx.ground) run((a) => fx.ground(ctx, view, a.t, a.o));
      const figures = [...(wardens ? all.map((a) => ({ y: a.c.y - 2.6, draw: () => warden(a.c, a.t, Stage.rules) })) : []), ...heroes.map((h) => ({ y: h.y, draw: () => hero(h) }))];
      for (const f of figures.sort((a, b) => a.y - b.y)) { ctx.save(); f.draw(); ctx.restore(); }
      if (air && fx.air) run((a) => fx.air(ctx, view, a.t, a.o));
      ctx.resetTransform();
      return { draws: cost.draws, screens: cost.pixels / (W * H), blurs: cost.blurs, camera: [sx, sy] };
    },
  };
})();
