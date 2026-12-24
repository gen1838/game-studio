// 1. First press of a new pad, this build against the previous one. 2. Key released while the window is away. 3. Held key moved to another button.
import { writeFileSync } from 'node:fs';
import { logger, start, state, evs, btn, out, build, padInit } from './v3_kit.mjs';
import { launchClean, untilPhase } from '../lib.mjs';
const log = logger('r4-extra'); const wait = (p, ms) => p.waitForTimeout(ms); const phase = async (p) => (await state(p)).phase;
async function first(b) {
  const game = await launchClean(`builds/${b}/index.html`, {}); await game.ctx.addInitScript(padInit); await game.ctx.addInitScript(() => { window.__padOn = false; }); const page = await game.open(); await wait(page, 200);
  const presses = []; for (let i = 0; i < 3 && await phase(page) === 'title'; i++) { await btn(page, 0, true); await page.evaluate(() => { if (!window.__padOn) { window.__padOn = true; dispatchEvent(new Event('gamepadconnected')); } }); await wait(page, 150); await btn(page, 0, false); await wait(page, 200); presses.push(await phase(page)); if (i === 0) await page.screenshot({ path: `${out}/r4-first-press-${b}.png` }); }
  log.note(`${b}: phase after each A press of a newly seen pad on the title`, presses); await game.close(); return presses;
}
async function lostRelease(key) {
  const { game, page } = await start(); await page.evaluate(() => { window.__eat = false; }); await page.keyboard.press('Enter'); await untilPhase(page, 'playing');
  await page.keyboard.down(key); await wait(page, 200); await page.evaluate(() => { document.addEventListener('keyup', () => 0); dispatchEvent(new Event('blur')); }); await untilPhase(page, 'paused');
  // The release goes to another window: swallow it before the page sees it.
  const c = await page.context().newCDPSession(page); await c.send('Runtime.evaluate', { expression: '0' });
  await page.evaluate(() => { const add = window.addEventListener; window.__sw = (e) => { if (window.__eat) e.stopImmediatePropagation(); }; add.call(window, 'keyup', window.__sw, true); window.__eat = true; });
  await page.keyboard.up(key); await page.evaluate(() => { window.__eat = false; dispatchEvent(new Event('focus')); }); await wait(page, 200); const a = await phase(page);
  await page.keyboard.press(key); await wait(page, 200); const b = await phase(page); let c2 = null; if (b === 'paused') { await page.keyboard.press(key); await wait(page, 200); c2 = await phase(page); }
  log.note(`${key} released while away (page listener may still see it): on return, first press, second press`, [a, b, c2]); log.ok(`${key} released while away: a press resumes`, a === 'paused' && b === 'playing', [a, b, c2]); await game.close();
}
async function moved(key) {
  const { game, page } = await start(); await page.keyboard.press('Enter'); await untilPhase(page, 'playing'); await page.keyboard.down(key); await wait(page, 60); await page.keyboard.press('Escape'); await untilPhase(page, 'paused');
  await page.evaluate(() => document.getElementById('again').focus()); for (let i = 0; i < 10; i++) { await page.keyboard.down(key); await wait(page, 33); } await page.keyboard.up(key); await wait(page, 150); const s = await state(page);
  log.ok(`${key} held from play, focus moved to Restart, released: no restart`, s.phase === 'paused' && s.attempt === 1, [s.phase, s.attempt]); await game.close();
}
async function pageScroll() { // Is the first held press also safe on the touch Dash button and pad A into the door
  const { game, page } = await start({ pad: true }); await btn(page, 0, true); await wait(page, 80); await btn(page, 0, false); await wait(page, 150); if (await phase(page) !== 'playing') { await btn(page, 0, true); await wait(page, 80); await btn(page, 0, false); } await untilPhase(page, 'playing');
  await btn(page, 0, true); await wait(page, 100); await page.keyboard.press('Escape'); await wait(page, 500); const a = await phase(page); await btn(page, 0, false); await wait(page, 200); const b = await phase(page); log.ok('pad A held into a keyboard pause: stays', a === 'paused' && b === 'paused', [a, b]); await game.close();
}
const r = await Promise.all([first(build), first('test-6b67efb89dff'), ...['Space', 'Enter', 'KeyX'].map(lostRelease), moved('Space'), moved('Enter'), pageScroll()].map((p) => p.catch((e) => log.ok('script', false, String(e).slice(0, 250)))));
log.save();
