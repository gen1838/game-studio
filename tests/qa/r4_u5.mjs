// U5 and U2: controls list readable, touch Dash label inside its button, main button visible with no scrolling.
import { writeFileSync } from 'node:fs';
import { logger, start, out } from './v3_kit.mjs';
import { untilPhase } from '../lib.mjs';
const log = logger('r4-u5');
const look = (page) => page.evaluate(() => {
  const W = innerWidth, H = innerHeight; const m = document.getElementById('menu'); const box = (b) => [b.left, b.top, b.right, b.bottom].map((v) => +v.toFixed(1));
  const inside = (b, c) => b.left >= c[0] - .5 && b.top >= c[1] - .5 && b.right <= c[2] + .5 && b.bottom <= c[3] + .5;
  const textBox = (e) => { const r = document.createRange(); r.selectNodeContents(e); return r.getBoundingClientRect(); };
  const mb = m.getBoundingClientRect(); const clip = m.hidden ? [0, 0, W, H] : [Math.max(0, mb.left), Math.max(0, mb.top), Math.min(W, mb.right), Math.min(H, mb.bottom)];
  const res = { size: [W, H], root: getComputedStyle(document.documentElement).fontSize, scrollTop: m.scrollTop, menuScroll: [m.scrollHeight, m.clientHeight], docW: document.documentElement.scrollWidth };
  const main = document.getElementById('main'); const b = main.getBoundingClientRect();
  if (b.width) { const pts = [[.06, .1], [.94, .1], [.5, .5], [.06, .9], [.94, .9]].every(([x, y]) => { const h = document.elementFromPoint(b.left + b.width * x, b.top + b.height * y); return h === main || main.contains(h); }); res.main = { rect: box(b), visible: pts && inside(b, clip) && inside(textBox(main), box(b)) }; }
  const rows = [...document.querySelectorAll('#controls dt, #controls dd')]; res.controls = rows.map((e) => { const t = textBox(e); return { t: e.textContent, shown: t.width > 0, font: getComputedStyle(e).fontSize, noScroll: inside(t, clip), cutX: t.left < clip[0] - .5 || t.right > clip[2] + .5 }; });
  const d = document.getElementById('touch-dash'); const db = d.getBoundingClientRect(); if (db.width) { const t = textBox(d); res.dash = { button: box(db), text: box(t), font: getComputedStyle(d).fontSize, fits: inside(t, box(db)) && inside(db, [0, 0, W, H]) }; for (const i of ['left', 'right']) { const e = document.getElementById(`touch-${i}`); res[i] = inside(textBox(e), box(e.getBoundingClientRect())); } }
  return res;
});
async function run(width, height, font, touch) {
  const tag = `${width}x${height}@${font || 100}%${touch ? ' touch' : ''}`; const f = tag.replace(/[@% ]+/g, '-');
  const { game, page } = await start({ width, height, font, ...(touch && { hasTouch: true, isMobile: true }) });
  const t = await look(page); await page.screenshot({ path: `${out}/r4-u5-${f}-title.png` });
  log.ok(`${tag} title: main button visible, no scrolling`, t.main?.visible && t.scrollTop === 0, { ...t, controls: undefined });
  log.ok(`${tag} title: controls listed, none cut sideways`, t.controls.length >= 6 && t.controls.every((c) => c.shown && !c.cutX), t.controls.map((c) => [c.t, c.shown, c.noScroll, c.cutX, c.font]));
  await page.evaluate(() => { const m = document.getElementById('menu'); m.scrollTop = m.scrollHeight; }); await page.waitForTimeout(80); await page.screenshot({ path: `${out}/r4-u5-${f}-title-scrolled.png` });
  const t2 = await look(page); log.note(`${tag} title scrolled to end`, { last: t2.controls.at(-1), scrollTop: t2.scrollTop }); await page.evaluate(() => { document.getElementById('menu').scrollTop = 0; });
  if (touch) await page.tap('#main'); else await page.keyboard.press('Enter'); await untilPhase(page, 'playing'); await page.waitForTimeout(100);
  const p = await look(page); await page.screenshot({ path: `${out}/r4-u5-${f}-play.png` }); if (touch) log.ok(`${tag} play: touch Dash label fits`, p.dash?.fits && p.left && p.right, { dash: p.dash, left: p.left, right: p.right });
  if (touch) await page.tap('#pause'); else await page.keyboard.press('Escape'); await untilPhase(page, 'paused'); await page.waitForTimeout(100);
  const q = await look(page); await page.screenshot({ path: `${out}/r4-u5-${f}-paused.png` });
  log.ok(`${tag} paused: main button visible, no scrolling`, q.main?.visible && q.scrollTop === 0, { ...q, controls: undefined });
  log.ok(`${tag} no page errors`, !game.errors.length, game.errors);
  await game.close();
}
const jobs = []; for (const f of [0, 200]) for (const [w, h] of [[640, 360], [360, 640]]) for (const t of [false, true]) jobs.push(() => run(w, h, f, t));
for (let i = 0; i < jobs.length; i += 4) await Promise.all(jobs.slice(i, i + 4).map((j) => j().catch((e) => log.ok('script', false, String(e).slice(0, 250)))));
writeFileSync(`${out}/r4-u5.json`, JSON.stringify(log.rows, null, 1)); console.log(log.rows.filter((r) => r.pass === false).length, 'bad of', log.rows.length);
