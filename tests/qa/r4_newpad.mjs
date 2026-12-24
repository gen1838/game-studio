// A pad the page has never seen appears because its button was just pressed. Also: an idle pad drops and returns on a press.
import { logger, state, evs, btn, file, padInit } from './v3_kit.mjs';
import { launchClean, untilPhase } from '../lib.mjs';
const log = logger('r4-newpad'); const wait = (p, ms) => p.waitForTimeout(ms);
async function run(where, b, seen, event) {
  const game = await launchClean(file, {}); await game.ctx.addInitScript(padInit); if (!seen) await game.ctx.addInitScript(() => { window.__padOn = false; });
  const page = await game.open(); await wait(page, 200); if (seen) { await page.evaluate(() => { window.__padOn = false; dispatchEvent(new Event('gamepaddisconnected')); }); await wait(page, 200); }
  if (where !== 'title') { await page.keyboard.press('Enter'); await untilPhase(page, 'playing'); } if (where === 'paused') { await page.keyboard.press('Escape'); await untilPhase(page, 'paused'); }
  if (where === 'fallen') { await page.keyboard.down('ArrowRight'); await untilPhase(page, 'fallen'); await page.keyboard.up('ArrowRight'); } await wait(page, 100);
  const trail = []; for (let i = 0; i < 2; i++) { await btn(page, b, true); if (!i) await page.evaluate((e) => { window.__padOn = true; if (e) dispatchEvent(new Event('gamepadconnected')); }, event); await wait(page, 150); await btn(page, b, false); await wait(page, 200); trail.push([(await state(page)).phase, (await evs(page, 'dash_started')).length]); }
  const acted = where === 'playing' ? (b === 0 ? trail[0][1] === 1 : trail[0][0] === 'paused') : trail[0][0] === 'playing';
  const label = `${seen ? 'idle pad returns' : 'never-seen pad'}, ${b ? 'Start' : 'A'} on ${where}, ${event ? 'with' : 'no'} connect event: first press acts`;
  if (seen) log.note(label, { acted, trail }); else log.ok(label, acted, trail); await game.close();
}
const jobs = []; for (const event of [true, false]) for (const [w, b] of [['title', 0], ['playing', 0], ['playing', 9], ['paused', 0], ['paused', 9], ['fallen', 0]]) for (const seen of [false, true]) jobs.push(() => run(w, b, seen, event));
for (let i = 0; i < jobs.length; i += 6) await Promise.all(jobs.slice(i, i + 6).map((j) => j().catch((e) => log.ok('script', false, String(e).slice(0, 200)))));
log.save();
