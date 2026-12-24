// A9 with a real on-disk browser profile, fully closed and relaunched between steps.
import { createRequire } from 'node:module';
import { mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { logger, file, out, evs, state } from './v3_kit.mjs';
import { untilPhase, untilReady, untilX } from '../lib.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const log = logger('save');
const errors = [];
async function open(dir) {
  const ctx = await chromium.launchPersistentContext(dir, { viewport: { width: 960, height: 540 } });
  const page = await ctx.newPage(); page.on('pageerror', (e) => errors.push(e.message));
  await page.route(/^https?:/, (r) => r.abort());
  await page.goto(pathToFileURL(resolve(file)).href); await page.waitForSelector('#main');
  return { ctx, page };
}
const text = (p) => p.evaluate(() => document.getElementById('menu').innerText.replace(/\n+/g, ' | '));
const store = (p) => p.evaluate(() => ({ ...localStorage }));
async function clear(page, dawdle = 0) {
  await page.keyboard.press('Enter'); await untilPhase(page, 'playing'); await page.waitForTimeout(dawdle);
  await page.keyboard.down('ArrowRight'); await untilX(page, 6.5); await page.keyboard.press('Space');
  await untilX(page, 10.6); await page.keyboard.up('ArrowRight'); await untilReady(page);
  await page.keyboard.down('ArrowRight'); await untilX(page, 12.1); await page.keyboard.press('Space');
  await untilPhase(page, 'cleared'); await page.keyboard.up('ArrowRight'); await page.waitForTimeout(200);
  return (await evs(page, 'cleared')).at(-1).time;
}
async function normal() {
  const dir = mkdtempSync(join(tmpdir(), 'qa-one-dash-'));
  let g = await open(dir);
  log.note('fresh title', { text: await text(g.page), store: await store(g.page) });
  const t1 = await clear(g.page); log.note('first clear', { t1, text: await text(g.page), store: await store(g.page) });
  await g.ctx.close();
  g = await open(dir);
  const title = await text(g.page); await g.page.screenshot({ path: `${out}/a9-relaunch-title.png` });
  log.ok('A9 best time on title after closing the browser', title.includes(t1.toFixed(2)), { title, t1, store: await store(g.page) });
  const t2 = await clear(g.page, 900); const txt = await text(g.page);
  log.ok('A9 slower run keeps the old best', t2 > t1 && txt.includes(`Best time ${t1.toFixed(2)}`), { t1, t2, txt, store: await store(g.page) });
  await g.ctx.close();
  g = await open(dir); log.ok('A9 best still there after second relaunch', (await text(g.page)).includes(t1.toFixed(2)), await text(g.page)); await g.ctx.close();
  rmSync(dir, { recursive: true, force: true });
}
async function seeded(name, raw, check) {
  const dir = mkdtempSync(join(tmpdir(), 'qa-one-dash-'));
  let g = await open(dir); await g.page.evaluate((v) => localStorage.setItem('one-dash-save', v), raw); await g.ctx.close();
  g = await open(dir); const title = await text(g.page); const s = await store(g.page);
  const t = await clear(g.page); const after = await text(g.page); const s2 = await store(g.page); await g.ctx.close();
  g = await open(dir); const again = await text(g.page); const s3 = await store(g.page); await g.ctx.close();
  check({ title, s, t, after, s2, again, s3 }, name);
  rmSync(dir, { recursive: true, force: true });
}
const kept = (raw) => (r, name) => log.ok(`A9 ${name}: copied aside and game playable`, r.s['one-dash-save-unreadable'] === raw && r.s3['one-dash-save-unreadable'] === raw && r.again.includes(r.t.toFixed(2)), r);
const jobs = [
  normal(),
  seeded('old save 2.5', '2.5', (r, n) => log.ok(`A9 ${n} loads`, r.title.includes('2.50') && r.again.includes('2.50') && !r.s['one-dash-save-unreadable'], r)),
  seeded('old save 9', '9', (r, n) => log.ok(`A9 ${n} loads, then beaten`, r.title.includes('9.00') && r.again.includes(r.t.toFixed(2)), r)),
];
await Promise.allSettled(jobs).then((r) => r.forEach((x) => x.status === 'rejected' && log.ok('script', false, String(x.reason))));
await Promise.allSettled(['{broken', '', '{"v":1,"cleared":"yes","best":-4}'].map((raw) => seeded(`unreadable ${JSON.stringify(raw)}`, raw, kept(raw)))).then((r) => r.forEach((x) => x.status === 'rejected' && log.ok('script', false, String(x.reason))));
log.ok('no page errors', !errors.length, errors);
log.save();
