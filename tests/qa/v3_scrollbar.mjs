// Playwright hides scrollbars by default. Show them, to see what a desktop player sees at 200% text. Also checks the clip plays.
import { createRequire } from 'node:module';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';
import { file, out, logger } from './v3_kit.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const log = logger('scrollbar-clip');
const b = await chromium.launch({ ignoreDefaultArgs: ['--hide-scrollbars'] });
for (const [w, h] of [[640, 360], [360, 640]]) {
  const page = await b.newPage({ viewport: { width: w, height: h } }); await page.route(/^https?:/, (r) => r.abort()); await page.goto(pathToFileURL(resolve(file)).href);
  await page.evaluate(() => { document.documentElement.style.fontSize = '200%'; }); await page.keyboard.press('Enter'); await page.waitForTimeout(100); await page.keyboard.press('Escape'); await page.waitForTimeout(150);
  log.note(`${w}x${h} scrollbar width`, await page.evaluate(() => { const m = document.getElementById('menu'); return m.offsetWidth - m.clientWidth; }));
  await page.screenshot({ path: `${out}/scrollbar-${w}x${h}-200-paused.png` });
  await page.close();
}
const page = await b.newPage({ viewport: { width: 960, height: 540 } }); await page.goto(pathToFileURL(resolve(out)).href);
const v = await page.evaluate(async (src) => { document.body.innerHTML = '<video muted style="position:fixed;inset:0;width:100%">'; const v = document.querySelector('video'); v.src = src; await new Promise((r, j) => { v.onloadeddata = r; v.onerror = () => j(new Error('video error')); }); v.currentTime = 1.6; await new Promise((r) => { v.onseeked = r; }); return [v.videoWidth, v.videoHeight, v.duration]; }, pathToFileURL(resolve(out, 'a6-clip.webm')).href).catch((e) => String(e));
log.note('clip', v); await page.waitForTimeout(200); await page.screenshot({ path: `${out}/a6-clip-frame.png` });
await b.close(); log.save();
