// Seeded random play with real key events, resizes, blurs and pauses. Checks rules that must always hold.
import { logger, start, evs, state, hud, out } from './v3_kit.mjs';
const log = logger('monkey');
const rng = (s) => () => { s |= 0; s = s + 0x6D2B79F5 | 0; let t = Math.imul(s ^ s >>> 15, 1 | s); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; };
async function run(seed) {
  const r = rng(seed); const { game, page } = await start();
  await page.evaluate(() => {
    window.__bad = []; const solids = [[0, 0.5, 0, 6], [0, 7, -6, 0], [9.4, 12.6, -6, 0], [15, 20, -6, 0], [19.5, 20, 0, 6]];
    let prev = null; const eps = 1e-6;
    const loop = () => {
      const s = __studio.state(); const p = s.player; const d = document.getElementById('dash');
      for (const [a, b, c, e] of solids) if (p.x + .4 > a + eps && p.x - .4 < b - eps && p.y + 1 > c + eps && p.y < e - eps) __bad.push(['inside solid', p.x, p.y]);
      if (prev && prev.phase === 'paused' && s.phase === 'paused' && prev.attempt === s.attempt && prev.tick !== s.tick) __bad.push(['tick moved while paused']);
      if (s.dash.ready !== (s.dash.cooldownTicks === 0)) __bad.push(['ready/cooldown disagree', s.dash]);
      prev = s; requestAnimationFrame(loop);
    };
    requestAnimationFrame(loop);
  });
  await page.keyboard.press('Enter');
  const keys = ['ArrowRight', 'ArrowRight', 'KeyD', 'ArrowLeft', 'KeyA', 'Space', 'Space', 'KeyX', 'ShiftLeft', 'Escape', 'KeyP', 'KeyR', 'Enter', 'Tab', 'ArrowDown'];
  const end = Date.now() + 32000; let n = 0; const down = new Set();
  while (Date.now() < end) {
    const v = r();
    if (v < 0.03) await page.setViewportSize({ width: 320 + Math.floor(r() * 1000), height: 240 + Math.floor(r() * 600) });
    else if (v < 0.05) await page.evaluate(() => window.dispatchEvent(new Event('blur')));
    else { const k = keys[Math.floor(r() * keys.length)]; if (down.has(k)) { await page.keyboard.up(k); down.delete(k); } else { await page.keyboard.down(k); down.add(k); } }
    if (r() < 0.5) await page.waitForTimeout(r() * 120); n++;
  }
  for (const k of down) await page.keyboard.up(k);
  const e = await evs(page); let bad = await page.evaluate(() => __bad.slice(0, 10)); const issues = [];
  let last = null, st = null; const count = {};
  for (const v of e) {
    count[v.type] = (count[v.type] ?? 0) + 1;
    if (v.type === 'run_started') { last = null; st = null; }
    if (v.type === 'dash_started') { if (last !== null && v.tick - last < 120) issues.push(['too soon', last, v.tick]); last = v.tick; st = v; }
    if (v.type === 'dash_ended') { const d = Math.abs(v.x - st.x); if (d > 3.05 || (v.reason === 'complete' && d < 2.95)) issues.push(['length', d, v]); }
    if (v.type === 'dash_ready' && v.tick - last !== 120) issues.push(['ready off', last, v.tick]);
  }
  const s = await state(page); const h = await hud(page);
  log.ok(`seed ${seed}`, !bad.length && !issues.length && !game.errors.length, { inputs: n, count, bad, issues, errors: game.errors, phase: s.phase });
  await page.screenshot({ path: `${out}/monkey-${seed}.png` });
  await game.close();
}
await Promise.all([11, 22, 33].map((s) => run(s).catch((e) => log.ok(`seed ${s} script`, false, String(e)))));
log.save();
