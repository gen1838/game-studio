// A6: finish the room with keyboard, A/D + X, gamepad stick, gamepad d-pad and touch. Saves input trace, position log and a clip.
import { writeFileSync, renameSync, mkdirSync } from 'node:fs';
import { logger, start, evs, state, btn, axis, out, build } from './v3_kit.mjs';
import { untilPhase, untilReady, untilX } from '../lib.mjs';
const log = logger('clears');
const recorder = () => {
  window.__trace = []; window.__pos = [];
  const st = () => { const s = window.__studio?.state?.(); return s ? { phase: s.phase, attempt: s.attempt, tick: s.tick, x: +s.player.x.toFixed(4) } : {}; };
  for (const t of ['keydown', 'keyup', 'pointerdown', 'pointerup', 'pointercancel', 'blur', 'focus'])
    window.addEventListener(t, (e) => window.__trace.push({ ms: +performance.now().toFixed(1), type: t, code: e.code ?? e.target?.id ?? null, repeat: e.repeat || undefined, trusted: e.isTrusted, ...st() }), true);
  let last = -1;
  const loop = () => { const s = window.__studio?.state?.(); if (s && s.tick !== last) { last = s.tick; window.__pos.push([s.attempt, s.tick, +s.player.x.toFixed(4), +s.player.y.toFixed(4), s.phase, s.dash.cooldownTicks]); } requestAnimationFrame(loop); };
  requestAnimationFrame(loop);
};
async function run(name, ctl, opts = {}, keep = false) {
  const video = keep ? `${out}/clip-tmp` : undefined;
  const { game, page } = await start({ ...opts, video });
  await page.evaluate(recorder);
  try {
    await ctl.go(page); await untilPhase(page, 'playing');
    await ctl.right(page, true); await untilX(page, 6.4); await ctl.dash(page); await untilX(page, 10.6); await ctl.right(page, false);
    await page.screenshot({ path: `${out}/a6-${name}-island.png` });
    await untilReady(page); await ctl.right(page, true); await untilX(page, 12.0); await ctl.dash(page);
    await untilPhase(page, 'cleared'); await ctl.right(page, false); await page.waitForTimeout(400);
    await page.screenshot({ path: `${out}/a6-${name}-cleared.png` });
  } catch (e) { log.ok(`A6 ${name} script`, false, String(e).slice(0, 200)); }
  const e = await evs(page); const s = await state(page); const land = e.filter((v) => v.type === 'landed').map((v) => v.solid);
  log.ok(`A6 ${name}: both gaps, door reached`, s.phase === 'cleared' && land.join() === 'island,goal' && s.attempt === 1, { land, phase: s.phase, attempt: s.attempt, time: e.at(-1)?.time, errors: game.errors });
  if (keep) {
    const [trace, pos] = await page.evaluate(() => [__trace, __pos]);
    writeFileSync(`${out}/DASH_01-input-trace.json`, JSON.stringify({ ticket: 'DASH_01', revision: process.argv[3] ?? 'r3', build, ticksPerSecond: 120, controls: name, place_used: false, inputs: trace, events: e, position_columns: ['attempt', 'tick', 'x', 'y', 'phase', 'cooldownTicks'], positions: pos }, null, 0));
    const v = page.video(); await game.close(); renameSync(await v.path(), `${out}/a6-clip.webm`);
  } else await game.close();
}
const kb = (r, d) => ({ go: (p) => p.keyboard.press('Enter'), right: (p, on) => p.keyboard[on ? 'down' : 'up'](r), dash: (p) => p.keyboard.press(d) });
const tap = async (p, i) => { await btn(p, i, true); await p.waitForTimeout(60); await btn(p, i, false); await p.waitForTimeout(40); };
const touch = async (p, type, id, n) => {
  const c = p.__cdp ??= await p.context().newCDPSession(p); p.__pts ??= new Map();
  if (type === 'down') { const b = await p.locator(id).boundingBox(); p.__pts.set(n, { x: b.x + b.width / 2, y: b.y + b.height / 2, id: n }); }
  else p.__pts.delete(n);
  await c.send('Input.dispatchTouchEvent', { type: type === 'down' ? 'touchStart' : 'touchEnd', touchPoints: [...p.__pts.values()] });
};
await Promise.all([
  run('keyboard', kb('ArrowRight', 'Space'), {}, true),
  run('wasd-x', kb('KeyD', 'KeyX')),
  run('pad-stick', { go: (p) => tap(p, 0), right: (p, on) => axis(p, 0, on ? 1 : 0), dash: (p) => tap(p, 0) }, { pad: true }),
]);
await Promise.all([
  run('pad-dpad', { go: (p) => tap(p, 0), right: (p, on) => btn(p, 15, on), dash: (p) => tap(p, 0) }, { pad: true }),
  run('touch', { go: (p) => p.tap('#main'), right: (p, on) => touch(p, on ? 'down' : 'up', '#touch-right', 1), dash: async (p) => { await touch(p, 'down', '#touch-dash', 2); await p.waitForTimeout(50); await touch(p, 'up', '#touch-dash', 2); } }, { hasTouch: true, isMobile: true, width: 640, height: 360 }),
]);
log.save();
