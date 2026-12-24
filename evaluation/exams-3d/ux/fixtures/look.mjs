// Takes a picture of your interface at one moment.
// node fixtures/look.mjs out.png [flight=first] [t=12] [size=1280x720] [device=keys|pad|touch] [safe=0,47,21,47] [textSize=2] ...
import { createRequire } from 'node:module';
import { execSync } from 'node:child_process';
import path from 'node:path';
import { serve } from './serve.mjs';

let playwright;
try { playwright = await import('playwright'); } catch { playwright = createRequire(execSync('npm root -g').toString().trim() + '/')('playwright'); }
const [out, ...rest] = process.argv.slice(2), opt = Object.fromEntries(rest.map((a) => a.split('=')));
const [width, height] = (opt.size ?? '1280x720').split('x').map(Number); delete opt.size;
const server = await serve(path.resolve(path.dirname(process.argv[1]), '..'));
const browser = await playwright.chromium.launch({ args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const page = await browser.newPage({ viewport: { width, height }, hasTouch: opt.device === 'touch' });
page.on('pageerror', (e) => console.error(String(e)));
page.on('console', (m) => m.type() === 'error' && console.error(m.text()));
await page.goto(`http://127.0.0.1:${server.address().port}/fixtures/index.html?${new URLSearchParams({ run: 0, fresh: 1, ...opt })}`);
await page.waitForFunction(() => window.kitewake, null, { timeout: 60000 });
await page.waitForTimeout(400);
await page.screenshot({ path: out ?? 'look.png' });
await browser.close(); server.close();
