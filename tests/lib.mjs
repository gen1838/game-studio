// Shared browser helpers for the acceptance suite and for QA scripts.
import { createRequire } from 'node:module';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';

const { chromium } = createRequire(import.meta.url)('playwright');

export async function launchClean(file, { video, width = 960, height = 540, ...context } = {}) {
  const browser = await chromium.launch();
  const size = { width, height };
  const ctx = await browser.newContext({ viewport: size, ...(video && { recordVideo: { dir: video, size } }), ...context });
  const errors = [];
  const open = async () => {
    const page = await ctx.newPage();
    page.on('pageerror', (e) => errors.push(e.message));
    // The optional web font is the only outside request. Blocking it also proves the game runs offline.
    await page.route(/^https?:/, (r) => r.abort());
    await page.goto(pathToFileURL(resolve(file)).href);
    await page.waitForSelector('#main');
    return page;
  };
  return { browser, ctx, open, errors, close: async () => { await ctx.close(); await browser.close(); } };
}

export const state = (page) => page.evaluate(() => globalThis.__studio.state());
export const events = (page) => page.evaluate(() => globalThis.__studio.events);
export const untilX = (page, x) => page.waitForFunction((v) => globalThis.__studio.state().player.x >= v, x, { polling: 5, timeout: 8000 });
export const untilPhase = (page, p) => page.waitForFunction((v) => globalThis.__studio.state().phase === v, p, { polling: 5, timeout: 8000 });
export const untilTick = (page, t) => page.waitForFunction((v) => globalThis.__studio.state().tick >= v, t, { polling: 5, timeout: 8000 });
export const untilReady = (page) => page.waitForFunction(() => document.getElementById('dash').dataset.ready === 'true', null, { polling: 5, timeout: 8000 });
