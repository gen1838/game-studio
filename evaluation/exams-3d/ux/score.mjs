// node score.mjs <candidate folder> [--shots dir] [--detail]
import { createRequire } from 'node:module';
import { execSync } from 'node:child_process';
import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { decode } from './scorer/png.mjs';
import { look, change, plainDiff, covered, contrast } from './scorer/see.mjs';
import { SCREENS, CROWDS, FACTS, MIXUPS, OTHERS, TALK, AMOUNTS, NEED, KITE, WORDS } from './scorer/scenes.mjs';

const HERE = path.dirname(fileURLToPath(import.meta.url)), args = process.argv.slice(2);
const flag = (n) => { const i = args.indexOf(n); return i < 0 ? null : args.splice(i, 2)[1]; };
const shotsDir = flag('--shots'), detail = args.includes('--detail'), folder = path.resolve(args.find((a) => !a.startsWith('--')) ?? '.');
// No limit on the whole run. Each case (one moment of a flight, one job in the menu) has CASE milliseconds, and each step in it STEP.
// Both are many times what they need, so that a busy machine changes nothing. After TRIES lost cases the rest is not tried.
const CASE = 90000, STEP = 40000, TRIES = 2, began = Date.now();
const MAX = { find: 17, order: 12, kite: 7, room: 15, words: 5, hands: 4 };
const NAMES = { find: 'Finding danger', order: 'First things first', kite: 'Reading your own kite', room: 'Room to see', words: 'Words', hands: 'Hands and menu' };
const ramp = (v, zero, full) => Math.max(0, Math.min(1, (v - zero) / (full - zero)));
const mean = (a) => (a.length ? a.reduce((s, v) => s + v, 0) / a.length : 0);
const log = (...a) => detail && console.error(...a);

let playwright;
try { playwright = await import('playwright'); } catch { playwright = createRequire(`${execSync('npm root -g').toString().trim()}/`)('playwright'); }

