// Is the first dash press after leaving the pause menu ever lost? Varies the delay before the press.
// Key events are logged inside the page, with the time since play resumed.
import { logger, start } from './v3_kit.mjs';
import { untilPhase } from '../lib.mjs';
const log = logger('after-resume');
const ways = { 'resume Escape': (p) => p.keyboard.press('Escape'), 'resume click': (p) => p.click('#main'), 'resume Space': (p) => p.keyboard.press('Space') };
await Promise.all(Object.entries(ways).map(async ([name, leave]) => {
  const { game, page } = await start(); await page.keyboard.press('Enter'); await untilPhase(page, 'playing');
  await page.keyboard.down('ArrowLeft'); await page.waitForTimeout(250); await page.keyboard.up('ArrowLeft');
  await page.evaluate(() => {
    window.__k = []; let was = 'playing', since = 0;
    const look = () => { const p = __studio.state().phase; if (p !== was) { was = p; since = performance.now(); } };
    const heard = () => __studio.events.filter((e) => /dash_(started|rejected)/.test(e.type)).length;
    addEventListener('keydown', (e) => { look(); if (e.code === 'KeyX' || e.code === 'Space') { const row = { code: e.code, phase: was, msSinceResume: +(performance.now() - since).toFixed(1), target: e.target.id || e.target.tagName, before: heard() }; __k.push(row); setTimeout(() => { row.heard = heard() > row.before; }, 60); } }, true);
    for (const t of ['keydown', 'keyup', 'click']) addEventListener(t, () => queueMicrotask(look));
    const f = () => { look(); requestAnimationFrame(f); }; f();
  });
  for (const delay of [0, 0, 0, 0, 8, 17, 17, 34, 60, 120]) {
    await page.keyboard.press('Escape'); await untilPhase(page, 'paused'); await page.waitForTimeout(100);
    await leave(page); if (delay) await page.waitForTimeout(delay);
    await page.keyboard.down('Space'); await page.waitForTimeout(80); await page.keyboard.up('Space'); await page.waitForTimeout(100);
  }
  const rows = (await page.evaluate(() => __k)).filter((r) => r.phase === 'playing');
  log.note(name, rows.map((r) => `${r.msSinceResume} ms on ${r.target}: ${r.heard ? 'heard' : 'LOST'}`)); await game.close();
}).map((p) => p.catch((e) => log.ok('script', false, String(e).slice(0, 200)))));
log.save();
