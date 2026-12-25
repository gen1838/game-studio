// Takes pictures of ../effect.js on the stage.
//   node fixtures/shoot.mjs --out frames --times 0,300,700,900,1500 [--floor slate|chalk|lantern] [--ours] [--reduced] [--busy]
//   node fixtures/shoot.mjs --serve          keeps the stage open at the address it prints
import { createServer } from 'node:http';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { dirname, extname, join, resolve, sep } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..'), arg = process.argv.slice(2);
const get = (name, other) => (arg.includes('--' + name) ? arg[arg.indexOf('--' + name) + 1] : other), has = (name) => arg.includes('--' + name);
const types = { '.html': 'text/html', '.js': 'text/javascript', '.json': 'application/json', '.png': 'image/png' };
const server = createServer((q, r) => {
  const file = resolve(join(root, decodeURIComponent(q.url.split('?')[0])));
  try { if (!file.startsWith(root + sep)) throw 0; const body = readFileSync(file); r.writeHead(200, { 'content-type': types[extname(file)] ?? 'application/octet-stream' }); r.end(body); } catch { r.writeHead(404); r.end(); }
}).listen(0, '127.0.0.1');
await new Promise((ok) => server.once('listening', ok));
const address = `http://127.0.0.1:${server.address().port}/fixtures/stage.html`;
if (has('serve')) console.log(address);
else {
  const { chromium } = createRequire(import.meta.url)('playwright');
  const browser = await chromium.launch(), page = await browser.newPage({ viewport: { width: 1280, height: 780 } });
  page.on('pageerror', (e) => console.log('ERROR', e.message));
  await page.addInitScript(() => { window.HOLD = true; });
  await page.goto(address); await page.evaluate(() => Stage.ready);
  if (!await page.evaluate(() => !!window.effect)) console.log('ERROR  effect.js did not set window.effect');
  const out = resolve(get('out', 'frames')), floor = get('floor', 'slate'); mkdirSync(out, { recursive: true });
  for (const ms of get('times', '0,300,700,800,1000,2500,4500,5400').split(',').map(Number)) {
    const [cost, url] = await page.evaluate(([ms, o]) => [Stage.frame(ms, { ...o, ...(o.busy ? Stage.busy : { flasks: [{ ...Stage.one[0], side: o.side }] }) }), document.getElementById('game').toDataURL('image/png')], [ms, { floor, reduced: has('reduced'), busy: has('busy'), side: has('ours') ? 'ours' : 'theirs' }]);
    const name = `${floor}-${has('busy') ? 'busy' : has('ours') ? 'ours' : 'theirs'}${has('reduced') ? '-reduced' : ''}-${String(ms).padStart(4, '0')}.png`;
    writeFileSync(join(out, name), Buffer.from(url.split(',')[1], 'base64'));
    console.log(name, `${cost.draws} draws, ${cost.screens.toFixed(2)} screens, ${cost.blurs} blurs`);
  }
  await browser.close(); server.close();
}
