// U2 reachability by wheel, Tab, finger; browser font-size control; size sweep for U4; menu keys versus game keys; resize mid-play.
import { logger, start, evs, state, hud, out } from './v3_kit.mjs';
import { untilPhase, untilX } from '../lib.mjs';
const log = logger('reach');
const wait = (p, ms) => p.waitForTimeout(ms);
const seen = (page, id) => page.evaluate((i) => { const e = document.getElementById(i); const b = e.getBoundingClientRect(); const pts = [[.06, .1], [.94, .1], [.5, .5], [.06, .9], [.94, .9]]; const cut = e.scrollWidth > e.clientWidth + 1; return pts.every(([x, y]) => { const h = document.elementFromPoint(b.left + b.width * x, b.top + b.height * y); return h === e || e.contains(h); }) && !cut; }, id);
const active = (page) => page.evaluate(() => document.activeElement?.id || document.activeElement?.tagName);
async function toPhase(page, phase) { if (phase === 'paused') { await page.keyboard.press('Enter'); await untilPhase(page, 'playing'); await wait(page, 60); await page.keyboard.press('Escape'); await untilPhase(page, 'paused'); await wait(page, 60); } }

async function reach(w, h, phase) {
  const tag = `${w}x${h}@200% ${phase}`; const ids = phase === 'paused' ? ['main', 'again', 'sound'] : ['main', 'sound'];
  let { game, page } = await start({ width: w, height: h, font: 200 }); await toPhase(page, phase);
  const box = await page.locator('#menu').boundingBox(); const found = {};
  await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2);
  for (let i = 0; i < 40; i++) { for (const id of ids) if (!found[id] && await seen(page, id)) found[id] = i; await page.mouse.wheel(0, 40); await wait(page, 30); }
  log.ok(`${tag}: wheel brings every button fully into view`, ids.every((i) => i in found), { wheelSteps: found });
  await page.evaluate(() => { document.getElementById('menu').scrollTop = 0; document.getElementById('main').focus(); });
  const order = [];
  for (let i = 0; i < ids.length; i++) { const id = await active(page); order.push([id, ids.includes(id) && await seen(page, id)]); if (id === ids.at(-1)) { await page.screenshot({ path: `${out}/u2-${w}x${h}-${phase}-tab-last.png` }); } await page.keyboard.press('Tab'); await wait(page, 60); }
  log.ok(`${tag}: Tab reaches every button, scrolled into view`, ids.every((i) => order.some(([a, v]) => a === i && v)), order);
  await game.close();
  ({ game, page } = await start({ width: w, height: h, font: 200, hasTouch: true, isMobile: true })); await toPhase(page, phase);
  const c = await page.context().newCDPSession(page); const f2 = {}; const b2 = await page.locator('#menu').boundingBox(); const x = b2.x + b2.width - 14;
  for (let k = 0; k < 8; k++) { for (const id of ids) if (!(id in f2) && await seen(page, id)) f2[id] = k; const y = b2.y + b2.height * .8;
    await c.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x, y }] }); for (let d = 10; d <= 150; d += 10) { await c.send('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: [{ x, y: y - d }] }); await wait(page, 10); } await c.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] }); await wait(page, 120); }
  log.ok(`${tag}: finger drag brings every button into view`, ids.every((i) => i in f2), { drags: f2 });
  await game.close();
}
async function fontSetting(w, h) {
  const { game, page } = await start({ width: w, height: h }); const c = await page.context().newCDPSession(page);
  await c.send('Page.enable'); await c.send('Page.setFontSizes', { fontSizes: { standard: 32, fixed: 26 } }); await wait(page, 200);
  const root = await page.evaluate(() => getComputedStyle(document.documentElement).fontSize); const btn = await page.evaluate(() => getComputedStyle(document.getElementById('main')).fontSize);
  log.note(`${w}x${h} browser font size 32: computed`, { root, btn });
  await page.screenshot({ path: `${out}/u2-browserfont-${w}x${h}-title.png` }); await toPhase(page, 'paused'); await page.screenshot({ path: `${out}/u2-browserfont-${w}x${h}-paused.png` });
  log.ok(`${w}x${h} browser font size really applied`, root === '32px', root);
  await game.close();
}
async function sweep(font) {
  const { game, page } = await start({ width: 640, height: 360, font }); const bad = []; let n = 0;
  const sizes = []; for (const w of [360, 390, 414, 480, 568, 600, 640, 667, 700, 720, 740, 800, 844, 900, 960, 1024, 1280]) for (const h of [320, 360, 390, 430, 480, 540, 640, 740, 900]) sizes.push([w, h]);
  const over = () => page.evaluate(() => { const R = (s) => { const e = document.querySelector(s); const b = e.getBoundingClientRect(); return b.width ? b : null; }; const it = { icon: R('#dash svg'), label: R('#dash-label'), pause: R('#pause'), menu: R('#menu') }; const k = Object.keys(it).filter((q) => it[q]); const o = []; for (const a of k) { const p = it[a]; if (p.left < -.5 || p.right > innerWidth + .5 || p.top < -.5 || p.bottom > innerHeight + .5) o.push(a + ' off screen'); for (const b of k) if (a < b) { const q = it[b]; if (p.left < q.right - .5 && q.left < p.right - .5 && p.top < q.bottom - .5 && q.top < p.bottom - .5) o.push(a + '/' + b); } } const c = document.getElementById('controls'); return { o, controls: !!c.getClientRects().length, menuH: it.menu?.height }; });
  await page.keyboard.press('Enter'); await untilPhase(page, 'playing'); const noHelp = [];
  for (const [w, h] of sizes) { await page.setViewportSize({ width: w, height: h }); await wait(page, 25); const r = await over(); n++; if (r.o.length) bad.push([w, h, 'playing', r.o]); }
  await page.keyboard.press('Escape'); await untilPhase(page, 'paused');
  for (const [w, h] of sizes) { await page.setViewportSize({ width: w, height: h }); await wait(page, 25); const r = await over(); n++; if (r.o.length) bad.push([w, h, 'paused', r.o]); if (!r.controls) noHelp.push(`${w}x${h}`); }
  log.ok(`size sweep ${font || 100}%: no overlaps in ${n} layouts`, !bad.length, bad.slice(0, 30)); log.note(`sizes with no controls list at ${font || 100}%`, noHelp.length > 40 ? noHelp.length : noHelp);
  await game.close();
}
async function menuKeys() {
  const res = {};
  for (const phase of ['title', 'paused', 'fallen']) for (const key of ['Shift+Tab', 'Space on sound', 'Enter on sound', 'KeyX on sound', 'Space on again', 'Tab']) {
    if (key.includes('again') && phase !== 'paused') continue;
    const { game, page } = await start(); await toPhase(page, phase === 'paused' ? 'paused' : 'title');
    if (phase === 'fallen') { await page.keyboard.press('Enter'); await untilPhase(page, 'playing'); await page.keyboard.down('ArrowRight'); await untilPhase(page, 'fallen'); await page.keyboard.up('ArrowRight'); await wait(page, 60); }
    const a0 = (await state(page)).attempt;
    if (key === 'Shift+Tab') { await page.keyboard.press('Tab'); await page.keyboard.down('ShiftLeft'); await wait(page, 60); await page.keyboard.press('Tab'); await page.keyboard.up('ShiftLeft'); }
    else if (key === 'Tab') await page.keyboard.press('Tab');
    else { const [k, , id] = key.split(' '); for (let i = 0; i < 4 && await active(page) !== id; i++) await page.keyboard.press('Tab'); if (await active(page) !== id) log.note('could not focus', id); await page.keyboard.press(k); }
    await wait(page, 120); const s = await state(page);
    res[`${phase}: ${key}`] = { phase: s.phase, attempt: [a0, s.attempt], sound: await page.evaluate(() => document.getElementById('sound').textContent), focus: await active(page), dashes: (await evs(page, 'dash_started')).length };
    if (phase === 'paused' && key === 'Shift+Tab') await page.screenshot({ path: `${out}/menu-shift-tab-paused.png` });
    await game.close();
  }
  log.note('menu keys', res);
  // Mouse Pause, resume by key, then Space: must dash and not press the Pause button again
  const { game, page } = await start(); await page.click('#main'); await untilPhase(page, 'playing'); await page.click('#pause'); await untilPhase(page, 'paused'); await page.keyboard.press('Escape'); await untilPhase(page, 'playing');
  const f = await active(page); await page.keyboard.press('Space'); await wait(page, 150); const s = await state(page);
  log.ok('Space after a mouse Pause and key resume: dashes, does not pause', s.phase === 'playing' && (await evs(page, 'dash_started')).length === 1, { focus: f, phase: s.phase }); await game.close();
}
async function resize() {
  const { game, page } = await start(); await page.keyboard.press('Enter'); await untilPhase(page, 'playing'); await page.keyboard.down('ArrowRight'); await untilX(page, 6.4); await page.keyboard.press('Space'); await page.setViewportSize({ width: 400, height: 700 }); await wait(page, 60);
  await page.screenshot({ path: `${out}/resize-1.png` }); await page.setViewportSize({ width: 900, height: 330 }); await untilX(page, 10.5); await page.keyboard.up('ArrowRight'); await wait(page, 60); await page.screenshot({ path: `${out}/resize-2.png` });
  const e = await evs(page); const d = e.filter((v) => /dash_(started|ended)/.test(v.type)); log.ok('resize mid-dash: dash unchanged, lands on island', Math.abs(d[1].x - d[0].x - 3) < .05 && e.some((v) => v.solid === 'island'), e);
  await game.close();
}
const run = (f) => f().catch((e) => log.ok('script', false, String(e).slice(0, 300)));
await Promise.all([() => reach(360, 640, 'title'), () => reach(360, 640, 'paused'), () => fontSetting(360, 640), menuKeys].map(run));
await Promise.all([() => reach(640, 360, 'title'), () => reach(640, 360, 'paused'), () => fontSetting(640, 360), () => sweep(0), () => sweep(200), resize].map(run));
log.save();
