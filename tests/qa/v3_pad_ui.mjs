// U3 with a fake standard gamepad and no keyboard or mouse at all. Also A8 icon shape/label sync, sound off.
import { logger, start, evs, state, hud, btn, axis, out, ticks } from './v3_kit.mjs';
import { untilPhase, untilX, untilReady } from '../lib.mjs';
const log = logger('pad-ui');
const tap = async (p, i, hold = 70) => { await btn(p, i, true); await p.waitForTimeout(hold); await btn(p, i, false); await p.waitForTimeout(90); };
const focus = (p) => p.evaluate(() => document.activeElement?.id);
async function u3() {
  const { game, page } = await start({ pad: true });
  await tap(page, 9); log.note('U3 Start button on title', { phase: (await state(page)).phase });
  if ((await state(page)).phase === 'title') await tap(page, 0);
  log.ok('U3 start', (await state(page)).phase === 'playing' && !(await evs(page, 'dash_started')).length, { phase: (await state(page)).phase });
  await page.screenshot({ path: `${out}/u3-1-playing.png` });
  await tap(page, 0); log.ok('U3 dash', (await evs(page, 'dash_started')).length === 1, {});
  await tap(page, 9); const s = await state(page); log.ok('U3 pause', s.phase === 'paused', s.phase); await page.screenshot({ path: `${out}/u3-2-paused.png` });
  await page.waitForTimeout(300); log.ok('U3 pause holds', (await state(page)).tick === s.tick, {});
  await tap(page, 9); log.ok('U3 resume with Start', (await state(page)).phase === 'playing', (await state(page)).phase);
  await tap(page, 9); await tap(page, 0); log.ok('U3 resume with A', (await state(page)).phase === 'playing' && (await evs(page, 'dash_started')).length === 1, (await state(page)).phase);
  await tap(page, 8); const r = await state(page); log.ok('U3 restart with Back in play', r.attempt === 2 && r.dash.ready && r.phase === 'playing', r);
  await tap(page, 9); await tap(page, 8); const q = await state(page); log.ok('U3 restart with Back while paused', q.attempt === 3 && q.phase === 'playing', q);
  await page.screenshot({ path: `${out}/u3-3-restarted.png` });
  // Reaching the other menu buttons by pad
  await tap(page, 9); const f0 = await focus(page); await tap(page, 13); const f1 = await focus(page); await tap(page, 15); const f2 = await focus(page); await axis(page, 1, 1); await page.waitForTimeout(100); await axis(page, 1, 0); const f3 = await focus(page);
  log.note('U3 menu focus after d-pad down, right, stick down', { f0, f1, f2, f3 }); await tap(page, 0);
  // fall and restart by pad
  if ((await state(page)).phase === 'paused') await tap(page, 0);
  await axis(page, 0, 1); await untilPhase(page, 'fallen'); await axis(page, 0, 0); await page.waitForTimeout(80);
  await tap(page, 9); log.note('U3 Start on the fallen screen', (await state(page)).phase); if ((await state(page)).phase === 'fallen') await tap(page, 0);
  const z = await state(page); log.ok('U3 retry after a fall, dash unspent', z.phase === 'playing' && z.dash.ready, z);
  // held A through a fall must not restart
  await axis(page, 0, 1); await page.waitForFunction(() => __studio.state().player.airTicks > 14, null, { polling: 5 }); await btn(page, 0, true); await untilPhase(page, 'fallen'); await page.waitForTimeout(500);
  log.ok('U3 A held through fall does not restart', (await state(page)).phase === 'fallen', {}); await btn(page, 0, false); await axis(page, 0, 0);
  log.ok('U3 no page errors', !game.errors.length, game.errors); await game.close();
}
async function reconnect() {
  for (const [b, name] of [[0, 'A'], [9, 'Start'], [8, 'Back']]) for (const refocus of [false, true]) {
    const { game, page } = await start({ pad: true });
    await tap(page, 0); await untilPhase(page, 'playing'); await btn(page, b, true); await page.waitForTimeout(100);
    await page.evaluate(() => window.dispatchEvent(new Event('blur'))); await page.waitForTimeout(200); const p = await state(page);
    await page.evaluate(() => { __padOn = false; window.dispatchEvent(new Event('gamepaddisconnected')); }); await page.waitForTimeout(300); const mid = (await state(page)).phase;
    if (refocus) await page.evaluate(() => window.dispatchEvent(new Event('focus')));
    await page.evaluate(() => { __padOn = true; window.dispatchEvent(new Event('gamepadconnected')); }); await page.waitForTimeout(300); const s = await state(page);
    log.note(`pad drops out during focus loss, ${name} never released, refocus=${refocus}`, { paused: p.phase, whileGone: mid, after: s.phase, attempts: [p.attempt, s.attempt] });
    await game.close();
  }
  // fresh press while the window is still unfocused
  const { game, page } = await start({ pad: true }); await tap(page, 0); await untilPhase(page, 'playing');
  await page.evaluate(() => { document.hasFocus = () => false; window.dispatchEvent(new Event('blur')); }); await page.waitForTimeout(100); await tap(page, 0);
  log.note('fresh A press while window still unfocused', (await state(page)).phase); await game.close();
}
async function a8() {
  for (const muted of [true]) {
    const { game, page } = await start({ step: true });
    if (muted) await page.click('#sound');
    log.note('sound button', await page.evaluate(() => document.getElementById('sound').textContent));
    await page.click('#main'); await ticks(page, 2); const h0 = await hud(page);
    await page.locator('#bar').screenshot({ path: `${out}/a8-1-ready.png` });
    await page.keyboard.press('Space'); await ticks(page, 1); const rows = []; const mism = [];
    for (let i = 0; i < 124; i++) {
      const [s, h] = [await state(page), await hud(page)]; rows.push([s.tick, s.dash.cooldownTicks, h.ready, h.label, h.offset, h.arrow]);
      const want = s.dash.cooldownTicks === 0; if ((h.ready === 'true') !== want || /ready/i.test(h.label) !== want) mism.push(rows.at(-1));
      if (!want && Math.abs(parseFloat(h.offset) - s.dash.cooldownTicks / 1.2) > 0.01) mism.push(['ring', ...rows.at(-1)]);
      if (i === 60) await page.locator('#bar').screenshot({ path: `${out}/a8-2-half.png` });
      await ticks(page, 1);
    }
    await page.locator('#bar').screenshot({ path: `${out}/a8-3-ready-again.png` });
    log.ok('A8 shape and label follow the simulation each tick', !mism.length && rows[0][2] === 'false' && h0.ready === 'true', { h0, first: rows[0], last: rows.at(-1), mism: mism.slice(0, 5) });
    await game.close();
  }
  const { game, page } = await start(); await page.click('#sound'); await page.keyboard.press('Tab');
  await page.click('#main'); await untilPhase(page, 'playing'); await page.addStyleTag({ content: 'html{filter:grayscale(1)}' });
  await page.screenshot({ path: `${out}/a8-gray-ready.png` }); await page.keyboard.press('Space'); await page.waitForTimeout(450); await page.screenshot({ path: `${out}/a8-gray-recharging.png` }); await game.close();
}
await Promise.all([u3, reconnect, a8].map((f) => f().catch((e) => log.ok(`${f.name} script`, false, String(e)))));
log.save();
