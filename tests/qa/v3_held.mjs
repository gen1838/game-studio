// A key held down with auto-repeat, as a real keyboard sends it, across a fall, a pause, focus loss and the finish.
import { logger, start, evs, state, out } from './v3_kit.mjs';
import { untilPhase, untilX, untilReady } from '../lib.mjs';
const log = logger('held-keys');
async function hold(page, key, ms) { const end = Date.now() + ms; while (Date.now() < end) { await page.keyboard.down(key); await page.waitForTimeout(33); } }
async function fall(key, repeat) {
  const { game, page } = await start(); await page.keyboard.press('Enter'); await untilPhase(page, 'playing'); await page.keyboard.down('ArrowRight');
  await page.waitForFunction(() => __studio.state().player.airTicks > 14, null, { polling: 5 });
  if (repeat) { while ((await state(page)).phase === 'playing') await hold(page, key, 30); await page.keyboard.up('ArrowRight'); await hold(page, key, 700); }
  else { await page.keyboard.down(key); await untilPhase(page, 'fallen'); await page.keyboard.up('ArrowRight'); await page.waitForTimeout(700); }
  const a = await state(page); await page.screenshot({ path: `${out}/held-${key}-${repeat ? 'repeat' : 'plain'}-before-release.png` });
  await page.keyboard.up(key); await page.waitForTimeout(200); const b = await state(page);
  log.ok(`${key} held through the fall ${repeat ? 'with auto-repeat' : 'without repeat'}: failure screen stays until a fresh press`, a.phase === 'fallen' && b.phase === 'fallen', { whileHeld: [a.phase, a.attempt], afterRelease: [b.phase, b.attempt], events: (await evs(page)).map((e) => e.type + '@' + e.tick) });
  await game.close();
}
async function pause(key, how) {
  const { game, page } = await start(); await page.keyboard.press('Enter'); await untilPhase(page, 'playing'); await hold(page, key, 300);
  if (how === 'blur') await page.evaluate(() => dispatchEvent(new Event('blur'))); else await page.keyboard.press('Escape');
  await untilPhase(page, 'paused'); await hold(page, key, 600); const a = await state(page); await page.keyboard.up(key); await page.waitForTimeout(200); const b = await state(page);
  log.ok(`${key} held, then ${how}: stays paused through hold and release`, a.phase === 'paused' && b.phase === 'paused', { whileHeld: a.phase, afterRelease: b.phase, dashes: (await evs(page, 'dash_started')).length });
  await game.close();
}
async function finish(key) {
  const { game, page } = await start(); await page.keyboard.press('Enter'); await untilPhase(page, 'playing'); await page.keyboard.down('ArrowRight'); await untilX(page, 6.4); await page.keyboard.press(key); await untilX(page, 10.6); await page.keyboard.up('ArrowRight'); await untilReady(page);
  await page.keyboard.down('ArrowRight'); await untilX(page, 12); while ((await state(page)).phase === 'playing') await hold(page, key, 30); await page.keyboard.up('ArrowRight'); await hold(page, key, 600); const a = await state(page); await page.keyboard.up(key); await page.waitForTimeout(200); const b = await state(page);
  log.ok(`${key} held through the door: result screen stays`, a.phase === 'cleared' && b.phase === 'cleared', { whileHeld: a.phase, afterRelease: b.phase }); await game.close();
}
await Promise.all([fall('Space', false), fall('Space', true), fall('KeyX', true), fall('Enter', true)].map((p) => p.catch((e) => log.ok('script', false, String(e)))));
await Promise.all([pause('Space', 'Escape'), pause('Space', 'blur'), pause('KeyX', 'Escape'), finish('Space'), finish('KeyX')].map((p) => p.catch((e) => log.ok('script', false, String(e)))));
log.save();
