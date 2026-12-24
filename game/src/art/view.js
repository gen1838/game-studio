// Draws the room. Reads simulation state and events, and never changes either.
const BODY = [
  '..######..',
  '.########.',
  '##########',
  '#####..###',
  '#####..###',
  '##########',
  '##########',
  '.########.',
];
const scatter = (i) => { const v = Math.sin(i * 12.9898) * 43758.5453; return v - Math.floor(v); };
const LIME = '#d3f85f';
const SPENT = '#9db4ff';

export function createView(canvas, rules) {
  const g = canvas.getContext('2d');
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  let W = 0, H = 0, U = 40, camX = 0, ground = 0;
  let trail = [], dust = [], readyPulse = 0;

  function resize() {
    const box = canvas.getBoundingClientRect();
    const ratio = Math.min(devicePixelRatio || 1, 2);
    W = box.width; H = box.height;
    canvas.width = Math.round(W * ratio); canvas.height = Math.round(H * ratio);
    g.setTransform(ratio, 0, 0, ratio, 0, 0);
    U = Math.max(Math.min(W / 20, H / 8), 30);
    ground = Math.round(H * 0.66);
  }

  const sx = (x) => (x - camX) * U;
  const sy = (y) => ground - y * U;

  function onEvent(e) {
    if (e.type === 'run_started') { trail = []; dust = []; readyPulse = 0; }
    if (e.type === 'dash_ready') readyPulse = 1;
    if (calm.matches) return;
    if (e.type === 'dash_started' || e.type === 'landed') {
      for (let i = 0; i < 7; i++) dust.push({ x: e.x, y: 0.05, vx: (i - 3) * 0.5 - (e.dir ?? 0) * 2, vy: 0.6 + (i % 3) * 0.5, life: 1 });
    }
  }

  function sky(t) {
    const grad = g.createLinearGradient(0, 0, 0, H);
    grad.addColorStop(0, '#0b1530'); grad.addColorStop(0.62, '#1d3173'); grad.addColorStop(1, '#0b1530');
    g.fillStyle = grad; g.fillRect(0, 0, W, H);
    const r = Math.min(W, H) * 0.17;
    const mx = W * 0.7 - camX * U * 0.05, my = H * 0.27;
    g.fillStyle = '#31489a'; g.beginPath(); g.arc(mx, my, r * 1.35, 0, 7); g.fill();
    g.fillStyle = '#c9d5ff'; g.beginPath(); g.arc(mx, my, r, 0, 7); g.fill();
    g.fillStyle = '#a9baf5';
    for (const [dx, dy, s] of [[-0.35, -0.2, 0.2], [0.3, 0.32, 0.26], [0.12, -0.5, 0.12]]) {
      g.beginPath(); g.arc(mx + dx * r, my + dy * r, s * r, 0, 7); g.fill();
    }
    for (let i = 0; i < 46; i++) {
      const x = scatter(i) * W, y = scatter(i + 99) * H * 0.55;
      if (Math.hypot(x - mx, y - my) < r * 1.5) continue;
      g.fillStyle = i % 5 ? '#6f86cf' : '#e7edff';
      const size = i % 5 ? 2 : 3;
      g.fillRect(x, y, size, size);
    }
    for (const [depth, color, base, step] of [[0.12, '#24397f', 0.42, 1.9], [0.3, '#182a62', 0.26, 2.6]]) {
      g.fillStyle = color;
      for (let i = -2; i < 22; i++) {
        const h = (1.1 + ((i * 7 + 21) % 5) * 0.42) * U * (1 + base);
        g.fillRect(i * step * U - camX * U * depth, ground - h * 0.8, step * U * 0.78, H);
      }
    }
    // Everything below the ledge line falls into darkness, so a gap never looks like ground.
    const pit = g.createLinearGradient(0, ground - U * 0.5, 0, ground + U * 0.7);
    pit.addColorStop(0, '#070d2000'); pit.addColorStop(1, '#070d20');
    g.fillStyle = pit; g.fillRect(0, ground - U * 0.5, W, H);
  }

  function solids() {
    for (const s of rules.room.solids) {
      const x = sx(s.x), w = s.w * U;
      if (s.y >= 0) {
        g.fillStyle = '#2445b8'; g.fillRect(x, sy(s.h), w, s.h * U);
        g.fillStyle = '#4c6fe6'; g.fillRect(s.x === 0 ? x + w - 4 : x, sy(s.h), 4, s.h * U);
        continue;
      }
      const y = sy(0), depth = H - y;
      const face = g.createLinearGradient(0, y, 0, H);
      face.addColorStop(0, '#2c50d4'); face.addColorStop(1, '#122158');
      g.fillStyle = face; g.fillRect(x, y, w, depth);
      g.fillStyle = '#1e3a9f';
      for (let row = 0; row * 0.7 * U < depth; row++) {
        for (let c = 0; c + 0.8 < s.w; c++) if ((c * 3 + row * 5) % 4 === 0) g.fillRect(x + (c + 0.12) * U, y + (0.4 + row * 0.7) * U, U * 0.62, U * 0.3);
      }
      g.fillStyle = '#93abff'; g.fillRect(x, y, w, Math.max(4, U * 0.12));
      g.fillStyle = '#e7edff'; g.fillRect(x, y, U * 0.16, Math.max(4, U * 0.12)); g.fillRect(x + w - U * 0.16, y, U * 0.16, Math.max(4, U * 0.12));
    }
  }

  function door(cleared) {
    const x = sx(rules.room.door_x), w = U * 1.05, h = U * 1.7, y = sy(0);
    g.fillStyle = '#ffffff14'; g.beginPath(); g.arc(x, y - h * 0.5, U * 1.5, 0, 7); g.fill();
    g.fillStyle = '#f4f7ff'; g.fillRect(x - w / 2 - 4, y - h - 4, w + 8, h + 4);
    g.fillStyle = cleared ? LIME : '#0f1d3a'; g.fillRect(x - w / 2, y - h, w, h);
    g.fillStyle = cleared ? '#0f1d3a' : LIME;
    g.beginPath(); g.moveTo(x - w * 0.18, y - h * 0.72); g.lineTo(x + w * 0.26, y - h * 0.5); g.lineTo(x - w * 0.18, y - h * 0.28); g.fill();
  }

  // Ready: lime, ears up. Spent: pale blue, ears down. Shape and colour both change.
  function creature(px, py, dir, ready, t, moving, stretch, alpha = 1) {
    const w = rules.player.width * U * stretch, h = rules.player.height * U * 0.8 / Math.sqrt(stretch);
    const cell = w / 10, row = h / BODY.length, legs = rules.player.height * U * 0.2;
    const left = sx(px) - w / 2, top = sy(py) - h - legs * 0.9;
    g.globalAlpha = alpha;
    g.fillStyle = ready ? LIME : SPENT;
    BODY.forEach((line, r) => {
      for (let c = 0; c < 10; c++) if (line[dir > 0 ? c : 9 - c] === '#') {
        const x0 = Math.round(left + c * cell), y0 = Math.round(top + r * row);
        g.fillRect(x0, y0, Math.round(left + (c + 1) * cell) - x0, Math.round(top + (r + 1) * row) - y0);
      }
    });
    if (ready) { g.fillRect(left + cell, top - row * 2, cell * 2, row * 2.2); g.fillRect(left + cell * 7, top - row * 2, cell * 2, row * 2.2); }
    else { g.fillRect(left - cell, top + row, cell * 2, row * 1.5); g.fillRect(left + cell * 9, top + row, cell * 2, row * 1.5); }
    const swing = moving && !calm.matches ? Math.sin(t / 45) * legs * 0.45 : 0;
    g.fillRect(left + cell * 1.5, top + h - 1, cell * 2.4, legs * 0.95 - Math.max(0, swing));
    g.fillRect(left + cell * 6.1, top + h - 1, cell * 2.4, legs * 0.95 - Math.max(0, -swing));
    if (alpha === 1) {
      const blink = t % 3400 < 110;
      const eye = left + (dir > 0 ? 5 : 3) * cell;
      g.fillStyle = '#0b1530'; g.fillRect(eye, top + row * (blink ? 4 : 3), cell * 2, row * (blink ? 0.6 : 2));
    }
    g.globalAlpha = 1;
  }

  function draw(sim, t, dt) {
    const p = sim.player, dashing = sim.dash.activeTicks > 0;
    const view = W / U;
    const want = Math.max(0, Math.min(20 - view, p.x - view * 0.42));
    camX = view >= 20 ? (20 - view) / 2 : sim.tick < 2 || calm.matches ? want : camX + (want - camX) * Math.min(1, dt * 9);
    sky(t); solids(); door(sim.phase === 'cleared');
    if (dashing && !calm.matches) trail.push({ x: p.x, y: p.y, life: 1 });
    // The trail stays behind the player, so it never covers the landing edge ahead.
    for (const s of trail) { s.life -= dt * 5; if (s.life > 0) creature(s.x, s.y, sim.dash.dir, false, t, false, 1.1, s.life * 0.22); }
    trail = trail.filter((s) => s.life > 0);
    g.fillStyle = '#dfe6ff';
    for (const d of dust) { d.life -= dt * 3; d.x += d.vx * dt; d.y += d.vy * dt; if (d.life > 0) g.fillRect(sx(d.x), sy(d.y), U * 0.1 * d.life + 1, U * 0.1 * d.life + 1); }
    dust = dust.filter((d) => d.life > 0);
    if (readyPulse > 0) {
      readyPulse -= dt * 2.6;
      g.strokeStyle = LIME; g.lineWidth = 3; g.globalAlpha = Math.max(0, readyPulse);
      const r = U * (calm.matches ? 0.95 : 0.7 + (1 - readyPulse) * 0.7);
      g.beginPath(); g.arc(sx(p.x), sy(p.y + 0.5), r, 0, 7); g.stroke(); g.globalAlpha = 1;
    }
    creature(p.x, p.y, p.dir, sim.ready(), t, p.moving && !dashing && sim.phase === 'playing', dashing && !calm.matches ? 1.3 : 1);
  }

  resize();
  new ResizeObserver(resize).observe(canvas);
  return { draw, onEvent };
}