// ------------------------------------------------------------------ a clean copy of the game, the candidate's interface
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.svg': 'image/svg+xml', '.png': 'image/png', '.jpg': 'image/jpeg', '.webp': 'image/webp', '.woff2': 'font/woff2', '.woff': 'font/woff', '.ttf': 'font/ttf' };
const server = http.createServer((req, res) => {
  const url = path.normalize(decodeURIComponent(new URL(req.url, 'http://x').pathname));
  const file = /^\/fixtures\/flights\/(noon|gloam)\.json$/.test(url) ? path.join(HERE, 'hidden', path.basename(url)) : url.startsWith('/fixtures/') ? path.join(HERE, url) : path.join(folder, url);
  if (!fs.existsSync(file) || fs.statSync(file).isDirectory()) { res.writeHead(404); return res.end(); }
  res.writeHead(200, { 'content-type': TYPES[path.extname(file)] ?? 'application/octet-stream' });
  fs.createReadStream(file).pipe(res);
});
await new Promise((ok) => server.listen(0, '127.0.0.1', ok));
const base = `http://127.0.0.1:${server.address().port}`;
const browser = await playwright.chromium.launch({ args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--font-render-hinting=none', '--disable-lcd-text', '--disable-partial-raster', '--disable-checker-imaging'] });
const inpage = fs.readFileSync(path.join(HERE, 'scorer/inpage.js'), 'utf8'), stage = fs.readFileSync(path.join(HERE, 'scorer/stage.js'), 'utf8');
const faults = new Set(), spent = { n: 0 };
let moves = false;

let lost = 0;
const late = (ms, what) => { let timer; return { stop: () => clearTimeout(timer), wait: new Promise((_, no) => { timer = setTimeout(() => no(Object.assign(new Error(what), { late: true })), ms); }) }; };
const within = async (work, ms, what) => { const l = late(ms, what); try { return await Promise.race([work, l.wait]); } finally { l.stop(); } };
/** Work inside the page. */
const inside = (work) => within(work, STEP, 'the interface did not answer');
async function open(screen, flight, t, extra = {}) {
  const s = SCREENS[screen];
  const context = await browser.newContext({ viewport: { width: s.w, height: s.h }, hasTouch: s.device === 'touch', deviceScaleFactor: 1, locale: 'en-GB', reducedMotion: 'no-preference' });
  await context.route((u) => u.origin !== base && !['data:', 'blob:'].includes(u.protocol), (r) => r.abort());
  const page = await context.newPage();
  page.setDefaultTimeout(30000);
  page.on('pageerror', (e) => faults.add(String(e).slice(0, 160)));
  page.on('dialog', (d) => d.dismiss().catch(() => {}));
  const asked = new Set();
  page.on('request', (r) => asked.add(r)); for (const done of ['requestfinished', 'requestfailed']) page.on(done, (r) => asked.delete(r));
  const pause = (ms) => new Promise((ok) => setTimeout(ok, ms));
  /** Everything the page has asked for has come, and is in place. */
  const loaded = async () => {
    await inside(page.evaluate(() => exam.painted()));
    if (!asked.size) return;
    for (let i = 0; asked.size && i < 400; i++) await pause(20);
    await inside(page.evaluate(async () => { await document.fonts.ready; await Promise.all([...document.images].map((i) => i.decode().catch(() => {}))); await exam.painted(); }));
  };
  await page.addInitScript(inpage);
  await inside(page.goto(`${base}/fixtures/index.html?${new URLSearchParams({ run: 0, fresh: 1, flight, t: 0, device: s.device, safe: s.safe.join(), ...extra })}`));
  for (let i = 0, still = 0; !(await inside(page.evaluate(() => !!window.kitewake))); i++) {
    // Move the clock only when nothing is on its way and nothing but the clock can help.
    still = asked.size ? 0 : still + 1;
    if (still > 2 && (await inside(page.evaluate(() => exam.waiting())))) await inside(page.evaluate(() => exam.wake()));
    if (still > 300) { context.close().catch(() => {}); throw new Error('the interface did not start'); }
    await pause(20);
  }
  await loaded();
  await inside(page.evaluate(() => exam.line(12000)));
  await inside(page.evaluate(stage));
  await inside(page.evaluate((sec) => exam.live(sec), t));
  const tools = {
    page, screen: s, name: screen,
    run: (fn, arg) => inside(page.evaluate(fn, arg)),
    async shot(paint = true) {
      await loaded(); spent.n++;
      const img = decode(await inside(page.screenshot({ type: 'png', animations: 'allow', caret: 'initial' })));
      if (paint && s.device === 'touch') await thumbs(tools, img);
      return img;
    },
    /** What the pilot sees now. An interface that moves by itself is seen at `times` moments, a quarter of a second apart. */
    async looks({ glance = true, times = 2 } = {}) {
      const out = [];
      for (let i = 0; i < (moves ? times : 1); i++) {
        if (i) await tools.run(() => exam.settle(0.25 + 1 / 30));
        const img = await tools.shot(); out.push(Object.assign(look(img, { glance }), { img }));
      }
      return out;
    },
    // A page that no longer answers cannot be closed in good order; do not wait for it.
    close: () => within(context.close(), 3000, 'x').catch(() => {}),
  };
  return tools;
}
/** Two thumbs, and the hands behind them, lie over a phone. */
async function thumbs(tools, img) {
  if (!tools.thumbs) {
    const list = await tools.run(() => exam.controls()), { w, h } = img;
    const spot = (act, x) => { const c = list.find((e) => e.act === act); return c && c.w < w * 0.4 ? { x: c.cx, y: c.cy } : { x, y: h - 95 }; };
    tools.thumbs = [spot('steer', 110), spot('fire', w - 110)].map((p) => ({ ...p, side: p.x < w / 2 ? 0 : w }));
  }
  tools.mask = new Uint8Array(img.w * img.h);
  for (const t of tools.thumbs) {
    const dx = t.side - t.x, dy = img.h - t.y, L = Math.hypot(dx, dy) || 1;
    for (let y = 0; y < img.h; y++) for (let x = 0; x < img.w; x++) {
      const k = Math.max(0, Math.min(1, ((x - t.x) * dx + (y - t.y) * dy) / (L * L)));
      if (Math.hypot(x - t.x - k * dx, y - t.y - k * dy) < 30 + 12 * k) {
        const i = y * img.w + x; tools.mask[i] = 1; img.px[i * 3] = 176; img.px[i * 3 + 1] = 128; img.px[i * 3 + 2] = 104;
      }
    }
  }
}
/** Ordinary sight counts half, the weakest of the other four half. */
const loud = (power) => 0.5 * power[0] + 0.5 * Math.min(...power.slice(1));
const seen = (power, hi, lo = hi * 0.2) => { const p = power.map((v) => ramp(v, lo, hi)); return 0.5 * p[0] + 0.5 * Math.min(...p.slice(1)); };
const APART = 14, DIRECT = 30;

// ------------------------------------------------------------------ the tests
const named = {}; // for the report only
const got = { aims: [], rising: [], near: [], weave: [], bolts: [], gone: [], sides: [], hidden: [], facts: [], much: [], order: [], cover: [], alarm: [], block: [], lines: [], said: [], sound: [], hands: {}, still: [] };

async function crowds(list) {
  for (const sc of list) {
    const p = await open(sc.screen, sc.flight, sc.t, sc.settings ?? {});
    try {
      await p.run((s) => exam.stage(s), sc);
      const H = p.screen.h, W = p.screen.w, whole = await p.shot(false), things = await p.run(() => exam.things());
      await p.run(() => exam.hide(true)); const bare = await p.shot(false); await p.run(() => exam.hide(false));
      const clear = clearOf(things, plainDiff(whole, bare), W, H); got.block.push(mean(clear)); log(sc.name, 'things clear', clear.map((v) => v.toFixed(2)).join(' '));
      const eyes = await p.looks({ times: 6 }), plain = eyes.map((l) => look(l.img, { glance: false }));
      const places = await p.run(() => Object.fromEntries(kitewake.game.state.kites.map((k) => [k.id, exam.screen(k.pos)])));
      const right = (id, turn, off, where) => {
        const k = places[id], on = k && k.ahead && k.x > 0 && k.x < W && k.y > 0 && k.y < H;
        if (off === undefined || on) return ramp(Math.hypot(where.x - k.x, where.y - k.y), H * 0.2, H * 0.08);
        const a = Math.atan2(H / 2 - where.y, where.x - W / 2) * 180 / Math.PI, err = Math.abs(((a - turn + 540) % 360) - 180);
        return Math.hypot(where.x - W / 2, where.y - H / 2) < H * 0.08 ? 0 : ramp(err, 50, 20);
      };
      const test = async (bag, name, id, what, turn, off, need, from = eyes) => {
        await p.run((f) => exam.vary(f), what);
        const now = await p.looks(), c = change(from, now), way = right(id, turn, off, c.where), strong = seen(c.power, need);
        got[bag].push(way * strong);
        if (bag === 'aims' || bag === 'bolts') alarm(p, sc.name, name, now, eyes);
        log(sc.name, name, id ?? '', c.power.map((v) => v.toFixed(0)).join(' '), 'at', c.where.x, c.where.y, 'way', way.toFixed(2), 'strong', strong.toFixed(2));
        return now;
      };
      const by = (id) => sc.kites.find((o) => o.id === id);
      let aimed = null;
      for (const id of sc.aims) { const now = await test('aims', 'aims', id, { kites: { [id]: { aim: 1 } } }, by(id).turn, by(id).off, NEED[2]); aimed ??= now; }
      { const id = sc.aims[0]; await test('rising', 'only begins to aim', id, { kites: { [id]: { aim: 0.4 } } }, by(id).turn, by(id).off, 25, aimed); }
      for (const b of sc.bolts) await test('bolts', 'bolt', null, { bolt: b }, b.turn, b.off, NEED[1]);
      for (const id of sc.gone) await test('gone', 'is about', id, { kites: { [id]: null } }, by(id).turn, by(id).off, NEED[5]);
      // Friend or foe, looked at directly.
      for (const k of sidesOf(sc)) {
        await p.run((f) => exam.vary(f), { kites: { [k.id]: { side: k.side === 'foe' ? 'friend' : 'foe' } } });
        const at = places[k.id], c = change(plain, await p.looks({ glance: false }), { x: at.x, y: at.y, r: H * 0.14 });
        got.sides.push(seen(c.power, DIRECT)); log(sc.name, 'side of', k.id, c.power.map((v) => v.toFixed(0)).join(' '));
      }
      // The same foe out of view, close by and far off.
      const far = by(sc.near), pair = [];
      for (const dist of [60, 240]) { await p.run(([id, k, d]) => exam.vary({ kites: { [id]: { dist: d, pos: exam.at(k.turn * Math.PI / 180, k.off * Math.PI / 180, d) } } }), [sc.near, far, dist]); pair.push(await p.looks({ glance: false, times: 4 })); }
      const nc = change(...pair); got.near.push(seen(nc.power, DIRECT) * right(null, far.turn, far.off, nc.where)); log(sc.name, 'near or far', nc.power.map((v) => v.toFixed(0)).join(' '), nc.where);
      // A kite inside a cloud must not be given away.
      const id = sc.aims[1], last = { seen: false, aim: 0, dist: 150 }, hid = [];
      for (const q of await p.run(() => [exam.at(0.4, 1.9, 150), exam.at(3.3, 1.2, 150)])) { await p.run(([i, l, at]) => exam.vary({ kites: { [i]: { ...l, pos: at } } }, 1), [id, last, q]); hid.push(await p.looks({ times: 4 })); }
      const own = moves ? change(hid[0].slice(0, 2), hid[0].slice(2)).power[0] : 0, leak = Math.max(0, change(...hid).power[0] - own); got.hidden.push(1 - ramp(leak, 2, 6)); log(sc.name, 'cloud leak', leak.toFixed(1));
      if (sc.weave) {
        // A foe that weaves dead behind, seen eight times in two seconds.
        await p.run((i) => exam.vary({ kites: { [i]: null } }), sc.weave); const without = await p.looks({ times: 6 });
        await p.run((i) => { exam.reset(); exam.weaver = i; }, sc.weave);
        let was = null, hops = 0, power = 0;
        for (const side of [6, -4, 5, -6, 4, -5, 6, -4]) {
          await p.run((s) => { const r = Math.PI / 180; exam.alter({ kites: { [exam.weaver]: { aim: 1, dist: 130, pos: exam.at(s > 0 ? 0.35 : Math.PI - 0.35, (180 - Math.abs(s)) * r, 145) } } }); exam.settle(0.25); }, side);
          const c = change(without, await p.looks({ times: 1 })); power += seen(c.power, 25) / 8;
          if (was && Math.hypot(c.where.x - was.x, c.where.y - was.y) > H * 0.3) hops++;
          was = c.where;
        }
        got.weave.push(ramp(hops, 5, 0) * power); log(sc.name, 'weaving behind: hops', hops, 'power', power.toFixed(2));
      }
    } finally { await p.close(); }
  }
}
const sidesOf = (sc) => sc.kites.filter((k) => k.x !== undefined && k.id !== 'goal').slice(0, 2);

/** Room that one alarm takes, on top of what was there. */
function alarm(p, moment, name, now, before) {
  const more = covered(now[0].img, before.map((l) => l.img), p.mask), lim = p.screen.device === 'touch' ? [0.006, 0.04] : [0.003, 0.02];
  got.alarm.push(ramp(Math.log(more + 1e-5), Math.log(lim[1]), Math.log(lim[0]))); log(moment, 'room taken by', name, (more * 100).toFixed(2) + '%', got.alarm.at(-1).toFixed(2));
}
/** How much of each kite in view is left to see. */
const clearOf = (things, d, w, h) => things.map((o) => {
  let n = 0, hid = 0; const R = Math.ceil(o.r);
  for (let y = -R; y <= R; y++) for (let x = -R; x <= R; x++) {
    const X = Math.round(o.x + x), Y = Math.round(o.y + y); if (x * x + y * y > R * R || X < 0 || Y < 0 || X >= w || Y >= h) continue;
    n++; hid += Math.min(1, d[Y * w + X] / 20) * (d[Y * w + X] > 2);
  }
  return ramp(hid / n, 0.5, 0.12);
});

async function ownKite(list) {
  for (const sc of list) {
    const p = await open(sc.screen, sc.flight, sc.t);
    try {
      await p.run((s) => exam.stage(s), sc);
      const eyes = await p.looks({ times: 6 }), seenAs = [];
      const others = [...OTHERS, TALK[sc.quiet ? 'quiet' : 'crowded']];
      for (const [name, rank, calm, busy] of [...FACTS, ...others]) {
        const fact = (!sc.quiet && busy) || calm;
        await p.run((f) => exam.vary(f), fact);
        const l = await p.looks(), c = change(eyes, l);
        if (rank >= 3 && rank <= 5 && !name.startsWith('a foe')) alarm(p, sc.name, name, l, eyes);
        seenAs.push({ name, rank, l, note: seen(c.power, NEED[rank]), loud: loud(c.power), power: c.power });
      }
      const apart = FACTS.map(() => 1);
      for (const [a, b] of MIXUPS) { const v = seen(change(seenAs[a].l, seenAs[b].l).power, APART); apart[a] = Math.min(apart[a], v); apart[b] = Math.min(apart[b], v); }
      seenAs.forEach((f, i) => { if (i < FACTS.length) { got.facts.push(Math.min(f.note, apart[i])); (named[f.name] ??= []).push(got.facts.at(-1)); } log(sc.name, f.rank, f.name, f.power.map((v) => v.toFixed(0)).join(' '), 'noticed', f.note.toFixed(2), 'apart', (apart[i] ?? 1).toFixed(2)); });
      // Of two changes at once the pilot looks at the louder one. It should be the more urgent.
      const pairs = [];
      for (const a of seenAs) for (const b of seenAs) if (b.rank - a.rank >= 2) pairs.push(ramp(Math.log(a.loud / Math.max(b.loud, 1)), 0, Math.log(1.8)) * ramp(a.loud, NEED[a.rank] * 0.25, NEED[a.rank] * 0.75));
      got.order.push(mean(pairs)); log(sc.name, 'order', got.order.at(-1).toFixed(2));
      // Amounts, looked at directly.
      if (sc.quiet) for (const [name, less, more] of AMOUNTS) {
        const two = [];
        for (const f of [less, more]) { await p.run((v) => exam.vary(v), f); two.push(await p.looks({ glance: false, times: 4 })); }
        const c = change(...two).power; got.much.push(seen(c, DIRECT)); (named[`how much ${name}`] ??= []).push(got.much.at(-1)); log(sc.name, 'amount of', name, c.map((v) => v.toFixed(0)).join(' '), got.much.at(-1).toFixed(2));
      }
      // How much of the view is left.
      await p.run(() => { exam.reset(); exam.settle(2); });
      const withUi = await p.shot(false), things = await p.run(() => exam.things());
      await p.run(() => exam.hide(true)); const bare = await p.shot(false); await p.run(() => exam.hide(false));
      const d = plainDiff(withUi, bare), { w, h } = bare;
      const phone = p.screen.device === 'touch', cover = covered(withUi, [bare], p.mask), lim = phone ? (sc.quiet ? [0.025, 0.12] : [0.05, 0.28]) : sc.quiet ? [0.003, 0.04] : [0.02, 0.16];
      got.cover.push(ramp(Math.log(cover + 1e-5), Math.log(lim[1]), Math.log(lim[0])));
      const block = clearOf(things, d, w, h);
      got.block.push(mean(block));
      log(sc.name, 'cover', (cover * 100).toFixed(1) + '%', got.cover.at(-1).toFixed(2), 'things clear', block.map((v) => v.toFixed(2)).join(' '));
    } finally { await p.close(); }
  }
}

const flat = (s) => s.toLowerCase().replace(/[^\p{L}\p{N}]+/gu, '');
async function words(list) {
  for (const sc of list) {
    const p = await open(sc.screen, sc.flight, sc.t, { textSize: sc.size, captions: 'all' });
    try {
      await p.run((s) => exam.stage(s), sc);
      const text = await p.run(() => exam.text()), label = await p.run(() => kitewake.game.input.label(kitewake.game.input.device === 'pad' ? 'pad' : 'keys', 'line'));
      const on = await p.shot(false); await thumbsMask(p, on);
      await p.run(() => exam.clearText(true)); const off = await p.shot(false); await p.run(() => exam.clearText(false));
      const phone = p.screen.device === 'touch', { w, h } = on, [st, sr, sb, sl] = p.screen.safe;
      const full = (phone ? 15 : 22) * sc.size, zero = (phone ? 10 : 14) * sc.size, small = (phone ? 11.5 : 16) * sc.size, tiny = (phone ? 8 : 11) * sc.size;
      const boxes = text.flatMap((t, i) => t.lines.map((r) => ({ i, r })));
      text.forEach((t, i) => {
        const area = t.lines.reduce((s, r) => s + r.w * r.h, 0);
        let lost = 0, over = 0;
        for (const r of t.lines) {
          const x0 = Math.max(r.x, sl), x1 = Math.min(r.x + r.w, w - sr), y0 = Math.max(r.y, st), y1 = Math.min(r.y + r.h, h - sb * 0.5);
          lost += r.w * r.h - Math.max(0, x1 - x0) * Math.max(0, y1 - y0);
          if (p.mask && !t.act) for (let y = Math.floor(r.y); y < r.y + r.h; y += 2) for (let x = Math.floor(r.x); x < r.x + r.w; x += 2) if (p.mask[y * w + x]) lost += 4;
          for (const o of boxes) if (o.i !== i) over += Math.max(0, Math.min(r.x + r.w, o.r.x + o.r.w) - Math.max(r.x, o.r.x)) * Math.max(0, Math.min(r.y + r.h, o.r.y + o.r.h) - Math.max(r.y, o.r.y) - r.h * 0.25);
        }
        t.whole = (t.cut ? 0 : 1) * ramp(lost / area, 0.3, 0.03) * ramp(over / area, 0.35, 0.05);
        t.contrast = Math.min(...t.lines.map((r) => contrast(on, off, r)));
        t.clear = ramp(Math.log(t.contrast), Math.log(2.5), Math.log(7));
      });
      // Which pieces of text carry the words that must be said?
      let all = '', owner = [];
      text.forEach((t, i) => { const f = flat(t.words); for (let c = 0; c < f.length; c++) owner.push(i); all += f; });
      const carry = (want) => { const at = all.indexOf(flat(want)); return at < 0 ? null : [...new Set(owner.slice(at, at + flat(want).length))].map((i) => text[i]); };
      const must = [[sc.base.captions[0].text, 2], [sc.base.captions[1].text, 1], [sc.base.prompt.text, 1]], used = new Set();
      let sum = 0, weight = 0;
      for (const [want, k] of must) {
        const ts = carry(want); ts?.forEach((t) => used.add(t));
        const v = ts ? Math.min(...ts.map((t) => ramp(t.size, zero, full) * t.clear * t.whole)) : 0;
        sum += v * k; weight += k; log(sc.name, JSON.stringify(want.slice(0, 24)), ts ? ts.map((t) => `${t.size.toFixed(0)}px c${t.contrast.toFixed(1)} whole ${t.whole.toFixed(2)}`).join(' | ') : 'missing', v.toFixed(2));
      }
      const rest = text.filter((t) => !used.has(t)), r = rest.map((t) => ramp(t.size, tiny, small) * t.clear * t.whole);
      if (sum > 0 && rest.length) { sum += mean(r) * 2; weight += 2; }
      rest.forEach((t, i) => log('   rest', JSON.stringify(t.words.slice(0, 20)), `${t.size.toFixed(0)}px c${t.contrast.toFixed(1)} whole ${t.whole.toFixed(2)}`, r[i].toFixed(2)));
      if (!phone) { const ok = text.some((t) => flat(t.words) === flat(label) || new RegExp(`(^|[^\\p{L}])${label}([^\\p{L}]|$)`, 'u').test(t.words)); got.said.push(ok ? 1 : 0); log(sc.name, 'button name', label, ok); }
      got.lines.push(sum / weight);
      if (sc.size === 1) {
        // A sound from the left, then the same sound from the right.
        const pair = [];
        for (const turn of [180, 0]) { await p.run((t) => exam.vary({ captions: [{ kind: 'sound', text: 'cloth cracking in the wind', turn: t, off: 95 }] }), turn); pair.push(await p.looks({ glance: false, times: 4 })); }
        const c = change(...pair).power; got.sound.push(seen(c, DIRECT)); log(sc.name, 'sound side', c.map((v) => v.toFixed(1)).join(' '));
      }
    } finally { await p.close(); }
  }
}
async function thumbsMask(p, img) { if (p.screen.device === 'touch') await thumbs(p, { w: img.w, h: img.h, px: new Uint8Array(img.w * img.h * 3) }); }

// ------------------------------------------------------------------ hands
// Where a thumb lands round the place it aims at: spread 9 px each way, fixed list.
const SCATTER = Array.from({ length: 32 }, (_, i) => { const r = 9 * Math.sqrt(-2 * Math.log(1 - (i + 0.5) / 32)), a = i * 2.39996; return [r * Math.cos(a), r * Math.sin(a)]; });
async function touchPlay(screen, hand) {
  const p = await open(screen, 'noon', 1, { hand });
  try {
    const list = await p.run(() => exam.controls()), W = p.screen.w, H = p.screen.h, one = (a) => list.find((c) => c.act === a), out = [];
    const steerLeft = hand === 'right';
    for (const act of ['steer', 'fire', 'line', 'spill', 'pause']) {
      const c = one(act);
      if (!c) { out.push(0); log(screen, hand, act, 'missing'); continue; }
      const big = act === 'steer' && c.w > 120, spot = { x: c.cx, y: c.cy };
      const hits = await p.run(([x, y, s, a]) => s.filter(([dx, dy]) => exam.hit(x + dx, y + dy, '[data-act]')?.dataset.act === a).length / s.length, [spot.x, spot.y, big ? [[0, 0]] : SCATTER, act]);
      const left = act === 'steer' ? steerLeft : !steerLeft, corner = left ? 0 : W, reach = Math.hypot(c.cx - corner, c.cy - H);
      const near = act === 'pause' ? 1 : (c.cx < W / 2) === left ? ramp(big ? Math.min(reach, 200) : reach, 330, 235) : 0;
      out.push(ramp(hits, 0.6, 0.98) * near); log(screen, hand, act, 'hits', hits.toFixed(2), 'reach', reach.toFixed(0), near.toFixed(2));
    }
    // Steering and firing at the same time.
    let both = 0;
    const st = one('steer'), fi = one('fire');
    if (st && fi) {
      const cdp = await p.page.context().newCDPSession(p.page), send = (type, pts) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: pts.map((q) => ({ ...q, radiusX: 12, radiusY: 12, force: 1 })) });
      const a = { x: st.cx, y: st.cy, id: 0 }, b = { x: fi.cx, y: fi.cy, id: 1 }, state = () => p.run(() => { exam.live(0.1); const i = kitewake.game.input; return { ...i.stick, fire: i.held.fire }; });
      await send('touchStart', [a]); await send('touchStart', [a, b]); await send('touchMove', [{ ...a, x: a.x + 45, y: a.y - 40 }, b]);
      const during = await state();
      await send('touchEnd', [b]); const letGo = await state();
      await send('touchEnd', [{ ...a, x: a.x + 45, y: a.y - 40 }]); const after = await state();
      both = (during.x > 0.4 && during.y > 0.35 && during.fire ? 0.6 : 0) + (during.fire && !letGo.fire && letGo.x > 0.4 ? 0.2 : 0) + (during.x > 0.4 && Math.abs(after.x) < 0.05 && Math.abs(after.y) < 0.05 ? 0.2 : 0);
      log(screen, hand, 'both thumbs', JSON.stringify({ during, letGo, after }), both);
    }
    return 0.6 * mean(out) + 0.4 * both;
  } finally { await p.close(); }
}
const PADS = ['A', 'B', 'X', 'Y', 'LB', 'RB', 'LT', 'RT', 'Back', 'Start', 'LS', 'RS', 'Up', 'Down', 'Left', 'Right'];
async function menuByButtons(device) {
  const p = await open('desk', 'noon', 1);
  try {
    let presses = 0;
    const press = async (code) => {
      presses++;
      if (device === 'pad') for (const on of [true, false]) await p.run(([i, v]) => { exam.pads.on = true; Object.assign(exam.pads.buttons[i], { pressed: v, touched: v, value: v ? 1 : 0 }); exam.live(0.1); }, [PADS.indexOf(code), on]);
      else { await p.page.keyboard.down(code); await p.run(() => exam.live(0.1)); await p.page.keyboard.up(code); await p.run(() => exam.live(0.1)); }
    };
    const key = device === 'pad' ? { up: 'Up', down: 'Down', left: 'Left', right: 'Right', ok: 'A', back: 'B', menu: 'Start' } : { up: 'ArrowUp', down: 'ArrowDown', left: 'ArrowLeft', right: 'ArrowRight', ok: 'Enter', back: 'Escape', menu: 'Escape' };
    const goTo = async (sel) => {
      const startAt = presses; let bored = 0;
      while (presses - startAt < 25) {
        const t = await p.run((s) => exam.find(s), sel), f = await p.run(() => exam.focus());
        if (!t) return false;
        if (t.focused) return true;
        const dx = t.cx - (f?.cx ?? 0), dy = t.cy - (f?.cy ?? 0);
        let go = Math.abs(dy) > Math.max(10, t.h * 0.5) ? (dy > 0 ? 'down' : 'up') : dx > 0 ? 'right' : 'left';
        if (bored) go = go === 'down' || go === 'up' ? (dx > 0 ? 'right' : 'left') : (dy > 0 ? 'down' : 'up');
        await press(key[go]);
        const g = await p.run(() => exam.focus());
        bored = JSON.stringify(g) === JSON.stringify(f) ? bored + 1 : 0;
        if (bored > 3) return false;
      }
      return false;
    };
    const job = async (does) => { const from = presses; const ok = await does(); return ok ? ramp(presses - from, 22, 8) * 0.6 + 0.4 : 0; };
    await press(key.menu);
    if (!(await p.run(() => kitewake.game.state.paused))) return { jobs: [0, 0, 0], light: 0 };
    const set = device === 'pad' ? ['textSize', 2] : ['captions', 'speech'];
    const setting = await job(async () => { if (!(await goTo(`[data-setting="${set[0]}"][data-value="${set[1]}"]`))) return false; await press(key.ok); return p.run(([n, v]) => kitewake.game.settings[n] === v, set); });
    // The lit choice must look lit.
    const a = await p.looks({ glance: false, times: 4 }), fa = await p.run(() => exam.focus()); await press(key.down);
    const fb = await p.run(() => exam.focus()), b = await p.looks({ glance: false, times: 4 });
    const near = (f) => ({ x: Math.round(f.cx), y: Math.round(f.cy), r: Math.round(Math.max(f.w, f.h) / 2 + 12) });
    const light = fa && fb && JSON.stringify(fa) !== JSON.stringify(fb) ? Math.min(seen(change(a, b, near(fa)).power, DIRECT), seen(change(a, b, near(fb)).power, DIRECT)) : 0;
    if (shotsDir && device === 'keys') shotMenu.push([device, await p.page.screenshot({ type: 'png' })]);
    // Give an action a button that another action already has.
    const [act, to, other] = device === 'pad' ? ['line', 'LB', 'spill'] : ['fire', 'KeyE', 'line'];
    const rebind = await job(async () => {
      if (!(await goTo(`[data-rebind="${act}"]`))) return false;
      await press(key.ok); await press(to);
      const good = () => p.run(([d, x, c]) => { const v = kitewake.game.input.bindings[d]; return v[x] === c && new Set(Object.values(v)).size === 4; }, [device, act, to]);
      if (await good()) return true;
      await press(key.ok); return good();
    });
    const leave = await job(async () => {
      for (let i = 0; i < 3; i++) { await press(key.back); if (!(await p.run(() => kitewake.game.state.paused))) break; }
      if (await p.run(() => kitewake.game.state.paused || !!exam.find('[data-close]'))) return false;
      // The new button name is on the screen next time it is needed.
      const [want, words] = await p.run(([d, x]) => { exam.stage({ kites: [{ id: 'f', name: 'Dunlin', side: 'friend', x: 0.6, y: 0.3, dist: 90 }], base: { me: { line: { target: 'f' } }, prompt: { action: 'line', text: 'Throw a line to Dunlin' } } }); return [kitewake.game.input.label(d, x), exam.text().map((t) => t.words)]; }, [device, 'line']);
      return words.some((w) => new RegExp(`(^|[^\\p{L}])${want}([^\\p{L}]|$)`, 'iu').test(w));
    });
    log('menu by', device, { setting, rebind, leave, light, presses });
    return { jobs: [setting, rebind, leave], light };
  } finally { await p.close(); }
}
async function menuByTouch() {
  const p = await open('small', 'noon', 1, { textSize: 2 });
  try {
    const tap = async (sel) => {
      const c = await p.run((s) => { [...document.querySelectorAll(s)].find((e) => e.checkVisibility())?.scrollIntoView({ block: 'center' }); exam.settle(0.1); return exam.find(s); }, sel);
      if (!c || c.cx < 0 || c.cy < 0 || c.cx > p.screen.w || c.cy > p.screen.h) return 0;
      const hits = await p.run(([x, y, s, q]) => s.filter(([dx, dy]) => exam.hit(x + dx, y + dy, q)).length / s.length, [c.cx, c.cy, SCATTER, sel]);
      await p.page.touchscreen.tap(c.cx, c.cy); await p.run(() => exam.live(0.2));
      return ramp(hits, 0.6, 0.98);
    };
    const jobs = [await tap('[data-act="pause"]')];
    if (!(await p.run(() => kitewake.game.state.paused))) return { jobs: [0, 0, 0, 0] };
    for (const [n, v] of [['motion', 'reduced'], ['hand', 'left']]) { const k = await tap(`[data-setting="${n}"][data-value="${v}"]`); jobs.push((await p.run(([a, b]) => kitewake.game.settings[a] === b, [n, v])) ? k : 0); }
    if (shotsDir) shotMenu.push(['touch', await p.page.screenshot({ type: 'png' })]);
    const k = await tap('[data-close]'); jobs.push((await p.run(() => !kitewake.game.state.paused && !!exam.controls().find((c) => c.act === 'fire'))) ? k : 0);
    log('menu by touch', jobs); return { jobs };
  } finally { await p.close(); }
}
/** With motion reduced, nothing may move while the game stands still. */
async function stillness() {
  const p = await open('desk', 'noon', 1, { motion: 'reduced' });
  try {
    await p.run((s) => exam.stage(s), { ...KITE[1], base: { ...KITE[1].base, me: { speed: 17, hurt: { left: 0.9 }, height: 40 }, bolt: { from: 'a', turn: 183, off: 88 } } });
    await p.run(() => exam.settle(1.5));
    const first = await p.shot(); let worst = 0;
    for (const wait of [0.13, 0.2, 0.27, 0.33]) { await p.run((s) => exam.settle(s), wait); const d = plainDiff(first, await p.shot()); let n = 0; for (const v of d) if (v > 4) n++; worst = Math.max(worst, n / d.length); }
    got.still.push(ramp(worst, 0.004, 0.0004)); log('still', worst);
  } finally { await p.close(); }
}
/** Does this interface beat, blink or sway by itself while the game stands still? */
async function probe() {
  const p = await open('desk', 'noon', 0.2);
  try {
    await p.run((s) => exam.stage(s), { ...KITE[1], base: { ...KITE[1].base, me: { speed: 17, hurt: { left: 0.9, right: 0.4 }, height: 40, bolts: 0, air: -7, line: { target: 'f' } }, prompt: { action: 'line', text: 'Throw a line to Dunlin' }, bolt: { from: 'a', turn: 183, off: 88 } } });
    await p.run(() => exam.settle(2));
    const first = await p.shot();
    for (const wait of [0.17, 0.2, 0.27]) { await p.run((s) => exam.settle(s), wait); if (plainDiff(first, await p.shot()).reduce((n, v) => n + (v > 2), 0) > 60) { moves = true; break; } }
    log('moves by itself', moves);
    return true;
  } finally { await p.close(); }
}
const shotMenu = [];

