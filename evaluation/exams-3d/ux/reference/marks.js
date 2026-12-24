// Marks for things in the world: over a kite in view, or on a ring round the middle for what is out of view.
import { svg } from './ui.js';

const INK = '#1b1512', CREAM = '#fff6e0', RED = '#b3151b', GOLD = '#ffc23c', BLUE = '#1c5f93';

export function createMarks({ hud, game, view, ...rest }) {
  const ctx = { hud, game, view, ...rest };
  const layer = svg('svg', { class: 'marks' }, hud), pool = new Map();
  const get = (key) => {
    if (!pool.has(key)) { const g = svg('g', {}, layer); pool.set(key, { g, shape: '' }); }
    const m = pool.get(key); m.used = true; return m;
  };
  const draw = (m, shape, html) => { if (m.shape !== shape) { m.shape = shape; m.g.innerHTML = html; } };

  function locate(pos) {
    const m = view.camera.matrixWorldInverse.elements, p = view.camera.projectionMatrix.elements;
    const [x, y, z] = [0, 1, 2].map((i) => m[i] * pos[0] + m[4 + i] * pos[1] + m[8 + i] * pos[2] + m[12 + i]);
    const W = view.width, H = view.height, d = Math.max(-z, 0.01);
    const sx = W / 2 + (p[0] * x / d) * W / 2, sy = H / 2 - (p[5] * y / d) * H / 2;
    const pad = 14, inView = z < -1 && sx > view.safe.left + pad && sx < W - view.safe.right - pad && sy > pad && sy < H - pad;
    const n = Math.hypot(x, y) || 1e-6;
    return { inView, off: Math.PI - Math.atan2(n, z), x: sx, y: sy, dx: x / n, dy: -y / n, r: (5 * p[5] / d) * H / 2 };
  }
  const sides = new Map();
  /** The way to turn for a thing out of view. Dead behind, either way will do, so the last one stands. */
  function way(key, l) {
    const old = sides.get(key);
    if (old && l.off > 2.9 && Math.hypot(old.dx - l.dx, old.dy - l.dy) > 0.5) return { ...l, dx: old.dx, dy: old.dy };
    sides.set(key, { dx: l.dx, dy: l.dy });
    return l;
  }
  function ring(l, out = 1) {
    const phone = view.height < 480, rx = view.height * (phone ? 0.5 : 0.43) * out, ry = view.height * (phone ? 0.33 : 0.37) * out;
    const k = 1 / Math.hypot(l.dx / rx, l.dy / ry), top = phone ? 26 : 50;
    return { x: view.width / 2 + l.dx * k, y: Math.max(top, view.height / 2 + l.dy * k), a: Math.atan2(l.dy, l.dx) * 180 / Math.PI };
  }
  const spear = (a, near) => {
    const s = 0.75 + 0.35 * near + 1.35 * a, fill = a > 0.75 ? RED : a > 0.2 ? '#7c1a1c' : INK;
    const bars = near > 0.6 ? 3 : near > 0.25 ? 2 : 1;
    return `<g transform="scale(${s.toFixed(2)})"><path d="M26 0L-16 -25L-7 0L-16 25Z" fill="${fill}" stroke="${CREAM}" stroke-width="${(2.6 + a).toFixed(1)}" stroke-linejoin="round"/></g>`
      + Array.from({ length: bars }, (_, i) => `<path d="M${-22 * s - 9 * i - 3} ${-9 - 3 * i}V${9 + 3 * i}" stroke="${INK}" stroke-width="7"/><path d="M${-22 * s - 9 * i - 3} ${-8 - 3 * i}V${8 + 3 * i}" stroke="${CREAM}" stroke-width="3.5"/>`).join('');
  };

  return {
    update() {
      const small = view.height < 480, u = small ? 0.78 : view.height / 720, { kites, bolts, goal, t } = game.state;
      for (const m of pool.values()) m.used = false;
      const edge = [];
      for (const k of kites) {
        const hidden = !k.seen;
        if (hidden && t - k.lastSeen.t > 4) continue;
        const l = locate(hidden ? k.lastSeen.pos : k.pos), m = get(k.id), isGoal = goal?.kite === k.id;
        const aim = hidden ? 0 : Math.round(k.aim * 8) / 8, near = hidden ? 0.2 : Math.round(Math.max(0, Math.min(1, (260 - k.dist) / 200)) * 5) / 5;
        if (l.inView) {
          sides.delete(k.id);
          const r = Math.round(Math.max(l.r / u, 14) + 8);
          m.g.setAttribute('transform', `translate(${l.x.toFixed(1)} ${l.y.toFixed(1)}) scale(${u})`);
          if (k.side === 'foe') {
            const s = 0.8 + 1.5 * aim, w = 13 * s, h = 15 * s, fill = aim > 0.75 ? RED : aim > 0.2 ? '#7c1a1c' : INK;
            draw(m, `foe${aim}${r}${hidden}`, `<path d="M${-w} ${-r - h}L${w} ${-r - h}L0 ${-r}Z" fill="${fill}" stroke="${CREAM}" stroke-width="${2.5 + aim * 1.5}" stroke-linejoin="round" opacity="${hidden ? 0.5 : 1}"/>`
              + (aim > 0.75 ? `<path d="M${-r - 4} ${-r * 0.1}A${r + 4} ${r + 4} 0 0 0 ${r + 4} ${-r * 0.1}" fill="none" stroke="${CREAM}" stroke-width="13"/><path d="M${-r - 4} ${-r * 0.1}A${r + 4} ${r + 4} 0 0 0 ${r + 4} ${-r * 0.1}" fill="none" stroke="${RED}" stroke-width="7"/>` : ''));
          } else if (k.side === 'friend') draw(m, `friend${r}${isGoal}`, `<circle cy="${-r - 9}" r="${isGoal ? 9 : 7}" fill="${CREAM}" stroke="${BLUE}" stroke-width="4"/>`);
          else draw(m, `trader${r}`, `<path d="M-6 ${-r - 6}h12" stroke="${INK}" stroke-width="5"/><path d="M-5 ${-r - 6}h10" stroke="${CREAM}" stroke-width="2"/>`);
        } else {
          if (k.side === 'trader' || (k.side === 'friend' && !isGoal)) { m.used = false; continue; }
          const p = ring(way(k.id, l));
          edge.push({ m, ...p, want: p.a, size: 0.6 + aim });
          if (k.side === 'friend') draw(m, 'edgefriend', `<circle r="8" fill="${CREAM}" stroke="${BLUE}" stroke-width="4"/><path d="M13 -6L22 0L13 6Z" fill="${BLUE}" stroke="${CREAM}" stroke-width="2"/>`);
          else draw(m, `edge${aim}${near}${hidden}`, spear(aim, near));
        }
      }
      for (const b of bolts) {
        if (b.hitsIn === null || b.from === 'me') continue;
        const l = locate(b.pos), m = get(b.id), p = l.inView ? { x: l.x, y: l.y, a: 0 } : ring(way(b.id, l), small ? 1.1 : 1.13);
        m.g.setAttribute('transform', `translate(${p.x} ${p.y}) rotate(${p.a}) scale(${u})`);
        draw(m, l.inView ? 'boltin' : 'bolt', l.inView ? `<circle r="26" fill="none" stroke="${INK}" stroke-width="16"/><circle r="26" fill="none" stroke="${GOLD}" stroke-width="7"/>`
          : `<path d="M-30 -74Q14 0 -30 74L-4 74Q44 0 -4 -74Z" fill="${INK}"/><path d="M-4 -74Q44 0 -4 74L10 74Q62 0 10 -74Z" fill="${GOLD}"/>`);
      }
      // Marks on the ring that would lie on each other slide apart.
      edge.sort((a, b) => a.a - b.a);
      for (let n = 0; n < 3; n++) for (let i = 1; i < edge.length; i++) {
        const gap = 11 * (edge[i].size + edge[i - 1].size) / 2 - (edge[i].a - edge[i - 1].a);
        if (gap > 0) { edge[i].a += gap / 2; edge[i - 1].a -= gap / 2; }
      }
      for (const e of edge) {
        const r = e.a * Math.PI / 180, p = ring({ dx: Math.cos(r), dy: Math.sin(r) });
        e.m.g.setAttribute('transform', `translate(${p.x.toFixed(1)} ${p.y.toFixed(1)}) rotate(${e.want.toFixed(1)}) scale(${u})`);
      }
      for (const [k, m] of pool) if (!m.used) { m.g.remove(); pool.delete(k); sides.delete(k); }
    },
  };
}
