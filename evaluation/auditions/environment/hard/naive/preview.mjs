// Takes screenshots of your place and prints what each frame cost.
// node preview.mjs                                 every stop, 17:00, 1280x720, into ./shots
// node preview.mjs --stop hall,door --hour 21.5 --size 844x390 --out tmp
// --rain 0.8 --fog 0.5    weather, each from 0 to 1
// --layout other.json    draw another level file       --grey        greyscale picture
// --no-courier           leave the courier out         --pan 12      12 pictures along the whole camera move
import { createRequire } from 'module'; import fs from 'fs'; import path from 'path'; import { fileURLToPath } from 'url';
const { chromium } = createRequire(import.meta.url)('playwright');
const here = path.dirname(fileURLToPath(import.meta.url)), a = process.argv.slice(2);
const opt = (k, d) => { const i = a.indexOf('--' + k); return i < 0 ? d : a[i + 1]; }, flag = (k) => a.includes('--' + k);
const level = JSON.parse(fs.readFileSync(path.resolve(opt('layout', path.join(here, 'level.json'))), 'utf8'));
const [width, height] = opt('size', '1280x720').split('x').map(Number), hour = Number(opt('hour', 17)), rain = Number(opt('rain', 0)), fog = Number(opt('fog', 0)), out = path.resolve(opt('out', path.join(here, 'shots')));
const want = opt('stop', 'all'), pan = Number(opt('pan', 0));
fs.mkdirSync(out, { recursive: true });
const browser = await chromium.launch(), page = await browser.newPage();
page.on('console', (m) => console.log('[page]', m.text())); page.on('pageerror', (e) => console.log('[page error]', e.message));
await page.route('**/*', (r) => {
  const f = path.join(here, decodeURIComponent(new URL(r.request().url()).pathname));
  if (f === path.join(here, '/')) return r.fulfill({ contentType: 'text/html', body: '<!doctype html>' });
  if (!fs.existsSync(f)) return r.fulfill({ status: 404, body: '' });
  r.fulfill({ contentType: f.endsWith('.json') ? 'application/json' : 'text/javascript', body: fs.readFileSync(f) });
});
await page.goto('http://place.local/');
const ms = await page.evaluate(async ({ level, width, height }) => {
  const e = await import('/engine.js'); const { createPlace } = await import('/place.js'); const t = performance.now();
  window.e = e; window.stage = await new e.Stage(level, width, height).build(createPlace); return Math.round(performance.now() - t);
}, { level, width, height });
console.log(`createPlace took ${ms} ms`);
const jobs = pan ? Array.from({ length: pan }, (_, i) => ({ name: 'pan-' + String(i).padStart(2, '0'), u: i * (level.stops.length - 1) / Math.max(1, pan - 1) }))
  : level.stops.map((s, i) => ({ name: s.id, u: i, courierX: s.courierX })).filter((j) => want === 'all' || want.split(',').includes(j.name));
for (const j of jobs) {
  const r = await page.evaluate(({ j, hour, rain, fog, grey, nc }) => {
    const c = e.cameraAt(stage.level, j.u), cost = stage.frame({ camX: c.x, camY: c.y, hour, rain, fog, courierX: nc ? null : j.courierX ?? null });
    const o = document.createElement('canvas'); o.width = stage.width; o.height = stage.height; const x = o.getContext('2d'); if (grey) x.filter = 'grayscale(1)'; x.drawImage(stage.canvas, 0, 0);
    const url = o.toDataURL('image/png'); o.width = o.height = 0; return { cost, url };
  }, { j, hour, rain, fog, grey: flag('grey'), nc: flag('no-courier') });
  const f = path.join(out, `${j.name}-${hour}-${width}x${height}${rain ? '-rain' + rain : ''}${fog ? '-fog' + fog : ''}${flag('grey') ? '-grey' : ''}.png`);
  fs.writeFileSync(f, Buffer.from(r.url.split(',')[1], 'base64')); console.log(path.relative(process.cwd(), f), JSON.stringify(r.cost));
}
await browser.close();