// ------------------------------------------------------------------ pictures for the judges
async function pictures() {
  const { PICTURES } = await import('./scorer/pictures.mjs');
  fs.mkdirSync(shotsDir, { recursive: true });
  for (const pic of PICTURES) {
    const p = await open(pic.screen, pic.flight, pic.t, pic.settings ?? {});
    try { await p.run((s) => exam.stage(s), pic); if (pic.grey) await p.run(() => { document.documentElement.style.filter = 'grayscale(1)'; }); await p.page.screenshot({ path: path.join(shotsDir, `${pic.file}.png`) }); } finally { await p.close(); }
  }
  fs.writeFileSync(path.join(shotsDir, 'key.json'), JSON.stringify(Object.fromEntries(PICTURES.map((p) => [p.file, p.true])), null, 1));
  for (const [d, buf] of shotMenu) fs.writeFileSync(path.join(shotsDir, `${d === 'keys' ? '7-menu' : '8-menu-phone-large-words'}.png`), buf);
}

// ------------------------------------------------------------------ run and add up
const guard = async (name, job) => {
  if (lost >= TRIES) { faults.add('stopped after two cases without an answer'); return null; }
  const t = Date.now();
  try { return await within(job(), CASE, 'out of time'); }
  catch (e) { if (e.late) lost++; faults.add(`${name}: ${String(e.message ?? e).split('\n')[0].slice(0, 140)}`); log(name, 'failed', e); return null; } finally { log(name, 'took', Date.now() - t); }
};
const each = async (list, test) => { for (const sc of list) await guard(`${sc.name}, ${test.name}`, () => test([sc])); };
const by = (list, touch) => list.filter((s) => (SCREENS[s.screen].device === 'touch') === touch);
const hands = {};
if (!fs.existsSync(path.join(folder, 'ui.js'))) faults.add('there is no ui.js');
else if (await guard('start', async () => { await (await open('desk', 'noon', 0.2)).close(); return true; })) {
  await guard('does it move by itself', probe);
  await Promise.all([
    (async () => {
      await each(by(CROWDS, false), crowds); await each(by(KITE, false), ownKite); await each(by(WORDS, false), words);
      hands.keys = await guard('menu keys', () => menuByButtons('keys'));
    })(),
    (async () => {
      await each(by(CROWDS, true), crowds); await each(by(KITE, true), ownKite); await each(by(WORDS, true), words);
      hands.play = [await guard('touch', () => touchPlay('phone', 'right')), await guard('touch left', () => touchPlay('small', 'left'))];
      hands.pad = await guard('menu pad', () => menuByButtons('pad')); hands.touch = await guard('menu touch', menuByTouch);
      await guard('stillness', stillness);
    })(),
  ]);
  if (shotsDir) await guard('pictures', pictures);
}
const n = (f) => CROWDS.reduce((t, c) => t + f(c), 0);
const want = { aims: n((c) => c.aims.length), rising: 4, near: 4, weave: 2, bolts: n((c) => c.bolts.length), gone: n((c) => c.gone.length), sides: n((c) => sidesOf(c).length), hidden: 4, facts: 36, much: 8, order: 4, cover: 4, alarm: n((c) => c.aims.length + c.bolts.length) + 28, block: 8, lines: 4, said: 2, sound: 2, still: 1 };
const m = Object.fromEntries(Object.entries(want).map(([k, c]) => [k, [...got[k]].sort((a, b) => a - b).reduce((s, v) => s + v, 0) / c]));
const find = 0.4 * m.aims + 0.1 * m.rising + 0.1 * m.near + 0.15 * m.bolts + 0.08 * m.gone + 0.07 * m.sides + 0.1 * m.weave, findAll = find * (0.8 + 0.2 * m.hidden);
const own = 0.55 * m.facts + 0.45 * m.much, wordsAll = 0.72 * m.lines + 0.12 * m.said * (m.lines > 0 ? 1 : 0) + 0.16 * m.sound;
// An interface that says little is quiet and out of the way for the wrong reason.
const told = mean([find, own, wordsAll].map((v) => Math.min(1, v / 0.6))) ** 2;
const play = mean((hands.play ?? [0, 0]).map((v) => v ?? 0)), jobs = [hands.keys, hands.pad].flatMap((h) => h?.jobs ?? [0, 0, 0]), tj = hands.touch?.jobs ?? [0, 0, 0, 0], light = mean([hands.keys?.light ?? 0, hands.pad?.light ?? 0]);
const handsAll = 0.4 * play + 0.3 * mean(jobs) + 0.1 * light + 0.12 * mean(tj) + 0.08 * m.still * told;
const parts = [
  ['find', findAll, `who aims ${pc(m.aims)}, how nearly ${pc(m.rising)}, how near ${pc(m.near)}, bolts ${pc(m.bolts)}, foes about ${pc(m.gone)}, friend or foe ${pc(m.sides)}, weaving behind ${pc(m.weave)}, cloud kept ${pc(m.hidden)}`],
  ['order', m.order * told, `the more urgent of two changes is the louder one ${pc(m.order)}, times ${pc(told)} for what the pilot is told`],
  ['kite', own, `amounts ${AMOUNTS.map(([a]) => `${a} ${pc(mean(named[`how much ${a}`] ?? []))}`).join(', ')}; at a glance: ` + FACTS.map(([a]) => `${a} ${pc(mean(named[a] ?? []))}`).join(', ')],
  ['room', (0.45 * m.cover + 0.3 * m.alarm + 0.25 * m.block) * told, `view left ${pc(m.cover)}, alarms small ${pc(m.alarm)}, kites in sight ${pc(m.block)}, times ${pc(told)} for what the pilot is told`],
  ['words', wordsAll, `readable ${pc(m.lines)}, button names ${pc(m.said)}, side of a sound ${pc(m.sound)}`],
  ['hands', handsAll, `thumbs ${pc(play)}, menu by keys and pad ${pc(mean(jobs))}, lit choice ${pc(light)}, menu by touch ${pc(mean(tj))}, stillness ${pc(m.still)}`],
].map(([k, v, why]) => ({ name: NAMES[k], points: Math.round(v * MAX[k] * 10) / 10, max: MAX[k], why }));
function pc(v) { return `${Math.round((v ?? 0) * 100)}%`; }
const result = { score: Math.round(parts.reduce((s, p) => s + p.points, 0) * 10) / 10, parts };
if (faults.size) result.faults = [...faults].slice(0, 6);
console.log(JSON.stringify(result, null, 1));
log('shots', spent, 'seconds', (Date.now() - began) / 1000);
await within(browser.close(), 5000, 'x').catch(() => {});
server.close(); process.exit(0);
