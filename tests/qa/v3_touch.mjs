// Touch controls: two fingers, cancel, pause, sizes. Real touch input through the browser's own touch pipeline.
import { logger, start, evs, state, hud, out } from './v3_kit.mjs';
import { untilPhase, untilReady, untilX } from '../lib.mjs';
const log = logger('touch');
async function open(width, height, font = 0) {
  const { game, page } = await start({ width, height, font, hasTouch: true, isMobile: true });
  const c = await page.context().newCDPSession(page); const pts = new Map();
  await page.evaluate(() => { window.__t = []; for (const t of ['pointerdown', 'pointerup', 'pointercancel', 'contextmenu']) addEventListener(t, (e) => __t.push([t, e.target.id, e.pointerId, +__studio.state().player.x.toFixed(2), __studio.state().tick]), true); });
  const down = async (n, sel) => { const b = await page.locator(sel).boundingBox(); pts.set(n, { x: b.x + b.width / 2, y: b.y + b.height / 2, id: n }); await c.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [...pts.values()] }); };
  // Lifting one finger of several: the protocol wants the fingers that remain, sent as a move.
  const up = async (n) => { pts.delete(n); await c.send('Input.dispatchTouchEvent', pts.size ? { type: 'touchMove', touchPoints: [...pts.values()] } : { type: 'touchEnd', touchPoints: [] }); };
  const cancel = async () => { pts.clear(); await c.send('Input.dispatchTouchEvent', { type: 'touchCancel', touchPoints: [] }); };
  return { game, page, down, up, cancel };
}
async function clear(w, h, font) {
  const { game, page, down, up } = await open(w, h, font); const tag = `${w}x${h}${font ? '@200%' : ''}`;
  await page.tap('#main'); await untilPhase(page, 'playing');
  await down(1, '#touch-right'); await untilX(page, 6.4); await down(2, '#touch-dash'); await page.waitForTimeout(60); await up(2);
  try {
    await untilX(page, 10.6); await up(1); await untilReady(page); await down(1, '#touch-right'); await untilX(page, 12.0);
    await down(2, '#touch-dash'); await page.waitForTimeout(60); await up(2); await untilPhase(page, 'cleared'); await up(1);
  } catch (e) { log.note(`${tag} stopped`, String(e).slice(0, 90)); }
  const s = await state(page); const x1 = s.player.x;
  log.ok(`touch clear ${tag}`, s.phase === 'cleared', { phase: s.phase, x: x1, ev: await evs(page), touches: await page.evaluate(() => __t), errors: game.errors });
  await page.screenshot({ path: `${out}/touch-${w}x${h}${font ? '-200' : ''}-end.png` });
  await game.close();
}
async function odd() {
  const { game, page, down, up, cancel } = await open(640, 360);
  await page.tap('#main'); await untilPhase(page, 'playing');
  await down(1, '#touch-right'); await page.waitForTimeout(200); await cancel(); await page.waitForTimeout(80);
  const a = (await state(page)).player.x; await page.waitForTimeout(250);
  log.ok('touch cancelled: creature stops', (await state(page)).player.x === a, { a, b: (await state(page)).player.x });
  await page.tap('#pause'); await page.waitForTimeout(100); log.ok('tap Pause', (await state(page)).phase === 'paused', {});
  await page.tap('#main'); await page.waitForTimeout(100); log.ok('tap Resume, no dash spent', (await state(page)).phase === 'playing' && !(await evs(page, 'dash_started')).length, {});
  await down(1, '#touch-dash'); await page.waitForTimeout(1500); log.ok('hold Dash 1.5 s: one dash', (await evs(page, 'dash_started')).length === 1, (await evs(page, 'dash_started')).length); await up(1);
  await down(1, '#touch-left'); await page.waitForTimeout(100); await page.evaluate(() => dispatchEvent(new Event('blur'))); await page.waitForTimeout(100); await up(1);
  await page.tap('#main'); await page.waitForTimeout(100); const p = (await state(page)).player.x; await page.waitForTimeout(200);
  log.ok('blur while a finger is down: no stuck walking', (await state(page)).player.x === p, { p, q: (await state(page)).player.x });
  await game.close();
}
await Promise.all([clear(640, 360), clear(360, 640), clear(360, 640, 200), odd()].map((p) => p.catch((e) => log.ok('script', false, String(e)))));
log.save();
