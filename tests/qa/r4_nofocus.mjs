// Menu keys when no button has focus: the player clicked the background first. Real mouse and keys.
import { logger, start, state, out } from './v3_kit.mjs';
import { untilPhase } from '../lib.mjs';
const log = logger('r4-nofocus'); const wait = (p, ms) => p.waitForTimeout(ms);
async function run(where, key) {
  const { game, page } = await start(); if (where !== 'title') { await page.keyboard.press('Enter'); await untilPhase(page, 'playing'); }
  if (where === 'paused') { await page.keyboard.press('Escape'); await untilPhase(page, 'paused'); }
  if (where === 'fallen') { await page.keyboard.down('ArrowRight'); await untilPhase(page, 'fallen'); await page.keyboard.up('ArrowRight'); }
  await wait(page, 100); await page.mouse.click(60, 480); await wait(page, 60); const f = await page.evaluate(() => document.activeElement?.id || document.activeElement?.tagName);
  await page.keyboard.press(key); await wait(page, 200); const s = await state(page); log.ok(`${key} on ${where} after a background click`, s.phase === 'playing' && s.dash.ready, { focus: f, phase: s.phase, dash: s.dash }); await game.close();
}
const jobs = []; for (const w of ['title', 'paused', 'fallen']) for (const k of ['Space', 'Enter', 'KeyX']) jobs.push(() => run(w, k));
for (let i = 0; i < jobs.length; i += 5) await Promise.all(jobs.slice(i, i + 5).map((j) => j().catch((e) => log.ok('script', false, String(e).slice(0, 200)))));
log.save();
