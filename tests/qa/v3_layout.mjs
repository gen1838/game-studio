// U1, U2, U4: geometry at each size and text size. Screenshots are the real evidence; numbers point at problems.
// Text size is set two ways: root font-size 200%, and Chromium's own default font size preference (32 px).
import { createRequire } from 'node:module';
import { mkdtempSync, mkdirSync, writeFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { logger, start, out, file } from './v3_kit.mjs';
import { untilPhase } from '../lib.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const log = logger('layout');

const measure = (page) => page.evaluate(() => {
  const W = innerWidth, H = innerHeight; const r = (e) => { const b = e.getBoundingClientRect(); return { l: b.left, t: b.top, r: b.right, b: b.bottom, w: b.width, h: b.height }; };
  const vis = (e) => { const b = r(e); return b.w > 0 && b.h > 0 && getComputedStyle(e).visibility !== 'hidden' && !e.closest('[hidden]'); };
  const round = (b) => [b.l, b.t, b.r, b.b].map((v) => +v.toFixed(1));
  const menu = document.getElementById('menu'); const items = {};
  const add = (n, e) => { if (e && vis(e)) items[n] = e; };
  add('icon', document.querySelector('#dash svg')); add('label', document.getElementById('dash-label')); add('pause', document.getElementById('pause')); add('menu', menu);
  for (const i of ['touch-left', 'touch-right', 'touch-dash']) add(i, document.getElementById(i));
  const overlaps = []; const names = Object.keys(items);
  for (let i = 0; i < names.length; i++) for (let j = i + 1; j < names.length; j++) {
    const a = r(items[names[i]]), b = r(items[names[j]]);
    if (a.l < b.r - 0.5 && b.l < a.r - 0.5 && a.t < b.b - 0.5 && b.t < a.b - 0.5) overlaps.push(`${names[i]}/${names[j]}`);
  }
  const buttons = {}; const problems = [];
  const texts = [...document.querySelectorAll('button, #heading, #text, #controls dt, #controls dd, #dash-label')].filter(vis);
  const check = (e, scrolled) => {
    const b = r(e); const inside = b.l >= -0.5 && b.t >= -0.5 && b.r <= W + 0.5 && b.b <= H + 0.5; const cut = e.scrollWidth > e.clientWidth + 1 && getComputedStyle(e).display !== 'inline';
    const pts = [[.5, .5], [.12, .5], [.88, .5], [.5, .2], [.5, .8]]; const covered = pts.filter(([x, y]) => { const h = document.elementFromPoint(b.l + b.w * x, b.t + b.h * y); return !(h && (h === e || e.contains(h) || (e.tagName !== 'BUTTON' && !h.closest('button')))); }).length;
    return { rect: round(b), inside, cut, covered };
  };
  for (const e of texts) {
    const n = e.id || e.textContent.slice(0, 20); let c = check(e);
    if (e.tagName === 'BUTTON') buttons[n] = { ...c, font: getComputedStyle(e).fontSize };
    if (!c.inside || c.cut || (e.tagName === 'BUTTON' && c.covered)) {
      const top = menu.scrollTop; e.scrollIntoView({ block: 'nearest' }); const c2 = check(e); menu.scrollTop = top; window.scrollTo(0, 0);
      problems.push({ n, tag: e.tagName, ...c, afterScroll: { inside: c2.inside, covered: c2.covered, cut: c2.cut } });
    }
  }
  return { W, H, rects: Object.fromEntries(names.map((n) => [n, round(r(items[n]))])), overlaps, buttons, problems, menuScroll: vis(menu) ? [menu.scrollHeight, menu.clientHeight] : null, docScroll: [document.documentElement.scrollWidth, document.documentElement.scrollHeight] };
});

async function tour(page, tag) {
  const shot = async (p, extra) => {
    const m = await measure(page); await page.screenshot({ path: `${out}/ui-${tag}-${p}.png` });
    const hidden = m.problems.filter((q) => q.tag === 'BUTTON');
    log.ok(`${tag} ${p}: buttons fully visible, no overlaps`, !hidden.length && !m.overlaps.length, { overlaps: m.overlaps, problems: m.problems, menuScroll: m.menuScroll, rects: m.rects, buttons: Object.fromEntries(Object.entries(m.buttons).map(([k, v]) => [k, v.rect])) });
  };
  await shot('title');
  await page.keyboard.press('Enter'); await untilPhase(page, 'playing'); await page.waitForTimeout(80); await shot('ready');
  await page.keyboard.press('Space'); await page.waitForTimeout(350); await shot('recharging');
  await page.keyboard.press('Escape'); await untilPhase(page, 'paused'); await page.waitForTimeout(80); await shot('paused');
  await page.keyboard.press('Escape'); await untilPhase(page, 'playing');
  await page.keyboard.down('ArrowRight'); await untilPhase(page, 'fallen'); await page.keyboard.up('ArrowRight'); await page.waitForTimeout(80); await shot('fallen');
}
async function prefCtx(size) { // Chromium's own font size setting
  const dir = mkdtempSync(join(tmpdir(), 'qa-font-')); mkdirSync(join(dir, 'Default'));
  writeFileSync(join(dir, 'Default', 'Preferences'), JSON.stringify({ webkit: { webprefs: { default_font_size: 32, default_fixed_font_size: 26 } } }));
  const ctx = await chromium.launchPersistentContext(dir, { viewport: { width: size[0], height: size[1] } });
  const page = await ctx.newPage(); await page.route(/^https?:/, (r) => r.abort()); await page.goto(pathToFileURL(resolve(file)).href); await page.waitForSelector('#main');
  return { page, close: async () => { await ctx.close(); rmSync(dir, { recursive: true, force: true }); } };
}
const jobs = [];
const sizes = [[360, 640], [640, 360]]; const which = process.argv[3] ?? '100';
const add = (tag, opts) => jobs.push(async () => { const { game, page } = await start(opts); await tour(page, tag); log.ok(`${tag}: no page errors`, !game.errors.length, game.errors); await game.close(); });
if (which === '100') {
  for (const [width, height] of [...sizes, [360, 740], [1920, 1080]]) add(`${width}x${height}`, { width, height });
  for (const [width, height] of sizes) add(`${width}x${height}-touch`, { width, height, hasTouch: true, isMobile: true });
} else {
  for (const [width, height] of [...sizes, [960, 540]]) add(`${width}x${height}-200`, { width, height, font: 200 });
  for (const [width, height] of sizes) add(`${width}x${height}-200-touch`, { width, height, font: 200, hasTouch: true, isMobile: true });
  for (const s of sizes) jobs.push(async () => { const g = await prefCtx(s); log.note('browser default font', await g.page.evaluate(() => getComputedStyle(document.documentElement).fontSize)); await tour(g.page, `${s[0]}x${s[1]}-browser200`); await g.close(); });
}
for (let i = 0; i < jobs.length; i += 4) await Promise.all(jobs.slice(i, i + 4).map((j) => j().catch((e) => log.ok('script', false, String(e)))));
writeFileSync(`${out}/layout-${which}.json`, JSON.stringify(log.rows, null, 1));
console.log(log.rows.filter((r) => r.pass === false).length, 'bad of', log.rows.length);
