#!/usr/bin/env node
// Finds three faults a layout test misses, in any browser game or tool. Needs Playwright.
//   KEYS  presses (arrows, confirm, back) to do any action on ANOTHER thing, from where the last action left the selection
//   TAPS  taps plus swipes to reach every action on a phone, at normal and at large text
//   LOOK  long words that leave one or two letters alone on a line, and buttons sliced by the fold or a panel edge
// node faults.mjs <url or folder> [--attr data-control] [--open "[data-reveals]"] [--query "hold=1"] [--setup "game.step(8)"]
//      [--big "text=1.5"] [--long "lang=long"] [--keys "ArrowUp ArrowDown ArrowLeft ArrowRight Escape"] [--max 2500] [--skip keys,taps,look]
// --attr   attribute naming each action as verb:thing, such as power-up:b3 or assign:ana:b3. The thing is the last part.
// --open   buttons that only open or choose something. Only these are ever pressed, so the walk changes nothing.
// --big, --long   how to switch on large text and the longest language: a piece of query, or script if it holds a bracket.
// --setup  script that brings on the busiest moment. Freeze the clock if you can: a changing screen makes the KEYS walk longer.
import { createRequire } from 'node:module';
import http from 'node:http'; import fs from 'node:fs'; import path from 'node:path';
const { chromium } = createRequire(import.meta.url)('playwright');
const opt = (k, d) => { const i = process.argv.indexOf('--' + k); return i > 0 ? process.argv[i + 1] : d; };
let url = process.argv[2]; const attr = opt('attr', 'data-control'), openers = opt('open', '[data-reveals]'), max = +opt('max', 2500), skip = opt('skip', '');
const keys = opt('keys', 'ArrowUp ArrowDown ArrowLeft ArrowRight Escape').split(' '), avg = l => l.reduce((x, y) => x + y, 0) / l.length;
let srv; if (!/^https?:/.test(url)) { const dir = path.resolve(url), T = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.svg': 'image/svg+xml' };
  srv = http.createServer((q, r) => { const f = path.join(dir, decodeURIComponent(q.url.split('?')[0]).replace(/\/$/, '/index.html')); if (!f.startsWith(dir) || !fs.existsSync(f)) { r.writeHead(404); return r.end(); } r.writeHead(200, { 'content-type': (T[path.extname(f)] || 'application/octet-stream') + ';charset=utf-8' }); r.end(fs.readFileSync(f)); });
  await new Promise(r => srv.listen(0, '127.0.0.1', r)); url = `http://127.0.0.1:${srv.address().port}/`; }
const browser = await chromium.launch();
async function open(w, h, touch, ...extra) {
  const c = await browser.newContext({ viewport: { width: w, height: h }, hasTouch: touch, isMobile: touch }), p = await c.newPage(), js = extra.filter(x => x?.includes('('));
  await p.goto(url + '?' + [opt('query'), ...extra.filter(x => x && !x.includes('('))].filter(Boolean).join('&')); await p.waitForTimeout(250);
  for (const s of [...js, opt('setup')]) if (s) await p.evaluate(s); await p.waitForTimeout(250); return p;
}
const show = (title, cost) => { const all = Object.values(cost).flat(); console.log(`${title}: ${all.length ? avg(all).toFixed(2) : 'no actions found'}`); for (const [v, l] of Object.entries(cost).sort((a, b) => avg(b[1]) - avg(a[1]))) console.log(`    ${v.padEnd(14)} average ${avg(l).toFixed(1)}  worst ${Math.max(...l)}`); };
const thing = a => a.split(':').pop(), verb = a => a.split(':')[0];

if (!skip.includes('keys')) {
  const p = await open(1280, 720, false);
  const look = () => p.evaluate(([attr, openers]) => {
    const vis = e => e.checkVisibility({ visibilityProperty: true }) && e.getClientRects().length && !e.closest('[inert]'), name = e => e.getAttribute(attr) || 'open ' + (e.getAttribute('aria-label') || e.id || e.innerText || '').replace(/\s+/g, ' ').slice(0, 60);
    const a = document.activeElement, all = [...document.querySelectorAll(`[${attr}]`)].filter(vis).map(e => e.getAttribute(attr)); let h = 7; for (const c of all.join()) h = (h * 31 + c.charCodeAt(0)) >>> 0;
    return { sig: name(a) + '#' + [...document.querySelectorAll(a.tagName)].filter(e => vis(e) && name(e) === name(a)).indexOf(a) + '@' + h, act: a.getAttribute(attr), open: !a.getAttribute(attr) && a.matches(openers) };
  }, [attr, openers]);
  const G = new Map(), add = s => { if (!G.has(s.sig)) G.set(s.sig, { ...s, e: {}, todo: [...keys, ...(s.open ? ['Enter'] : [])] }); return s.sig; };
  const paths = from => { const d = new Map([[from, []]]), q = [from]; for (const x of q) for (const [k, y] of Object.entries(G.get(x).e)) if (!d.has(y)) { d.set(y, [...d.get(x), k]); q.push(y); } return d; };
  let at = add(await look()), n = 0;
  while (n < max) {
    let way = null; for (const [s, w] of paths(at)) if (G.get(s).todo.length) { way = [...w, G.get(s).todo[0]]; break; }
    if (!way) break;
    for (const k of way) { const g = G.get(at); g.todo = g.todo.filter(x => x !== k); await p.keyboard.press(k); n++; await p.evaluate(() => new Promise(r => requestAnimationFrame(r))); const s = add(await look()); g.e[k] = s; at = s; }
  }
  const cost = {}, worst = [];
  for (const [s, g] of G) { if (!g.act) continue; const best = {}; for (const [y, w] of paths(s)) { const a = G.get(y).act; if (a && !(best[a]?.length <= w.length)) best[a] = w; }
    for (const [a, w] of Object.entries(best)) if (thing(a) !== thing(g.act)) { (cost[verb(a)] ||= []).push(w.length + 1); worst.push([w.length + 1, g.act, a, w.join(' ')]); } }
  show(`KEYS 1280x720, presses for an action on another thing${n >= max ? ' (walk stopped early, raise --max)' : ''}`, cost);
  worst.sort((x, y) => y[0] - x[0]); if (worst[0]) console.log(`    longest: after ${worst[0][1]}, to ${worst[0][2]}: ${worst[0][3]} press`);
  await p.context().close();
}

if (!skip.includes('taps')) for (const [name, extra] of [['normal text', null], ['large text', opt('big')]]) {
  if (name === 'large text' && !extra) continue;
  const reach = p => p.evaluate(([attr, openers]) => { // swipes: how far each button is from the view, at 70% of the screen a swipe
    const out = []; for (const e of document.querySelectorAll(`[${attr}],${openers}`)) { if (!e.checkVisibility({ visibilityProperty: true }) || e.closest('[inert]')) continue; const r = e.getBoundingClientRect(), y = (r.top + r.bottom) / 2, off = y < 0 ? -y : Math.max(0, y - innerHeight); out.push([e.getAttribute(attr), Math.ceil(off / (innerHeight * .7))]); } return out; }, [attr, openers]);
  const first = await open(360, 640, true, extra), list = await reach(first), cost = {}, best = {}; await first.context().close();
  const note = (a, c) => { if (a && a.includes(':')) best[a] = Math.min(best[a] ?? 99, c); };
  for (const [a, s] of list) note(a, s + 1);
  for (let i = 0; i < Math.min(list.length, 40); i++) { if (list[i][0]) continue; const p = await open(360, 640, true, extra); await p.locator(`[${attr}],${openers}`).evaluateAll((l, i) => { const e = l.filter(e => e.checkVisibility({ visibilityProperty: true }) && !e.closest('[inert]'))[i]; e?.scrollIntoView({ block: 'nearest' }); e?.click(); }, i); await p.waitForTimeout(200); for (const [a, s] of await reach(p)) note(a, list[i][1] + 1 + s + 1); await p.context().close(); }
  for (const [a, c] of Object.entries(best)) (cost[verb(a)] ||= []).push(c);
  show(`TAPS 360x640, ${name}, taps plus swipes for each action`, cost);
}

if (!skip.includes('look')) for (const [w, h, t] of [[1280, 720, false], [360, 640, true], [640, 360, true]]) {
  const p = await open(w, h, t, opt('long')), r = await p.evaluate(() => {
    const vis = e => e.checkVisibility({ visibilityProperty: true, opacityProperty: true }) && e.getClientRects().length, stray = [], sliced = [], runs = new Map(), walk = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
    while (walk.nextNode()) { const n = walk.currentNode, p = n.parentElement, b = p.getBoundingClientRect(); if (n.data.trim() && vis(p) && b.width > 4 && b.height > 4) runs.set(p, [...(runs.get(p) || []), n]); }
    for (const nodes of runs.values()) { let word = []; const end = () => { if (word.length > 5) { const y = word.map(([n, i]) => { const r = document.createRange(); r.setStart(n, i); r.setEnd(n, i + 1); return r.getBoundingClientRect(); }).filter(r => r.width), on = q => y.filter(r => Math.abs(r.top - q.top) < q.height * .6).length; if (y.length && on(y.at(-1)) < y.length && Math.min(on(y[0]), on(y.at(-1))) < 3) stray.push(word.map(([n, i]) => n.data[i]).join('')); } word = []; };
      for (const n of nodes) for (let i = 0; i < n.data.length; i++) /\p{L}/u.test(n.data[i]) ? word.push([n, i]) : end(); end(); }
    for (const e of document.querySelectorAll('button,[role=button]')) { if (!vis(e)) continue; const r = e.getBoundingClientRect(); let top = 0, low = innerHeight; for (let a = e.parentElement; a && a !== document.body; a = a.parentElement) if (getComputedStyle(a).overflowY !== 'visible') { const q = a.getBoundingClientRect(); top = Math.max(top, q.top); low = Math.min(low, q.bottom); }
      const part = (Math.min(r.bottom, low) - Math.max(r.top, top)) / r.height; if (part > .08 && part < .9) sliced.push((e.getAttribute('aria-label') || e.innerText).replace(/\s+/g, ' ').slice(0, 40)); }
    return { stray, sliced }; });
  console.log(`LOOK ${w}x${h}${opt('long') ? ', long words' : ''}: ${r.stray.length} words with one or two letters alone${r.stray.length ? ' (' + r.stray.slice(0, 3).join(', ') + ')' : ''}; ${r.sliced.length} buttons sliced${r.sliced.length ? ' (' + r.sliced.slice(0, 3).join('; ') + ')' : ''}`); await p.context().close();
}
await browser.close(); srv?.close();
