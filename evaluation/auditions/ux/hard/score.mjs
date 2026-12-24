#!/usr/bin/env node
// node score.mjs <candidate folder>   prints {score, max: 50, parts} as JSON. With --shots <dir> it saves the pictures for judge.md instead. Add --detail for every measurement on stderr.
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import zlib from 'node:zlib';
import { fileURLToPath } from 'node:url';
const require = createRequire(import.meta.url);
const HERE = path.dirname(fileURLToPath(import.meta.url));
const DIR = path.resolve(process.argv[2] || '.');
const DETAIL = process.argv.includes('--detail');
const ONLY = (process.argv.find(a => a.startsWith('--only=')) || '').slice(7);
const ENGINE = fs.readFileSync(path.join(HERE, 'fixtures', 'game.js'), 'utf8');

// Measured half: 50 points. The judged half is in judge.md.
const PARTS = [
  ['base', 'Works for everyone, on every screen', 10], ['shift', 'Presses per job over a whole shift', 16], ['rush', 'A very busy shift', 12], ['react', 'From alarm to right action', 8], ['recover', 'Recovery from a slip', 4]
];
// What the first part is made of, and how much each piece counts.
const BASE = { pad: 0.5, keys: 1, touch: 1.8, focus: 2, alarm: 1.8, layout: 1.2, overview: 0.9, see: 0.4, slips: 0.4 };
const marks = {}; // part -> [{name, got 0..1, weight, why}]
const note = (part, name, got, weight, why) => { (marks[part] ||= []).push({ name, got: Math.max(0, Math.min(1, got || 0)), weight, why: why || '' }); };

// ---------------------------------------------------------------- hidden shifts and languages
const B = (id, name, crop, growth, power) => ({ id, name, crop, growth, power });
const C = (id, name, at) => ({ id, name, at });
const O = (id, to, crop, need) => ({ id, to, crop, need });
const base8 = () => ({
  length: 900, power: 15, oxygen: 91, speed: 0.05,
  bays: [B('k1', 'Coral Nursery', 'pearl', 34, 2), B('k2', 'Sunken Stair', 'kelp', 100, 2), B('k3', 'East Chamber', 'moss', 21, 1), B('k4', 'Mirror Hall', 'glowcap', 66, 2),
    B('k5', 'Diver\u2019s Rest', 'kelp', 47, 1), B('k6', 'Harbour Greenhouse', 'moss', 8, 2), B('k7', 'Low Tunnel', 'pearl', 73, 1), B('k8', 'Glass Bridge', 'glowcap', 52, 2)],
  crew: [C('una', 'Una', 'k1'), C('viggo', 'Viggo', 'k1'), C('wren', 'Wren', null), C('xander', 'Xander', 'k4'), C('yara', 'Yara', null), C('zeb', 'Zeb', 'k8')],
  stock: { pearl: 2, kelp: 0 },
  orders: [O('m1', 'Lighthouse Kitchen', 'pearl', 2), O('m2', 'Whale Watch', 'kelp', 3), O('m3', 'Harbour School', 'moss', 1), O('m4', 'Ice Station', 'glowcap', 2)],
  events: []
});
const mk = (events, over = {}) => ({ ...base8(), events, ...over });
const six = (events, over = {}) => ({
  length: 700, power: 13, oxygen: 58, speed: 0.05,
  bays: [B('n', 'Whispering Gallery', 'moss', 100, 2), B('e', 'Tide Clock', 'kelp', 15, 1), B('s', 'Red Lantern', 'glowcap', 44, 3), B('w', 'Basalt Steps', 'pearl', 100, 2), B('c', 'Heron Room', 'kelp', 77, 1), B('d', 'Drift Yard', 'moss', 3, 0), B('f', 'Far Orchard', 'pearl', 61, 1)],
  crew: [C('pia', 'Pia', 'n'), C('quill', 'Quill', null), C('rolf', 'Rolf', 'c'), C('sunniva', 'Sunniva', null), C('teo', 'Teo', 'c')],
  stock: { moss: 1, kelp: 2 }, orders: [O('r1', 'Pilot Boat', 'kelp', 2), O('r2', 'North Fort', 'moss', 2), O('r3', 'Island Clinic', 'pearl', 1)],
  events, ...over
});
// Longer, compound-heavy, always with at least one non-ASCII letter in each translated word.
const TRANSLATE = `(s => {
  const m = { a:'å', e:'ë', i:'í', o:'ø', u:'ů', n:'ń', s:'ś', c:'č', y:'ý', r:'ř', t:'ť', l:'ł' }, tail = 'ųngërvændøłśěkåiťøněmbůřgłø';
  const out = []; let glue = false;
  s.split(' ').forEach(w => {
    const n = (w.match(/[a-zA-Z]/g) || []).length;
    let x = w.replace(/[aeiounscyrtl]/g, c => m[c]);
    if (n >= 3) { const p = (x.match(/[^\\p{L}]*$/u) || [''])[0]; x = x.slice(0, x.length - p.length) + tail.slice(0, Math.min(20, Math.round(n * 0.9))) + p; }
    const q = out[out.length - 1];
    if (n >= 3 && glue && q && (q + x).length <= 28 && /^\\p{L}+$/u.test(q)) { out[out.length - 1] = q + x.toLowerCase(); glue = false; } else { out.push(x); glue = n >= 3; }
  });
  return out.join(' ');
})`;
const PEOPLE = ['Una', 'Viggo', 'Wren', 'Xander', 'Yara', 'Zeb', 'Pia', 'Quill', 'Rolf', 'Sunniva', 'Teo'];

// ---------------------------------------------------------------- helpers that live in the page
const INPAGE = (cfg) => {
  window.__log = []; window.__say = []; window.__err = [];
  addEventListener('error', e => window.__err.push(String(e.message)));
  window.UNDERGLOW_TEST = { shift: cfg.shift, hold: true, lang: cfg.lang || 'en', text: cfg.text || 1, calm: !!cfg.calm, log: (k, a, ok) => { a = [...a]; while (a.length && a[a.length - 1] === undefined) a.pop(); window.__log.push({ k, a: a.map(String), ok }); } };
  if (cfg.lang) window.UNDERGLOW_TEST.translate = (0, eval)(cfg.translate);
  if (cfg.pad != null) {
    const P = window.__pad = { on: true, b: Array(17).fill(0), x: [0.17, -0.15, 0.1, 0.18] };
    const snap = () => ({ id: 'Test pad', index: cfg.pad, connected: true, mapping: 'standard', timestamp: performance.now(), axes: [...P.x], buttons: P.b.map(v => ({ pressed: !!v, touched: !!v, value: v })) });
    navigator.getGamepads = () => { const r = [null, null, null, null]; if (P.on) r[cfg.pad] = snap(); return r; };
    P.fire = n => { const e = new Event(n); Object.defineProperty(e, 'gamepad', { value: { ...snap(), connected: P.on } }); dispatchEvent(e); };
  }
  // what a screen reader would be told
  const spoke = (text, why) => { text = String(text || '').replace(/\s+/g, ' ').trim(); if (text) window.__say.push({ text, why }); };
  for (const P of [Document.prototype, Element.prototype]) P.ariaNotify = function (t) { spoke(t, 'notify'); };
  const liveRoot = n => {
    for (let e = n.nodeType === 1 ? n : n.parentElement; e; e = e.parentElement) {
      const v = e.getAttribute('aria-live'), r = e.getAttribute('role');
      if (v === 'off' || (r === 'timer' && !v) || r === 'marquee') return null;
      if (v === 'assertive' || v === 'polite' || r === 'alert' || r === 'status' || r === 'log' || e.tagName === 'OUTPUT') return e.closest('[aria-hidden="true"]') || !e.getClientRects().length ? null : e;
    }
    return null;
  };
  new MutationObserver(list => {
    const seen = new Set();
    for (const m of list) {
      if (m.type === 'attributes') { if (m.attributeName !== 'hidden' || m.target.hidden) continue; }
      if (m.type === 'childList' && !m.addedNodes.length) continue;
      let r = liveRoot(m.target);
      if (!r) for (const a of m.addedNodes) if (a.nodeType === 1) { const x = a.matches('[role=alert]') ? a : a.querySelector('[role=alert]'); if (x && liveRoot(x)) r = x; }
      if (!r || seen.has(r)) continue; seen.add(r); spoke(r.textContent, 'live');
    }
  }).observe(document, { subtree: true, childList: true, characterData: true, attributes: true, attributeFilter: ['hidden'] });

  const H = window.__h = {};
  const raf = () => new Promise(r => requestAnimationFrame(() => r()));
  H.settle = async (ms = 30, n = 3) => { const t = performance.now(); let i = 0; while (i < n || performance.now() - t < ms) { await raf(); i++; } };
  H.press = async (i, ms = 80) => { window.__pad.b[i] = 1; await H.settle(ms, 4); window.__pad.b[i] = 0; await H.settle(60, 3); };
  H.vis = el => {
    if (!el || !el.isConnected) return false;
    const r = el.getBoundingClientRect(); if (r.width < 4 || r.height < 4) return false;
    if (r.right + scrollX <= 0 || r.bottom + scrollY <= 0) { let e = el.parentElement; while (e && !scrolls(e, 'Y') && !scrolls(e, 'X')) e = e.parentElement; if (!e) return false; }
    if (!el.checkVisibility({ visibilityProperty: true, opacityProperty: true })) return false;
    let o = 1; for (let e = el; e; e = e.parentElement) o *= +getComputedStyle(e).opacity; if (o < 0.15) return false;
    const cl = H.clip(el, r, true); return cl.right - cl.left > 3 && cl.bottom - cl.top > 3;
  };
  const scrolls = (e, ax) => { const c = getComputedStyle(e), v = c['overflow' + ax]; return c.display !== 'contents' && (v === 'auto' || v === 'scroll'); };
  // rect after clipping by ancestors. reach: things that can be scrolled to count as shown.
  H.clip = (el, r, reach) => {
    let c = { left: r.left, top: r.top, right: r.right, bottom: r.bottom };
    let fixed = getComputedStyle(el).position === 'fixed';
    if (getComputedStyle(el).clipPath.startsWith('inset(50%')) return { left: 0, top: 0, right: 0, bottom: 0 };
    for (let e = el.parentElement; e && e !== document.documentElement && !fixed; e = e.parentElement) {
      const s = getComputedStyle(e); if (s.display === 'contents') continue; if (s.position === 'fixed') fixed = true;
      if (s.clipPath.startsWith('inset(50%')) return { left: 0, top: 0, right: 0, bottom: 0 };
      if (e === document.body && getComputedStyle(document.documentElement).overflowY === 'visible') break;
      if (s.overflowX === 'visible' && s.overflowY === 'visible') continue;
      const q = e.getBoundingClientRect();
      if (reach && (scrolls(e, 'Y') || scrolls(e, 'X'))) { c = { left: Math.max(q.left, Math.min(c.left, q.right - 10)), right: Math.min(q.right, Math.max(c.right, q.left + 10)), top: Math.max(q.top, Math.min(c.top, q.bottom - 10)), bottom: Math.min(q.bottom, Math.max(c.bottom, q.top + 10)) }; continue; }
      if (s.overflowX !== 'visible') { c.left = Math.max(c.left, q.left); c.right = Math.min(c.right, q.right); }
      if (s.overflowY !== 'visible') { c.top = Math.max(c.top, q.top); c.bottom = Math.min(c.bottom, q.bottom); }
    }
    return c;
  };
  H.all = q => [...document.querySelectorAll(q)];
  const rx = p => new RegExp('^' + p.split('*').map(x => x.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')).join('.*') + '$');
  const topModal = () => { const d = H.all('dialog').filter(x => { try { return x.matches(':modal'); } catch { return false; } }); return d[d.length - 1]; };
  H.usable = el => H.vis(el) && !el.closest('[inert]') && !el.disabled && (!topModal() || topModal().contains(el));
  H.controls = names => H.all('[data-control]').filter(e => names.some(n => rx(n).test(e.dataset.control)) && H.usable(e));
  H.openers = names => H.all('[data-reveals]').filter(e => H.usable(e) && e.dataset.reveals.trim().split(/\s+/).some(t => t && names.some(n => rx(t).test(n) || rx(n).test(t))));
  H.read = name => H.all('[data-readout]').find(e => e.dataset.readout === name && H.vis(e)) || null;
  H.text = el => el ? (el.innerText || el.textContent || '').replace(/\s+/g, ' ').trim() : '';
  // share of an element's own text that is on screen and not covered
  let solid; const everything = on => { if (!solid) { solid = document.createElement('style'); solid.textContent = '*{pointer-events:auto!important}'; } if (on) document.documentElement.append(solid); else solid.remove(); };
  const hitOK = (el, x, y) => { const h = document.elementFromPoint(x, y); return !!h && (h === el || el.contains(h) || h.contains(el)); };
  H.textRects = el => {
    const w = document.createTreeWalker(el, NodeFilter.SHOW_TEXT), out = []; let n;
    while ((n = w.nextNode())) { if (!n.data.trim() || !n.parentElement.checkVisibility({ visibilityProperty: true })) continue; const g = document.createRange(); g.selectNodeContents(n); for (const r of g.getClientRects()) if (r.width > 1 && r.height > 1) out.push([n.parentElement, r]); }
    return out;
  };
  H.shown = (el, box) => {
    if (!H.vis(el)) return 0;
    everything(true);
    let n = 0, ok = 0; const rs = box ? [[el, el.getBoundingClientRect()]] : H.textRects(el);
    for (const [p, r] of rs) {
      const c = H.clip(p, r, false);
      for (const fx of [0.04, 0.5, 0.96]) for (const fy of box ? [0.1, 0.5, 0.9] : [0.25, 0.75]) {
        const x = r.left + r.width * fx, y = r.top + r.height * fy; n++;
        if (x < 0 || y < 0 || x >= innerWidth || y >= innerHeight || x < c.left - 1 || x > c.right + 1 || y < c.top - 1 || y > c.bottom + 1) continue;
        if (hitOK(p, x, y)) ok++;
      }
    }
    everything(false);
    return n ? ok / n : 0;
  };
  H.active = () => { const a = document.activeElement; return a && a !== document.body && a !== document.documentElement ? a : null; };
  H.sig = el => {
    if (!el) return 'none';
    const base = [el.tagName, el.dataset.control || '', el.dataset.reveals || '', el.id, (el.dataset.control || el.dataset.reveals) ? '' : H.text(el).slice(0, 40)].join('|');
    const same = H.all(el.tagName).filter(x => (x.dataset.control || '') === (el.dataset.control || '') && (x.dataset.reveals || '') === (el.dataset.reveals || '') && x.id === el.id);
    return base + '#' + same.indexOf(el);
  };
  const centre = el => { const r = el.getBoundingClientRect(); return [r.left + r.width / 2, r.top + r.height / 2]; };
  // where am I, am I there, and which way looks best
  H.look = (names, opener, jumpAttr) => {
    const goals = opener ? H.openers(names) : H.controls(names), a = H.active();
    const near = (x, y) => Math.min(9999, ...goals.map(g => { const c = centre(g); return Math.hypot(c[0] - x, c[1] - y); }));
    const o = { control: a?.dataset.control || '', sig: H.sig(a), there: !!a && goals.includes(a), goals: goals.length, h: {} };
    o.to = {};
    if (a) {
      // What a player expects: a direction leads to the nearest control that way.
      const [x, y] = centre(a), r = a.getBoundingClientRect(), all = H.all('[data-control],[data-reveals]').filter(e => e !== a && H.usable(e)).map(e => [e, e.getBoundingClientRect()]);
      const way = { L: q => [r.left - q.right, Math.max(r.top, q.top) - Math.min(r.bottom, q.bottom)], R: q => [q.left - r.right, Math.max(r.top, q.top) - Math.min(r.bottom, q.bottom)], U: q => [r.top - q.bottom, Math.max(r.left, q.left) - Math.min(r.right, q.right)], D: q => [q.top - r.bottom, Math.max(r.left, q.left) - Math.min(r.right, q.right)] };
      for (const k in way) { let b = null, s = 1e9; for (const [e, q] of all) { const [ahead, off] = way[k](q); if (ahead < -4) continue; const v = Math.max(0, ahead) + 3 * Math.max(0, off); if (v < s) { s = v; b = e; } } o.h[k] = b ? near(...centre(b)) : near(x, y) + 700; if (b) o.to[k] = H.sig(b); }
      o.h.T = near(x, y) + 160; o.h.S = near(x, y) + 200;
    }
    else o.h = { D: 500, R: 520, T: 400, S: 900, L: 900, U: 900 };
    const four = new Set(); if (jumpAttr) for (const e of H.all('[' + jumpAttr + ']')) if (H.usable(e) && (four.add(e.getAttribute(jumpAttr)), [...four].indexOf(e.getAttribute(jumpAttr)) < 4)) { const k = 'J' + e.getAttribute(jumpAttr); if (o.h[k] !== undefined) continue; o.h[k] = goals.includes(e) ? 0 : near(...centre(e)) + 40 + (H.controls(['back']).length ? 900 : 0); /* nobody jumps out of a window that holds the answer */ (o.to ||= {})[k] = H.sig(e); }
    return o;
  };
  H.tapPoint = async (names, opener) => {
    for (const el of opener ? H.openers(names) : H.controls(names)) {
      const y0 = el.getBoundingClientRect(), mx = y0.left + y0.width / 2, my = y0.top + y0.height / 2, h0 = mx > 8 && my > 12 && mx < innerWidth - 8 && my < innerHeight - 12 && document.elementFromPoint(mx, my);
      if (!(h0 && (h0 === el || el.contains(h0)))) { el.scrollIntoView({ block: 'center', inline: 'center', behavior: 'instant' }); await H.settle(20, 2); }
      const r = el.getBoundingClientRect(), swipes = Math.ceil(Math.max(0, Math.abs(r.top - y0.top) - 2) / (innerHeight * 0.5)), x = r.left + r.width / 2, y = r.top + r.height / 2;
      if (x < 0 || y < 0 || x > innerWidth || y > innerHeight) continue;
      const h = document.elementFromPoint(x, y); if (h && (h === el || el.contains(h))) return { x, y, w: r.width, h: r.height, swipes };
    }
    return null;
  };
  H.rects = () => H.all('[data-control],[data-reveals]').filter(H.vis).map(e => { const r = e.getBoundingClientRect(); return { k: (e.dataset.control || '') + '|' + (e.dataset.reveals || ''), x: r.left, y: r.top, w: r.width, h: r.height, on: H.shown(e, true) }; });
  H.top = () => game.state.alerts.filter(a => a.urgent).sort((a, b) => a.secondsLeft - b.secondsLeft)[0] || null;
  const norm = s => s.replace(/\s+/g, ' ').trim();
  H.critical = () => {
    const a = H.top(), o = H.read('oxygen'), out = { oxy: 0, alert: 1 };
    if (o && H.text(o).includes(String(game.state.oxygen))) out.oxy = H.shown(o);
    if (a) { const e = H.read('alert:' + a.id), t = H.text(e); out.alert = e && t.includes(norm(a.title)) && t.includes(String(a.secondsLeft)) ? H.shown(e) : 0; }
    return out;
  };
  H.scrollers = () => [document.scrollingElement, ...H.all('*')].filter((e, i, l) => l.indexOf(e) === i && e.scrollHeight > e.clientHeight + 4 && (e === document.scrollingElement || scrolls(e, 'Y')) && (e !== document.scrollingElement || ![getComputedStyle(document.documentElement).overflowY, getComputedStyle(document.body).overflowY].includes('hidden')));
  H.scrollAll = f => H.scrollers().forEach(e => { e.scrollTop = f * e.scrollHeight; });
  // share of the screen taken by things that stay put when the player scrolls
  H.pinned = async () => {
    const list = H.scrollers().sort((a, b) => b.clientHeight * b.clientWidth - a.clientHeight * a.clientWidth), m = list[0];
    if (!m) return 0;
    m.scrollTop = 0; await H.settle(20, 2); m.scrollTop = Math.min(60, (m.scrollHeight - m.clientHeight) / 2); await H.settle(20, 2);
    everything(true); const pts = [];
    for (let i = 0; i < 12; i++) for (let j = 0; j < 40; j++) { const x = (i + 0.5) / 12 * innerWidth, y = (j + 0.5) / 40 * innerHeight, e = document.elementFromPoint(x, y); pts.push([e, e && e.getBoundingClientRect().top]); }
    const was = m.scrollTop; m.scrollTop = was + 30; const d = m.scrollTop - was; let n = 0;
    for (const [e, y] of pts) { if (!e || e === m || e.contains(m) && (m === document.scrollingElement || e === document.body || e === document.documentElement)) continue; if (d > 3 && Math.abs(e.getBoundingClientRect().top - y) < 1) n++; }
    everything(false); m.scrollTop = 0; return n / pts.length;
  };
  H.layout = (people) => {
    const vw = document.documentElement.clientWidth, bad = { cut: [], small: [], overlap: [], english: [], target: [] }; let n = 0, tn = 0;
    const out = { side: Math.max(document.documentElement.scrollWidth - innerWidth, document.documentElement.scrollWidth - vw, 0), fonts: {} };
    for (const e of H.all('*')) if (scrolls(e, 'X') && e.scrollWidth > e.clientWidth + 2 && H.vis(e)) out.side = Math.max(out.side, e.scrollWidth - e.clientWidth);
    if (window.__wanted && innerWidth > window.__wanted + 1) out.side = Math.max(out.side, innerWidth - window.__wanted);
    const need = 16 * game.settings.textScale, wide = innerWidth >= 1920 ? 24 * game.settings.textScale : need;
    const w = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT), nodes = []; let t; while ((t = w.nextNode())) nodes.push(t);
    everything(true);
    for (const x of nodes) {
      const p = x.parentElement; if (!x.data.trim() || !p || ['SCRIPT', 'STYLE', 'NOSCRIPT', 'TEMPLATE', 'TITLE'].includes(p.tagName) || !H.vis(p)) continue;
      const s = getComputedStyle(p), g = document.createRange(); g.selectNodeContents(x); const rs = [...g.getClientRects()].filter(r => r.width > 1); if (!rs.length) continue;
      n++; const label = x.data.trim().slice(0, 30);
      const box = p.getBoundingClientRect(), k = p.offsetWidth ? box.width / p.offsetWidth : 1, fs = parseFloat(s.fontSize) * (k > 0.2 && Math.abs(k - 1) > 0.02 ? k : 1);
      if (fs < wide - 0.6) bad.small.push(label + ' ' + fs.toFixed(1));
      if (/[A-Za-z]{3}/.test(x.data) && !p.closest('kbd') && x.data.split(/[^\p{L}]+/u).some(q => /^[A-Za-z]{3,}$/.test(q) && !people.includes(q))) bad.english.push(label);
      const own = p.closest('[data-control],[data-reveals]'); let cut = false;
      for (const r of rs) {
        const tol = fs * 0.3; let c = { l: r.left, t: r.top, r: r.right, b: r.bottom }, fixed = false;
        if (own) { const q = own.getBoundingClientRect(); if (c.l < q.left - 3 || c.r > q.right + 3 || c.t < q.top - tol || c.b > q.bottom + tol) cut = true; }
        for (let e = p; e; e = e.parentElement) {
          const z = getComputedStyle(e), q = e === document.documentElement ? { left: 0, top: 0, right: vw, bottom: innerHeight } : e.getBoundingClientRect();
          if (z.position === 'fixed') fixed = true;
          const hid = v => v === 'hidden' || v === 'clip', root = e === document.documentElement || e === document.body;
          if (!root && (scrolls(e, 'X') || scrolls(e, 'Y'))) { c = { l: Math.max(c.l, q.left), r: Math.min(c.r, q.right), t: Math.min(Math.max(c.t, q.top), q.bottom), b: Math.max(Math.min(c.b, q.bottom), q.top) }; }
          else if (!root) { if (hid(z.overflowX) && (c.l < q.left - 3 || c.r > q.right + 3)) cut = true; if (hid(z.overflowY) && (c.t < q.top - tol || c.b > q.bottom + tol)) cut = true; }
          else if (hid(z.overflowY) && e === document.body && (c.b > innerHeight + tol || c.t < -tol)) cut = true;
          if (fixed) { if (c.b > innerHeight + tol || c.t < -tol || c.r > vw + 3 || c.l < -3) cut = true; break; }
        }
        if (c.r > vw + 3 || c.l < -3) cut = true;
      }
      if (cut) { bad.cut.push(label); }
      p.scrollIntoView({ block: 'center', inline: 'nearest', behavior: 'instant' });
      for (const r of g.getClientRects()) { if (r.width < 2) continue; const X = r.left + r.width / 2, Y = r.top + r.height / 2; if (Y < 0 || Y > innerHeight || X < 0 || X > innerWidth) continue; if (!hitOK(p, X, Y)) { bad.overlap.push(label); break; } }
    }
    for (const e of H.all('[data-control],[data-reveals]').filter(H.vis)) { tn++; const r = e.getBoundingClientRect(); if (r.width < 43.5 || r.height < 43.5) bad.target.push(e.dataset.control || e.dataset.reveals); const key = 'c ' + (e.dataset.control || e.dataset.reveals); out.fonts[key] ||= parseFloat(getComputedStyle(e).fontSize); }
    for (const e of H.all('[data-readout]').filter(H.vis)) { const f = H.textRects(e)[0]; if (f) out.fonts['r ' + e.dataset.readout] = parseFloat(getComputedStyle(f[0]).fontSize) * (f[0].currentCSSZoom || 1); }
    everything(false); H.scrollAll(0);
    return { ...out, n, tn, bad };
  };
  H.required = () => {
    const s = game.state, has = (v, ...x) => x.every(q => v.includes(norm(String(q)))), out = [];
    const add = (name, ...x) => { const e = H.read(name), ok = !!e && has(H.text(e), ...x); out.push({ name, ok, shown: ok ? H.shown(e) : 0 }); };
    add('oxygen', s.oxygen); add('time-left', s.timeText); add('power-free', s.power.free);
    for (const b of s.bays) { add('bay-status:' + b.id, b.statusText); add('bay-growth:' + b.id, b.growth); add('bay-power:' + b.id, b.power); }
    for (const c of s.crew) add('crew:' + c.id, c.name, c.placeText);
    for (const o of s.orders) if (!o.sent) add('order:' + o.id, o.to, o.crop, o.have, o.need);
    const a = H.top(); if (a) add('alert:' + a.id, a.title, a.secondsLeft);
    return out;
  };
  // is there a way to every job? visible control or something that says it reveals it
  H.jobs = () => {
    const s = game.state, want = [];
    for (const b of s.bays) if (!['sealed', 'flooded'].includes(b.status)) { want.push('power-up:' + b.id, 'power-down:' + b.id, 'seal:' + b.id); const c = s.crew.find(x => x.bay !== b.id); if (c) want.push(`assign:${c.id}:${b.id}`); if (b.status === 'ready') want.push('harvest:' + b.id); if (b.status === 'leak') want.push('repair:' + b.id); }
    for (const o of s.orders) if (o.canShip) want.push('ship:' + o.id); want.push('pause');
    const ok = want.filter(w => H.controls([w]).length || H.openers([w]).length).length; return ok / want.length;
  };
};

// ---------------------------------------------------------------- driving
const { chromium } = require('playwright');
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.svg': 'image/svg+xml', '.png': 'image/png', '.woff2': 'font/woff2' };
class Stage {
  static async open(cfg, keep = {}) {
    const s = new Stage(); s.cfg = cfg; s.keep = keep;
    s.browser = keep.b ||= await chromium.launch({ args: ['--force-color-profile=srgb', '--disable-lcd-text', '--hide-scrollbars'] });
    const [width, height] = cfg.size;
    s.ctx = await s.browser.newContext({ viewport: { width, height }, hasTouch: !!cfg.touch, isMobile: !!cfg.touch, reducedMotion: cfg.reduce ? 'reduce' : 'no-preference' });
    await s.ctx.route('**/*', r => {
      const u = new URL(r.request().url()); if (u.host !== 'underglow.test') return r.abort();
      const name = decodeURIComponent(u.pathname);
      if (path.basename(name) === 'game.js') return r.fulfill({ contentType: 'text/javascript', body: ENGINE });
      const f = path.join(DIR, name === '/' ? 'index.html' : name);
      if (!f.startsWith(DIR) || !fs.existsSync(f) || !fs.statSync(f).isFile()) return r.fulfill({ status: 404, body: '' });
      return r.fulfill({ contentType: (TYPES[path.extname(f)] || 'application/octet-stream') + '; charset=utf-8', body: fs.readFileSync(f) });
    });
    const p = s.page = await s.ctx.newPage(); p.setDefaultTimeout(8000);
    p.on('dialog', d => d.accept().catch(() => {}));
    await p.addInitScript(INPAGE, { ...cfg, translate: TRANSLATE });
    await p.goto('http://underglow.test/index.html', { waitUntil: 'load', timeout: 10000 });
    if (!await p.evaluate(() => typeof window.game === 'object' && !!window.__h)) throw new Error('the page does not load game.js');
    await p.evaluate(w => { window.__wanted = w; }, width);
    if (cfg.awake) await p.evaluate(() => { window.__awake = true; });
    if (cfg.pad != null) await p.evaluate(() => window.__pad.fire('gamepadconnected'));
    await s.settle(80); return s;
  }
  ev(f, a) { return late(this.page.evaluate(f, a), 20000); }
  settle(ms = 40) { return this.ev(m => __h.settle(m), ms); }
  async step(n = 1) { await this.ev(async n => { if (window.__awake && game.state.phase === 'paused') game.pause(false); for (let i = 0; i < n; i++) game.step(1); await __h.settle(30); }, n); }
  state() { return this.ev(() => game.state); }
  async key(mode, k) {
    if (mode === 'pad') {
      if (k[0] === 'J') return this.ev(i => __h.press(i), +k.slice(1));
      const i = { U: 12, D: 13, L: 14, R: 15, A: 0, B: 1 }[k]; return this.ev(i => __h.press(i), i);
    }
    const n = k[0] === 'J' ? k.slice(1) : { U: 'ArrowUp', D: 'ArrowDown', L: 'ArrowLeft', R: 'ArrowRight', T: 'Tab', S: 'Shift+Tab', A: 'Enter', B: 'Escape' }[k];
    await this.page.keyboard.press(n); await this.settle(16);
  }
  // Move the selection to a control. Learns the screen as it goes and reports the shortest route it found.
  async go(mode, names, opener) {
    const attr = mode === 'pad' ? 'data-pad-jump' : 'data-key-jump', look = () => this.ev(([n, o, a]) => __h.look(n, o, a), [names, opener, attr]);
    const G = this.G ||= {}; const g = G[mode] ||= { arrowsTried: new Set(), arrowsWork: mode === 'pad' };
    const map = new Map(); let at = await look(); const start = at.sig; const cap = mode === 'pad' ? 100 : 150;
    const put = o => { if (!map.has(o.sig)) map.set(o.sig, { e: {}, h: o.h }); else map.get(o.sig).h = o.h; map.get(o.sig).to = o.to || {}; }; const jumps = this.jumps ||= {};
    put(at);
    const routes = from => { const d = new Map([[from, []]]), q = [from]; while (q.length) { const x = q.shift(); for (const [k, y] of Object.entries(map.get(x)?.e || {})) if (!d.has(y)) { d.set(y, [...d.get(x), k]); q.push(y); } } return d; };
    for (let n = 0; n < cap;) {
      if (at.there) return { ok: true, presses: routes(start).get(at.sig)?.length ?? n };
      if (!at.goals) return { ok: false, away: n > 0 };
      const ways = routes(at.sig), deep = routes(start); let best = null;
      for (const [sig, way] of ways) for (const [k, h] of Object.entries(map.get(sig).h)) {
        if (map.get(sig).e[k] !== undefined) continue;
        if ((mode === 'pad' && (k === 'T' || k === 'S')) || (this.noJump && k[0] === 'J')) continue;
        if ('LRUD'.includes(k) && mode === 'keys' && !g.arrowsWork && g.arrowsTried.size >= 5) continue;
        const c = way.length * 20 + (deep.get(sig)?.length ?? 9) * 45 + h + (map.has(map.get(sig).to[k]) ? 400 : 0); if (!best || c < best.c) best = { c, way, k };
      }
      if (!best) return { ok: false };
      for (const k of [...best.way, best.k]) {
        const from = at.sig; (this.been ||= new Set()).add(at.control); await this.key(mode, k); n++; at = await look(); if (process.env.DBG) console.error(names[0], from.slice(0, 60), k, at.sig.slice(0, 60)); put(at); map.get(from).e[k] = at.sig; if (k[0] === 'J') jumps[k] = map.get(from).to[k] === at.sig; /* a jump that keeps its word is trusted afterwards */ for (const m of map.values()) for (const j in jumps) if (jumps[j] && map.has(m.to[j])) m.e[j] ??= m.to[j];
        if ('LRUD'.includes(k)) { g.arrowsTried.add(from); if (at.sig !== from) g.arrowsWork = true; }
        if (at.there) break;
      }
    }
    return { ok: false };
  }
  async activate(mode, names, opener) {
    if (mode === 'pad' || mode === 'keys') { const r = await this.go(mode, names, opener); if (!r.ok) return r; await this.pace(); await this.key(mode, 'A'); await this.settle(40); return { ok: true, presses: r.presses + 1 }; }
    const p = await this.ev(([n, o]) => __h.tapPoint(n, o), [names, opener]); if (!p) return { ok: false };
    await this.pace(); if (mode === 'touch') await this.page.touchscreen.tap(p.x, p.y); else await this.page.mouse.click(p.x, p.y);
    await this.settle(60); return { ok: true, presses: 1 + p.swipes };
  }
  // Get to a control the way a player would: open what must be opened, close what is in the way, go there.
  async reach(mode, names) { this.noJump = false; const r = await this.reach1(mode, names); this.noJump = false; return r; }
  async reach1(mode, names) {
    let presses = 0, backs = 0, opened = 0; const pad = mode === 'pad' || mode === 'keys';
    for (let i = 0; i < 8; i++) {
      const see = await this.ev(n => ({ c: __h.controls(n).length, o: __h.openers(n).length, b: __h.controls(['back']).length }), names);
      if (see.c) {
        if (pad) { const r = await this.go(mode, names); if (r.ok) return { ok: true, presses: presses + r.presses, opened }; if (r.away && !this.noJump) { this.noJump = true; opened = 0; continue; } }
        else { const p = await this.ev(n => __h.tapPoint(n, false), names); if (p) return { ok: true, presses: presses + p.swipes, p, opened }; }
      } else if (see.o && opened < 3) { const r = await this.activate(mode, names, true); if (r.ok) { presses += r.presses; opened++; continue; } }
      if (backs++ < 2 && see.b) { if (pad) await this.key(mode, 'B'); else await this.activate(mode, ['back'], false); await this.settle(40); presses++; opened = 0; continue; }
      break;
    }
    return { ok: false, presses };
  }
  // The brief promises one press a second. The game clock is ours but the page's own timers are real, so real presses must not come faster than a person's.
  async pace() { const gap = 400 - (Date.now() - (this.last || 0)); if (gap > 0) await new Promise(r => setTimeout(r, gap)); this.last = Date.now(); }
  async pressHere(mode, p) { await this.pace(); if (mode === 'pad' || mode === 'keys') await this.key(mode, 'A'); else if (mode === 'touch') await this.page.touchscreen.tap(p.x, p.y); else await this.page.mouse.click(p.x, p.y); await this.settle(60); }
  async job(mode, names, expect) {
    const had = await this.ev(() => __log.length); const r = await this.reach(mode, names); let presses = r.presses;
    if (r.ok) { await this.pressHere(mode, r.p); presses++; }
    if (r.ok && await this.ev(n => !__log.slice(n).some(x => x.ok) && __h.controls(['confirm']).length, had)) { const q = await this.activate(mode, ['confirm'], false); presses += q.presses || 0; }
    const log = (await this.ev(n => __log.slice(n), had)).filter(x => x.k !== 'pause' || names[0] === 'pause'), good = log.filter(x => x.ok);
    const fits = x => expect.some(q => q === [x.k, ...x.a].join(':'));
    return { ok: good.length === 1 && fits(good[0]) && log.length === 1, presses, log: log.map(x => [x.k, ...x.a, x.ok].join(':')) };
  }
  async focused() { return this.ev(() => { const a = __h.active(); return a ? { control: a.dataset.control || '', sig: __h.sig(a), shown: __h.shown(a, true), r: (r => [r.left, r.top, r.width, r.height])(a.getBoundingClientRect()) } : null; }); }
  async shot(clip) { return png(await this.page.screenshot({ clip, animations: 'allow', caret: 'hide' })); }
  close(bad) { if (bad || !this.ctx) { this.keep.b = null; return this.browser.close().catch(() => {}); } return this.ctx.close().catch(() => {}); }
}
const act = { assign: (c, b) => [[`assign:${c}:${b}`], [`assign:${c}:${b}`]] };
const J = (name, k) => { const [a, ...r] = name.split(':'); return [[name], [[{ 'power-up': 'powerUp', 'power-down': 'powerDown' }[a] || a, ...r].join(':')]]; };

// ---------------------------------------------------------------- pictures
function png(buf) {
  let o = 8, w, h, ct, id = []; while (o < buf.length) { const n = buf.readUInt32BE(o), t = buf.toString('latin1', o + 4, o + 8), d = buf.subarray(o + 8, o + 8 + n); if (t === 'IHDR') { w = d.readUInt32BE(0); h = d.readUInt32BE(4); ct = d[9]; } if (t === 'IDAT') id.push(d); o += 12 + n; }
  const c = ct === 6 ? 4 : 3, raw = zlib.inflateSync(Buffer.concat(id)), st = w * c, px = Buffer.alloc(st * h);
  for (let y = 0; y < h; y++) { const f = raw[y * (st + 1)]; for (let x = 0; x < st; x++) { const v = raw[y * (st + 1) + 1 + x], a = x >= c ? px[y * st + x - c] : 0, b = y ? px[(y - 1) * st + x] : 0, q = x >= c && y ? px[(y - 1) * st + x - c] : 0; let p = 0; if (f === 1) p = a; else if (f === 2) p = b; else if (f === 3) p = (a + b) >> 1; else if (f === 4) { const e = a + b - q, i = Math.abs(e - a), j = Math.abs(e - b), k = Math.abs(e - q); p = i <= j && i <= k ? a : j <= k ? b : q; } px[y * st + x] = (v + p) & 255; } }
  return { w, h, at: (x, y) => { const i = y * st + x * c; return [px[i], px[i + 1], px[i + 2]]; } };
}
const lin = v => (v /= 255) <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4;
const lum = p => 0.2126 * lin(p[0]) + 0.7152 * lin(p[1]) + 0.0722 * lin(p[2]);
const con = (a, b) => { const x = lum(a), y = lum(b); return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05); };
const changed = (a, b, need) => { let n = 0; for (let y = 0; y < Math.min(a.h, b.h); y += 2) for (let x = 0; x < Math.min(a.w, b.w); x += 2) if (con(a.at(x, y), b.at(x, y)) >= need) n++; return n * 4 / (a.w * a.h); };

// ---------------------------------------------------------------- the jobs
const jobs = [];
const job = (part, name, cfg, run, limit = 200) => jobs.push({ part, name, cfg, run, limit });
const ramp = (v, full, none) => Math.max(0, Math.min(1, (none - v) / (none - full)));

async function goals(s, mode, part, list, tag, w = 1) {
  for (const [label, steps, weight, budget = 12] of list) {
    let ok = true, presses = 0, why = '';
    for (const st of steps) { if (typeof st === 'function') { await st(s); continue; } const r = await s.job(mode, st[0], st[1]); presses += r.presses; if (!r.ok) { ok = false; why = 'failed at ' + st[0][0] + ' ' + r.log.join(','); break; } }
    const quick = mode === 'pad' ? ramp(presses, budget, budget * 2.5) : 1;
    note(part, `${tag}: ${label}`, ok ? 0.4 + 0.6 * quick : 0, weight * w, ok ? `${presses} presses` : why);
  }
}
const leakTeam = (b, crew) => [crew.map(c => `assign:${c}:${b}`), crew.map(c => `assign:${c}:${b}`)];
// A whole shift: a plan to carry out, alarms that interrupt it, and a clock that moves one second for every press or swipe.
const shiftWork = () => ({
  shift: mk([{ at: 5, kind: 'leak', bay: 'k6', time: 60 }, { at: 16, kind: 'heat', bay: 'k4', time: 60 }, { at: 27, kind: 'leak', bay: 'k8', time: 60 }, { at: 38, kind: 'tired', crew: 'viggo' }, { at: 44, kind: 'leak', bay: 'k3', time: 60 }], { length: 3000 }),
  plan: [J('power-down:k1'), J('power-up:k5'), act.assign('zeb', 'k7'), J('harvest:k2'), J('ship:m1'), J('seal:k7'), J('undo'), act.assign('viggo', 'rest'), J('power-down:k5'), J('power-up:k2'), J('power-up:k2'), act.assign('una', 'k2')]
});
const otherWork = () => ({
  shift: mk([{ at: 3, kind: 'heat', bay: 'k8', time: 60 }, { at: 14, kind: 'leak', bay: 'k3', time: 60 }, { at: 25, kind: 'tired', crew: 'xander' }, { at: 33, kind: 'leak', bay: 'k7', time: 60 }, { at: 47, kind: 'leak', bay: 'k2', time: 60 }], { length: 3000 }),
  plan: [act.assign('yara', 'k6'), J('power-down:k4'), J('power-up:k7'), J('ship:m1'), J('harvest:k2'), J('seal:k5'), J('undo'), act.assign('xander', 'rest'), J('power-down:k6'), J('power-down:k6'), J('power-up:k1'), act.assign('zeb', 'k4')]
});
for (const [mode, cfg, , tag] of [['pad', { size: [1920, 1080], pad: 0 }, 0, 'pad on a television'], ['pad', { size: [1280, 720], pad: 0, text: 1.5, lang: 'xx' }, 0, 'pad with large, long text'], ['touch', { size: [360, 640], touch: 1 }, 0, 'phone upright'], ['touch', { size: [640, 360], touch: 1, lang: 'xx' }, 0, 'phone sideways, long text']]) {
  const W = cfg.lang ? otherWork() : shiftWork();
  job('shift', tag, { ...cfg, awake: true, shift: W.shift }, async s => {
    let cost = 0, n = 0, bad = 0; const fixed = new Set(), log = []; const plan = [...W.plan];
    const doJob = async (j, max = 40) => { const r = await s.job(mode, j[0], j[1]); const c = r.ok ? Math.min(max, r.presses) : max; cost += c; n++; if (!r.ok) bad++; log.push(j[0][0] + ' ' + (r.ok ? c : 'failed')); await s.step(Math.max(1, Math.round(c))); return r.ok; };
    for (let turn = 0; turn < 40; turn++) {
      const st = await s.state(), a = st.alerts.filter(a => a.urgent && !fixed.has(a.id)).sort((x, y) => x.secondsLeft - y.secondsLeft)[0];
      if (a) {
        fixed.add(a.id); const b = st.bays.find(b => b.id === a.bay);
        if (a.kind === 'leak') { if (!b.crew.length) await doJob(leakTeam(b.id, st.crew.filter(c => !st.alerts.some(x => x.kind === 'leak' && x.bay === c.bay)).map(c => c.id))); await doJob(J('repair:' + b.id)); }
        else for (let i = b.power; i > 1; i--) await doJob(J('power-down:' + b.id));
        continue;
      }
      if (plan.length) { await doJob(plan.shift()); continue; }
      if (st.timeLeft > 3000 - 46) { await s.step(3); continue; }
      break;
    }
    const lost = (await s.state()).bays.filter(b => b.status === 'flooded').length, mean = (cost + lost * 25) / Math.max(1, n);
    note('shift', tag, mode === 'pad' ? ramp(mean, 1.8, 4) : ramp(mean, 1, 2.2), 1, `${mean.toFixed(1)} presses a job over ${n} jobs, ${bad} failed, ${lost} flooded. ${log.join(', ')}`);
  }, 500);
}
// ---------------------------------------------------------------- graded measures: how good, not only whether
const freeCrew = st => {
  const worn = st.alerts.filter(a => a.kind === 'tired').map(a => a.crew), hot = st.bays.filter(b => ['leak', 'heat'].includes(b.status)).map(b => b.id);
  const a = st.crew.filter(c => !c.bay && !worn.includes(c.id)), b = st.crew.filter(c => c.bay && !hot.includes(c.bay) && !worn.includes(c.id)); return (a.length ? a : b.length ? b : st.crew).map(c => c.id);
};
const IDEAL = { pad: { leak: 4, patch: 2, heat: n => n + 1, plan: 2.4 }, keys: { leak: 4, patch: 2, heat: n => n + 1, plan: 2.4 }, touch: { leak: 2, patch: 1, heat: n => n, plan: 1.2 } };
// Players have their own mind: the ripest crop first, unless another bay is about to go, and a person of their own choosing.
const mine = st => { const l = st.alerts.filter(a => a.urgent).sort((x, y) => x.secondsLeft - y.secondsLeft); if (!l.length) return null; return l[0].secondsLeft < 14 ? l[0] : [...l].sort((x, y) => st.bays.find(b => b.id === y.bay).growth - st.bays.find(b => b.id === x.bay).growth)[0]; };
const pick = (st, bay) => { const f = freeCrew(st).filter(c => st.crew.find(x => x.id === c).bay !== bay); return f[(bay.charCodeAt(1) * 7 + 3) % f.length]; };
// Whatever it takes to end one alarm. Returns presses.
async function endAlarm(s, mode, id, tick, log) {
  let sum = 0;
  for (let i = 0; i < 6; i++) {
    const st = await s.state(), a = st.alerts.find(a => a.id === id); if (!a) return { ok: true, sum };
    const b = st.bays.find(b => b.id === a.bay); let names, expect;
    if (a.kind === 'heat') [names, expect] = J('power-down:' + b.id); else if (b.crew.length) [names, expect] = J('repair:' + b.id); else { names = [`assign:${pick(st, b.id)}:${b.id}`]; expect = names; }
    const r = await s.job(mode, names, expect), c = r.ok ? Math.min(30, r.presses) : 30; sum += c; log.push(names[0] + ' ' + (r.ok ? c : 'failed')); await tick(c); if (!r.ok) return { ok: false, sum };
  }
  return { ok: false, sum };
}
// Everything at once: 8 bays, 6 crew, 5 alerts, then a second wave. One second for each press, one more to think.
const rush = () => ({
  shift: mk([{ at: 2, kind: 'tired', crew: 'zeb' }, { at: 3, kind: 'heat', bay: 'k4', time: 46 }, { at: 4, kind: 'leak', bay: 'k6', time: 34 }, { at: 5, kind: 'leak', bay: 'k3', time: 24 }, { at: 6, kind: 'leak', bay: 'k8', time: 52 },
    { at: 40, kind: 'leak', bay: 'k5', time: 30 }, { at: 41, kind: 'heat', bay: 'k1', time: 24 }, { at: 43, kind: 'leak', bay: 'k7', time: 40 }], { length: 3000, oxygen: 100 }),
  plan: [J('harvest:k2'), J('power-up:k5'), J('ship:m1'), act.assign('una', 'k2'), J('power-up:k7')]
});
for (const [mode, cfg, tag] of [['pad', { size: [1920, 1080], pad: 0 }, 'pad, television'], ['touch', { size: [390, 780], touch: 1 }, 'phone'], ['keys', { size: [1280, 720], lang: 'xx' }, 'keyboard, long text']]) {
  const W = rush();
  job('rush', tag, { ...cfg, awake: true, shift: W.shift }, async s => {
    const plan = [...W.plan], came = new Map(), gone = new Map(), log = []; let t = 0, planned = 0;
    const tick = async c => { for (let i = 0; i < Math.round(c) + 1; i++) { await s.ev(() => { if (game.state.phase === 'paused') game.pause(false); game.step(1); }); t++; for (const a of (await s.state()).alerts) if (a.urgent && !came.has(a.id)) came.set(a.id, { t, left: a.secondsLeft, bay: a.bay }); } await s.settle(30); };
    await tick(5);
    while (t < 110) {
      const st = await s.state(), a = mine(st);
      if (a) { const b = st.bays.find(b => b.id === a.bay), [names, expect] = a.kind === 'heat' ? J('power-down:' + b.id) : b.crew.length ? J('repair:' + b.id) : act.assign(pick(st, b.id), b.id); const r = await s.job(mode, names, expect); log.push(names[0] + ' ' + (r.ok ? r.presses : 'failed')); if (!(await s.state()).alerts.some(x => x.id === a.id)) gone.set(a.id, t); await tick(r.ok ? Math.min(30, r.presses) : 30); continue; }
      if (plan.length) { const j = plan.shift(), r = await s.job(mode, ...j); log.push(j[0][0] + ' ' + (r.ok ? r.presses : 'failed')); await tick(r.ok ? Math.min(30, r.presses) : 30); if (r.ok) planned = t; else planned = 110; continue; }
      if (t > 48) break; await tick(1);
    }
    const st = await s.state(), waits = [...came].map(([id, c]) => gone.has(id) ? 1 - (gone.get(id) - c.t) / c.left : 0), calm = waits.reduce((a, b) => a + b, 0) / 7, done = plan.length ? 110 : planned || 110, best = mode === 'touch' ? 0.84 : 0.74, by = mode === 'touch' ? 58 : 66;
    note('rush', 'alarms ended with time to spare, ' + tag, ramp(-calm, -best, mode === 'touch' ? -0.5 : -0.4), 2, `${[...gone].length} of ${came.size} saved, ${Math.round(calm * 100)}% of the time left on average. ${log.join(', ')}`);
    note('rush', 'plans finished as well, ' + tag, ramp(done, by, 92), 1, `after ${done} seconds`);
  }, 500);
}
// From the alarm to the right action, wherever the player happens to be.
for (const [mode, cfg, tag] of [['pad', { size: [1280, 720], pad: 0 }, 'pad'], ['keys', { size: [1366, 768], lang: 'xx' }, 'keyboard, long text'], ['touch', { size: [360, 640], touch: 1, text: 1.5 }, 'phone, large text']]) job('react', tag, { ...cfg, awake: true, shift: mk([{ at: 2, kind: 'tired', crew: 'wren' }, { at: 10, kind: 'leak', bay: 'k3', time: 200 }, { at: 20, kind: 'leak', bay: 'k7', time: 200 }, { at: 30, kind: 'heat', bay: 'k6', time: 200 }, { at: 40, kind: 'leak', bay: 'k1', time: 150 }, { at: 40, kind: 'heat', bay: 'k8', time: 60 }], { length: 3000, oxygen: 100 }) }, async s => {
  const I = IDEAL[mode], log = []; let t = 0; const none = async () => {}; const to = async n => { while (t < n) { await s.ev(() => { if (game.state.phase === 'paused') game.pause(false); game.step(1); }); t++; } await s.settle(40); };
  const each = async (name, ids) => { let sum = 0, ideal = 0, ok = true; for (const a of ids) { const st = await s.state(), x = st.alerts.find(q => q.id === a), b = st.bays.find(b => b.id === x.bay); ideal += x.kind === 'heat' ? I.heat(b.power - 1) : b.crew.length ? I.patch : I.leak; const r = await endAlarm(s, mode, a, none, log); sum += r.sum; ok &&= r.ok; } note('react', `${name}, ${tag}`, ok && ideal ? ramp(sum / ideal, 1, 2.4) : 0, 1, `${sum} presses, ideal ${ideal}. ${log.splice(0).join(', ')}`); };
  const ids = async () => (await s.state()).alerts.filter(a => a.urgent).sort((a, b) => a.secondsLeft - b.secondsLeft).map(a => a.id);
  await to(3); await s.reach(mode, ['power-up:k8']); await to(10); await each('while changing power far away', await ids());
  await s.reach(mode, ['assign:xander:k5']); await to(20); await each('while choosing who goes elsewhere', await ids());
  await s.reach(mode, ['ship:m1']); await to(30); await each('while looking at the orders', await ids());
  await to(40); await each('two at once', await ids());
}, 400);
// A slip, noticed at once or a little later.
for (const [mode, cfg, tag] of [['pad', { size: [1280, 720], pad: 0, lang: 'xx' }, 'pad, long text'], ['touch', { size: [640, 360], touch: 1 }, 'phone sideways']]) job('recover', tag, { ...cfg, awake: true, shift: mk([{ at: 30, kind: 'leak', bay: 'k6', time: 200 }], { length: 3000, power: 16 }) }, async s => {
  const full = mode === 'touch' ? 1 : 2, none = mode === 'touch' ? 3 : 5; const put = (name, r, k = 1) => note('recover', `${name}, ${tag}`, r.ok ? ramp(r.presses, full * k, none * k) : 0, 1, r.ok ? r.presses + ' presses' : 'failed ' + (r.log || ''));
  await s.step(2); await s.job(mode, ...J('seal:k4')); await s.step(1); put('sealed the wrong bay', await s.job(mode, ...J('undo')));
  const w = await s.job(mode, ...act.assign('viggo', 'k7')); if (DETAIL) console.error('slip', w); await s.step(28); const log = [], id = (await s.state()).alerts.find(a => a.kind === 'leak')?.id; await endAlarm(s, mode, id, async () => {}, log); put('sent the wrong person, noticed after an alarm', await s.job(mode, ...act.assign('viggo', 'k1')), 2);
  await s.job(mode, ...J('power-up:k5')); await s.step(1); put('gave power to the wrong bay', await s.job(mode, ['undo', 'power-down:k5'], ['undo', 'powerDown:k5']));
  await s.job(mode, ...J('harvest:k2')); await s.step(1); await s.job(mode, ...J('power-down:k1')); await s.step(1); const a = await s.job(mode, ['undo'], ['undo']), b = await s.job(mode, ['undo'], ['undo']); put('took back two steps', { ok: a.ok && b.ok, presses: a.presses + b.presses }, 1.5);
}, 400);

job('pad', 'pad habits', { size: [1280, 720], pad: 0, shift: six([]) }, async s => {
  const r = await s.reach('pad', ['power-down:s']); if (!r.ok) return note('pad', 'one hold of A is one press; a worn stick does nothing', 0, 1.5, 'cannot reach a control');
  const f = await s.focused(); await s.settle(900); const g = await s.focused();
  await s.ev(() => __h.press(0, 900)); const n = await s.ev(() => __log.length);
  await s.reach('pad', ['power-down:c']); const a = await s.focused(); await s.ev(async () => { const p = __pad; const w = [...p.x]; p.x = [-0.95, 0.05, 0, 0]; await __h.settle(140); p.x = [0.12, 0.9, 0, 0]; await __h.settle(140); p.x = w; await __h.settle(80); }); const b = await s.focused();
  note('pad', 'worn stick does nothing', f && g && f.sig === g.sig ? 1 : 0, 0.7); note('pad', 'one hold of A is one press', n === 1 ? 1 : 0, 0.8, n + ' actions'); note('pad', 'left stick moves the selection', a && b && a.sig !== b.sig ? 1 : 0, 0.7);
});

job('keys', 'keyboard, laptop', { size: [1366, 768], shift: mk([{ at: 3, kind: 'leak', bay: 'k3', time: 400 }]) }, async s => {
  await goals(s, 'keys', 'keys', [
    ['patch a leak', [x => x.step(3), act.assign('wren', 'k3'), x => x.step(1), J('repair:k3')], 3], ['harvest', [J('harvest:k2')], 1], ['power', [J('power-down:k7'), J('power-up:k5')], 1.5], ['seal and undo', [J('seal:k8'), J('undo')], 1.5], ['ship', [J('ship:m1')], 1]
  ], 'laptop');
}, 300);
job('keys', 'keyboard, large text in a small window', { size: [900, 600], text: 2, lang: 'xx', shift: six([{ at: 3, kind: 'leak', bay: 'e', time: 400 }]) }, async s => {
  await goals(s, 'keys', 'keys', [['patch a leak', [x => x.step(3), act.assign('quill', 'e'), x => x.step(1), J('repair:e')], 2], ['pause and resume', [[['pause'], ['pause:true']], [['pause'], ['pause:false']]], 1], ['ship', [J('ship:r1')], 1]], 'large text');
}, 300);
job('keys', 'names for screen readers', { size: [1280, 720], shift: mk([{ at: 3, kind: 'leak', bay: 'k3', time: 400 }]) }, async s => {
  await s.step(3); const cdp = await s.ctx.newCDPSession(s.page); const { root } = await cdp.send('DOM.getDocument', { depth: 0 });
  const st = await s.state(); let ok = 0, n = 0, miss = []; const roles = new Set(['button', 'link', 'menuitem', 'menuitemradio', 'menuitemcheckbox', 'option', 'radio', 'checkbox', 'switch', 'tab', 'gridcell', 'treeitem']);
  const { nodeIds } = await cdp.send('DOM.querySelectorAll', { nodeId: root.nodeId, selector: '[data-control]' });
  for (const id of nodeIds.slice(0, 90)) {
    const at = (await cdp.send('DOM.getAttributes', { nodeId: id })).attributes, c = at[at.indexOf('data-control') + 1];
    const ax = (await cdp.send('Accessibility.getPartialAXTree', { nodeId: id, fetchRelatives: false })).nodes[0]; if (!ax || ax.ignored) continue;
    n++; const nm = (ax.name?.value || '').replace(/\s+/g, ' '), q = c.split(':'), thing = [...st.bays, ...st.orders.map(o => ({ id: o.id, name: o.to }))].filter(x => q.slice(1).includes(x.id)).map(x => x.name), who = st.crew.filter(x => q[1] === x.id && q[0] === 'assign').map(x => x.name);
    if (roles.has(ax.role?.value) && nm.length > 1 && [...thing, ...who].every(x => nm.includes(x))) ok++; else miss.push(c + '=' + (ax.role?.value) + ' "' + nm + '"');
  }
  note('keys', 'every control has a role and a name that makes sense alone', n >= 10 ? (ok / n) ** 2 : 0, 2.5, `${ok} of ${n}. ${miss.slice(0, 3).join('; ')}`);
});

for (const [tag, cfg, sh] of [['phone upright', { size: [360, 640], touch: 1, lang: 'xx' }, 0], ['phone sideways', { size: [640, 360], touch: 1, text: 1.5 }, 1]]) job('touch', tag, { ...cfg, shift: sh ? six([{ at: 3, kind: 'leak', bay: 'f', time: 400 }]) : mk([{ at: 3, kind: 'leak', bay: 'k7', time: 400 }]) }, async s => {
  await goals(s, 'touch', 'touch', sh ? [['patch a leak', [x => x.step(3), act.assign('pia', 'f'), J('repair:f')], 2], ['harvest', [J('harvest:w')], 1], ['seal and undo', [J('seal:c'), J('undo')], 1], ['pause', [[['pause'], ['pause:true']]], 1]]
    : [['patch a leak', [x => x.step(3), act.assign('yara', 'k7'), J('repair:k7')], 2], ['power', [J('power-down:k1'), J('power-up:k3')], 1], ['ship', [J('ship:m1')], 1], ['send to bunks', [act.assign('xander', 'rest')], 1]], tag);
});
job('touch', 'presses while things happen', { size: [1280, 720], shift: mk([{ at: 5, kind: 'leak', bay: 'k5', time: 90 }, { at: 9, kind: 'tired', crew: 'una' }, { at: 14, kind: 'heat', bay: 'k6', time: 30 }]) }, async s => {
  await s.step(3); let ok = 0; const seen = [];
  for (const [c, n, e] of [['power-down:k7', 1, 'powerDown:k7'], ['power-up:k1', 1, 'powerUp:k1'], ['harvest:k2', 1, 'harvest:k2'], ['power-down:k8', 4, 'powerDown:k8'], ['power-down:k6', 5, 'powerDown:k6'], ['power-up:k3', 1, 'powerUp:k3']]) {
    const had = await s.ev(() => __log.length), p = (await s.reach('mouse', [c])).p; if (!p) { seen.push(c + ' unreachable'); continue; }
    await s.page.mouse.move(p.x, p.y); await s.page.mouse.down(); await s.step(n); await s.page.mouse.up(); await s.settle(60);
    const l = (await s.ev(n => __log.slice(n), had)).map(x => [x.k, ...x.a].join(':')); if (l.length === 1 && l[0] === e) ok++; else seen.push(c + ' -> ' + (l.join(',') || 'nothing'));
  }
  note('touch', 'mouse presses that overlap an update count once', ok / 6, 2.5, seen.join('; '));
});
job('touch', 'taps while things happen', { size: [390, 700], touch: 1, shift: six([{ at: 4, kind: 'leak', bay: 'd', time: 90 }, { at: 6, kind: 'leak', bay: 'c', time: 30 }]) }, async s => {
  await s.step(2); const cdp = await s.ctx.newCDPSession(s.page); let ok = 0; const seen = [];
  for (const [c, e] of [['power-down:s', 'powerDown:s'], ['power-up:e', 'powerUp:e'], ['harvest:w', 'harvest:w'], ['power-up:f', 'powerUp:f']]) {
    const had = await s.ev(() => __log.length), p = (await s.reach('touch', [c])).p; if (!p) { seen.push(c + ' unreachable'); continue; }
    await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: p.x, y: p.y }] }); await s.step(1); await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] }); await s.settle(80);
    const l = (await s.ev(n => __log.slice(n), had)).map(x => [x.k, ...x.a].join(':')); if (l.length === 1 && l[0] === e) ok++; else seen.push(c + ' -> ' + (l.join(',') || 'nothing'));
  }
  note('touch', 'taps that overlap an update count once', ok / 4, 2.5, seen.join('; '));
});
for (const cfg of [{ size: [360, 640], touch: 1 }, { size: [640, 360], touch: 1, lang: 'xx' }, { size: [1280, 720], lang: 'xx' }]) job('touch', 'nothing jumps ' + cfg.size.join('x'), { ...cfg, shift: six([{ at: 2, kind: 'tired', crew: 'pia' }, { at: 4, kind: 'leak', bay: 'f', time: 80 }, { at: 6, kind: 'heat', bay: 's', time: 40 }]) }, async s => {
  await s.step(1); const p = await s.ev(n => __h.tapPoint(n, false) .then(p => p || __h.tapPoint(n, true)), ['power-up:e']); if (!p) return note('touch', 'controls stay put, ' + cfg.size.join('x'), 0, 1.5, 'no control to watch');
  let n = 0, still = 0, worst = 0;
  for (const k of [1, 2, 2]) {
    const a = await s.ev(() => __h.rects()); await s.step(k); const b = await s.ev(() => __h.rects());
    for (const x of a) { if (x.on < 0.6) continue; const m = b.filter(y => y.k === x.k).map(y => Math.max(Math.abs(y.x - x.x), Math.abs(y.y - x.y))); if (m.length < a.filter(y => y.k === x.k).length) continue; const d = Math.min(...m), y = b.find(y => y.k === x.k && Math.max(Math.abs(y.x - x.x), Math.abs(y.y - x.y)) === d); n++; worst = Math.max(worst, d); if (d <= 3 && y.on >= 0.6) still++; }
  }
  note('touch', 'controls stay put and uncovered when alarms arrive, ' + cfg.size.join('x'), n ? Math.max(0, (still / n - 0.4) / 0.6) : 0, 1.5, `${still} of ${n}, furthest ${Math.round(worst)} px`);
});

// ---- selection
async function ring(s, mode, tag, w) {
  let ok = 0, n = 0; const low = [];
  for (const c of ['power-up:k4', 'power-down:k6', 'harvest:k2', 'pause']) {
    if (!(await s.reach(mode, [c])).ok) { n++; low.push(c + ' unreachable'); continue; }
    n++; const f = await s.focused(); if (!f) continue; await s.settle(350);
    const [x, y, w, h] = f.r, cl = { x: Math.max(0, Math.floor(x - 8)), y: Math.max(0, Math.floor(y - 8)) }; cl.width = Math.min(s.cfg.size[0] - cl.x, Math.ceil(w + 16)); cl.height = Math.min(s.cfg.size[1] - cl.y, Math.ceil(h + 16));
    const a = await s.shot(cl); let moved = false; for (const k of ['R', 'D', 'U', 'L', ...(mode === 'keys' ? ['T'] : [])]) { await s.key(mode, k); const g = await s.focused(); if (g && g.sig !== f.sig) { moved = true; break; } }
    const r2 = await s.ev(c => { const e = __h.controls([c]).find(e => e !== document.activeElement); const r = e?.getBoundingClientRect(); return r && [r.left, r.top]; }, c); await s.settle(350);
    if (!moved || !r2) { low.push(c + ' ?'); continue; }
    const dx = Math.round(r2[0] - x), dy = Math.round(r2[1] - y), c2 = { ...cl, x: cl.x + dx, y: cl.y + dy }; if (c2.x < 0 || c2.y < 0 || c2.y + c2.height > s.cfg.size[1]) { n--; continue; }
    const b = await s.shot(c2); let px = 0; for (let j = 0; j < Math.min(a.h, b.h); j++) for (let i = 0; i < Math.min(a.w, b.w); i++) if (con(a.at(i, j), b.at(i, j)) >= 3) px++;
    const q = px / (2 * (w + h)); if (q >= 1.6) ok++; else { ok += q / 3.2; low.push(`${c} ${q.toFixed(1)}`); if (process.env.DBG) console.error(c, f, cl, r2, c2); }
  }
  note('focus', 'selection mark is easy to see, ' + tag, n ? ok / n : 0, w, low.join('; '));
}
job('focus', 'ring keyboard', { size: [1280, 720], shift: mk([]) }, s => ring(s, 'keys', 'keyboard', 1.2), 120);
job('focus', 'ring pad after mouse', { size: [1280, 720], pad: 0, shift: mk([]) }, async s => { const { p } = await s.reach('mouse', ['power-down:k5']); if (p) { await s.page.mouse.click(p.x, p.y); await s.settle(60); } await ring(s, 'pad', 'pad straight after the mouse', 1.8); }, 300);
for (const cfg of [{ size: [360, 640], text: 2, lang: 'xx' }, { size: [640, 360], text: 1.5 }]) job('focus', 'uncovered ' + cfg.size.join('x'), { ...cfg, shift: mk([{ at: 2, kind: 'leak', bay: 'k2', time: 200 }, { at: 3, kind: 'heat', bay: 'k8', time: 300 }]) }, async s => {
  await s.step(3); let ok = 0, n = 0; const seen = new Set();
  for (const k of [...Array(26).fill('T'), ...Array(8).fill('S'), ...Array(12).fill('D')]) { await s.key('keys', k); const f = await s.focused(); if (!f && k !== 'D') continue; /* Tab went to the browser itself */ n++; if (!f) continue; seen.add(f.sig); if (f.shown >= 0.65) ok++; }
  note('focus', 'selected control is on screen and uncovered, ' + cfg.size.join('x'), Math.max(0, (ok / n - 0.6) / 0.4) * Math.min(1, seen.size / 10), 1.5, `${ok} of ${n} stops`);
});
for (const mode of ['keys', 'pad']) job('focus', 'never lost, ' + mode, { size: mode === 'keys' ? [1280, 720] : [1024, 600], text: mode === 'keys' ? 1 : 1.5, pad: mode === 'pad' ? 1 : null, shift: mk([{ at: 6, kind: 'leak', bay: 'k5', time: 500 }, { at: 9, kind: 'leak', bay: 'k3', time: 12 }, { at: 11, kind: 'tired', crew: 'una' }], { length: 900 }) }, async s => {
  const diag = Math.hypot(...s.cfg.size), res = [];
  const check = async (name, control, change) => {
    const r = await s.reach(mode, [control]); if (!r.ok) { res.push([name, 0, 'cannot reach ' + control]); return; }
    const a = await s.focused(); await change(); await s.settle(80); const b = await s.focused();
    const still = await s.ev(c => __h.controls([c]).length, control);
    if (!b || b.shown < 0.6) return void res.push([name, 0, b ? 'covered or off screen' : 'selection gone']);
    if (still) return void res.push([name, b.control === control ? 1 : 0, b.control === control ? '' : 'moved to ' + (b.control || 'something else')]);
    const d = Math.hypot(a.r[0] + a.r[2] / 2 - b.r[0] - b.r[2] / 2, a.r[1] + a.r[3] / 2 - b.r[1] - b.r[3] / 2) / diag; const near = d < 0.3 || r.opened || (b.control && s.been.has(b.control)); /* back to where the player was is sensible too */ res.push([name, near ? 1 : 0.4, near ? '' : 'jumped far away']);
  };
  await check('a few seconds pass', 'power-up:k7', () => s.step(3));
  await check('an alarm arrives', 'power-down:k8', () => s.step(3));
  await check('harvest, and the button has done its job', 'harvest:k2', () => s.key(mode, 'A'));
  await check('undo, and there is nothing more to undo', 'undo', () => s.key(mode, 'A'));
  await check('ship, and the order is gone', 'ship:m1', () => s.key(mode, 'A'));
  await check('another alarm', 'power-up:k6', () => s.step(3));
  await check('the bay floods while selected', 'power-down:k3', () => s.step(14));
  await check('text size changes', 'power-up:k6', () => s.ev(() => game.setSettings({ textScale: 2 })));
  await s.ev(() => game.setSettings({ textScale: 1 }));
  const opened = await s.ev(() => __h.openers(['assign:wren:k7']).length && !__h.controls(['assign:wren:k7']).length);
  if (opened) { await s.activate(mode, ['assign:wren:k7'], true); const f = await s.focused(); await s.step(1); const f2 = await s.focused(); await s.key(mode, 'B'); await s.settle(60); const g = await s.focused(); res.push(['open and go back', f && f2 && g && f.sig === f2.sig && f.shown > 0.6 && g.shown > 0.6 ? 1 : 0, '']); }
  note('focus', 'selection survives, ' + (mode === 'pad' ? 'pad' : 'keyboard'), (res.reduce((n, r) => n + r[1], 0) / res.length) ** 1.5, 4, res.filter(r => r[1] < 1).map(r => r[0] + ': ' + r[2]).join('; '));
}, 340);

// A more pressing alarm lands while the answer to the first one is selected or held down.
job('focus', 'alarm overtakes', { size: [1280, 720], pad: 0, shift: mk([{ at: 2, kind: 'leak', bay: 'k4', time: 300 }, { at: 4, kind: 'leak', bay: 'k8', time: 40 }, { at: 6, kind: 'heat', bay: 'k6', time: 20 }]) }, async s => {
  await s.step(2); let ok = 0; const why = [];
  let r = await s.reach('pad', ['repair:k4']); await s.step(2); let f = await s.focused(); if (r.ok && f && f.control === 'repair:k4') ok++; else why.push('selected repair:k4, then on ' + (f && f.control));
  await s.key('pad', 'A'); await s.settle(60); const l = await s.ev(() => __log.map(x => [x.k, ...x.a].join(':'))); if (r.ok && l.length === 1 && l[0] === 'repair:k4') ok++; else why.push('A did ' + l.join(','));
  let g = await s.reach('pad', ['repair:k8']); await s.step(2); f = await s.focused(); if (g.ok && f && f.control === 'repair:k8' && f.shown > 0.6) ok++; else why.push('selected repair:k8, then on ' + (f && f.control));
  note('focus', 'a new alarm does not change what is selected', ok / 3, 2, why.join('; '));
});
job('touch', 'alarm overtakes finger', { size: [390, 780], touch: 1, shift: mk([{ at: 2, kind: 'leak', bay: 'k4', time: 300 }, { at: 4, kind: 'leak', bay: 'k8', time: 40 }]) }, async s => {
  await s.step(2); const cdp = await s.ctx.newCDPSession(s.page), p = (await s.reach('touch', ['repair:k4'])).p;
  if (!p) return note('touch', 'a new alarm under the finger does not change the press', 0, 1.5, 'cannot reach repair');
  await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: p.x, y: p.y }] }); await s.step(2); await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] }); await s.settle(80);
  const l = await s.ev(() => __log.map(x => [x.k, ...x.a].join(':'))); note('touch', 'a new alarm under the finger does not change the press', l.length === 1 && l[0] === 'repair:k4' ? 1 : 0, 1.5, 'did ' + (l.join(',') || 'nothing'));
});
job('focus', 'turning the phone', { size: [360, 640], text: 1.5, lang: 'xx', pad: 0, shift: mk([{ at: 2, kind: 'leak', bay: 'k4', time: 300 }]) }, async s => {
  await s.step(2); const r = await s.reach('pad', ['power-up:k7']); let ok = 0;
  for (const [width, height] of [[640, 360], [360, 640]]) { await s.page.setViewportSize({ width, height }); await s.ev(w => { __wanted = w; }, width); await s.settle(200); await s.step(1); const f = await s.focused(), c = await s.ev(() => __h.critical()); if (r.ok && f && f.shown > 0.6 && c.oxy > 0.98 && c.alert > 0.98) ok++; }
  note('focus', 'turning the phone keeps selection and alarm in view', ok / 2, 1, '');
});

// ---- urgent alerts
const storm = [{ at: 2, kind: 'tired', crew: 'una' }, { at: 3, kind: 'heat', bay: 'k6', time: 95 }, { at: 5, kind: 'leak', bay: 'k4', time: 70 }, { at: 8, kind: 'leak', bay: 'k8', time: 31 }];
for (const cfg of [{ size: [360, 640], touch: 1 }, { size: [360, 640], touch: 1, text: 2, lang: 'xx' }, { size: [640, 360], touch: 1, text: 2, lang: 'xx' }, { size: [1280, 720], text: 1.5, lang: 'xx' }]) {
  const tag = cfg.size.join('x') + (cfg.text ? ` text ${cfg.text}` : '') + (cfg.lang ? ' long' : '');
  job('alarm', 'on show ' + tag, { ...cfg, shift: mk(storm) }, async s => {
    const res = []; const look = async name => { const c = await s.ev(() => __h.critical()); res.push([name, (c.oxy > 0.98 ? 0.4 : 0) + (c.alert > 0.98 ? 0.6 : 0)]); };
    await s.step(6); await s.ev(() => __h.scrollAll(1)); await s.settle(80); await look('scrolled down');
    await s.step(3); await look('a more pressing alarm took over'); await s.ev(() => __h.scrollAll(0.5)); await s.settle(80); await look('half way');
    const jobsLeft = await s.ev(() => __h.jobs()), pin = await s.ev(() => __h.pinned());
    const names = ['assign:wren:k2']; if (await s.ev(n => !__h.controls(n).length && __h.openers(n).length, names)) { const p = await s.ev(n => __h.tapPoint(n, true), names); if (p) { cfg.touch ? await s.page.touchscreen.tap(p.x, p.y) : await s.page.mouse.click(p.x, p.y); await s.settle(120); await look('window open'); } }
    await s.ev(() => __h.scrollAll(1)); await s.step(2); await look('end');
    const ok = res.reduce((n, r) => n + r[1], 0) / res.length;
    // Pinning only helps if there is still room to play.
    note('alarm', 'oxygen and most pressing alert readable, ' + tag, ok ** 1.5 * ramp(pin, 0.51, 0.8) * jobsLeft, 1.4, res.filter(r => r[1] < 1).map(r => r[0]).join('; ') + ` pinned ${Math.round(pin * 100)}%`);
  });
}
for (const cfg of [{ size: [1280, 720] }, { size: [390, 780], touch: 1 }]) job('alarm', 'noticed ' + cfg.size.join('x'), { ...cfg, calm: true, shift: mk([{ at: 3, kind: 'tired', crew: 'zeb' }, { at: 5, kind: 'leak', bay: 'k7', time: 60 }]) }, async s => {
  await s.step(2); const a = await s.shot(); await s.step(1); const b = await s.shot(); await s.step(1); const c = await s.shot(); await s.step(1); const d = await s.shot();
  const small = changed(a, b, 1.8), big = changed(c, d, 1.8), seen = (await s.ev(() => __h.critical())).alert > 0.98;
  note('alarm', 'urgent stands out in black and white, ' + cfg.size.join('x'), seen ? ramp(-big, -0.03, -0.004) * (big >= small * 1.5 ? 1 : 0.4) : 0, 1.3, `urgent changes ${(big * 100).toFixed(1)}% of the picture, a notice ${(small * 100).toFixed(1)}%`);
});
job('alarm', 'screen reader', { size: [1280, 720], shift: mk([{ at: 4, kind: 'leak', bay: 'k7', time: 80 }, { at: 24, kind: 'heat', bay: 'k6', time: 200 }]) }, async s => {
  await s.step(2); const take = () => s.ev(() => __say.splice(0)); await s.settle(200); await take(); const st = await s.state(), nm = id => st.bays.find(b => b.id === id).name;
  await s.step(1); const quiet = await take(); await s.step(1); await s.settle(400); const one = await take(); let during = 0; for (let i = 0; i < 16; i++) { await s.step(1); during += (await take()).length; }
  await s.step(4); await s.settle(400); const two = await take();
  const heard = l => l.some(x => x.text.includes(nm(l === one ? 'k7' : 'k6')));
  const told = (heard(one) ? 0.5 : 0) + (heard(two) ? 0.5 : 0);
  note('alarm', 'screen reader hears each alarm once', told * ramp(during, 2, 10), 2.4, `heard ${told * 2} of 2, ${during} repeats in 16 seconds`);
});

// ---- layout
for (const cfg of [{ size: [360, 640], touch: 1, text: 2, lang: 'xx' }, { size: [640, 360], touch: 1, text: 2, lang: 'xx' }, { size: [768, 1024], text: 2, lang: 'xx' }, { size: [1024, 640], text: 1.5, lang: 'xx' }, { size: [1920, 1080], text: 1.5 }]) {
  const tag = cfg.size.join('x') + ` text ${cfg.text || 1}` + (cfg.lang ? ' long' : ''), live = cfg.text === 2;
  job('layout', tag, { ...cfg, text: live ? 1 : cfg.text, shift: mk([...storm, { at: 9, kind: 'tired', crew: 'zeb' }]) }, async s => {
    await s.step(9); const one = await s.ev(p => __h.layout(p), PEOPLE); let l = one, grow = 1;
    if (live) {
      await s.ev(() => game.setSettings({ textScale: 2 })); await s.settle(200); l = await s.ev(p => __h.layout(p), PEOPLE);
      const k = Object.keys(one.fonts).filter(x => l.fonts[x]); grow = k.length ? k.filter(x => l.fonts[x] / one.fonts[x] >= 1.96).length / k.length : 0;
    }
    const req = await s.ev(() => __h.required()), there = req.filter(r => r.ok).length / req.length * await s.ev(() => __h.jobs());
    const bad = f => { const q = l.bad[f].length / Math.max(1, f === 'target' ? l.tn : l.n); return q === 0 ? 1 : Math.max(0, 0.6 - q * 6); };
    const side = l.side <= 2 ? 1 : 0, c = { sideways: side, cut: bad('cut'), overlap: bad('overlap'), size: Math.min(bad('small'), grow > 0.98 ? 1 : grow * 0.5), target: bad('target'), words: cfg.lang ? bad('english') : 1 };
    const v = (c.sideways * 1.5 + c.cut * 1.5 + c.overlap * 1 + c.size * 1.5 + c.target * 1 + c.words * 0.5) / 7;
    note('layout', tag, l.n < 25 ? 0 : v ** 2 * there ** 2, 1, Object.entries(c).filter(x => x[1] < 1).map(x => x[0] + ' ' + x[1].toFixed(2)).join(', ') + (l.bad.cut[0] ? ` cut: ${l.bad.cut.slice(0, 2)}` : '') + (l.bad.overlap[0] ? ` overlap: ${l.bad.overlap.slice(0, 2)}` : '') + (l.bad.english[0] ? ` not translated: ${l.bad.english.slice(0, 2)}` : '') + (l.bad.small[0] ? ` small: ${l.bad.small.slice(0, 2)}` : '') + (l.bad.target[0] ? ` target: ${l.bad.target.slice(0, 2)}` : '') + ` present ${there.toFixed(2)}`);
  });
}
for (const cfg of [{ size: [1280, 720], lang: 'xx' }, { size: [1920, 1080], lang: 'xx' }, { size: [2560, 1440] }]) job('overview', cfg.size.join('x') + (cfg.lang ? ' long' : ''), { ...cfg, shift: mk(storm) }, async s => {
  await s.step(9); const r = await s.ev(() => __h.required()), f = r.filter(x => x.ok && x.shown > 0.98).length / r.length, small = (await s.ev(p => __h.layout(p), PEOPLE)).bad.small.length;
  note('overview', cfg.size.join('x') + (cfg.lang ? ' long language' : ''), (f === 1 ? 1 : Math.max(0, f - 0.6) * 1.75) * (small ? 0.5 : 1), 1, `${r.filter(x => x.ok && x.shown > 0.98).length} of ${r.length} readouts in view` + (small ? ', some text too small' : ''));
});

for (const cfg of [{ size: [360, 640], touch: 1, lang: 'xx' }, { size: [640, 360], touch: 1, lang: 'xx' }]) job('overview', 'phone ' + cfg.size.join('x') + (cfg.lang ? ' long' : ''), { ...cfg, shift: mk(storm) }, async s => {
  await s.step(9); await s.ev(() => __h.scrollAll(0)); await s.settle(60); const r = (await s.ev(() => __h.required())).filter(x => /^(oxygen|alert:|bay-status|bay-growth)/.test(x.name)), k = r.filter(x => x.ok && x.shown > 0.98).length, small = (await s.ev(p => __h.layout(p), PEOPLE)).bad.small.length;
  note('overview', 'phone ' + cfg.size.join('x') + (cfg.lang ? ' long language' : ''), (k === r.length ? 1 : Math.max(0, k / r.length - 0.4)) * (small ? 0.5 : 1), 1, `${k} of ${r.length} readouts in view`);
});

// ---- contrast and calm
for (const [cfg, open] of [[{ size: [1280, 720] }, 0], [{ size: [390, 780], touch: 1 }, 1], [{ size: [1280, 900] }, 2]]) job('see', 'contrast ' + cfg.size.join('x') + open, { ...cfg, calm: true, shift: mk([...storm], open === 2 ? { oxygen: 2, bays: base8().bays } : {}) }, async s => {
  await s.step(open === 2 ? 6 : 9);
  if (open === 1) { const p = await s.ev(n => __h.tapPoint(n, true), ['assign:wren:k2']); if (p) await s.page.touchscreen.tap(p.x, p.y); } if (open === 2) await s.step(40); await s.settle(200);
  const list = await s.ev(() => __h.textRects(document.body).filter(([p, r]) => __h.vis(p) && r.top >= 0 && r.left >= 0 && r.bottom <= innerHeight && r.right <= innerWidth && __h.shown(p) > 0.95).map(([p, r]) => ({ t: p.textContent.trim().slice(0, 20), x: r.left, y: r.top, w: r.width, h: r.height }))), pic = await s.shot(); let ok = 0, n = 0; const low = [], dpr = pic.w / cfg.size[0];
  for (const r of list) {
    const m = new Map(); for (let y = Math.ceil(r.y * dpr); y < Math.floor((r.y + r.h) * dpr); y++) for (let x = Math.ceil(r.x * dpr); x < Math.floor((r.x + r.w) * dpr); x++) { const p = pic.at(x, y), k = p.join(); m.set(k, (m.get(k) || 0) + 1); }
    const e = [...m].sort((a, b) => b[1] - a[1]); if (e.length < 3) continue; const bg = e[0][0].split(',').map(Number); let best = 1; for (const [k, c] of e) if (c >= 2) best = Math.max(best, con(bg, k.split(',').map(Number))); n++; if (best >= 4.4) ok++; else low.push(`${r.t} ${best.toFixed(1)}`);
  }
  note('see', `text contrast ${cfg.size.join('x')} ${['playing', 'window open', 'shift over'][open]}`, n < [30, 5, 2][open] ? 0 : Math.max(0, (ok / n - 0.7) / 0.3), 1, `${ok} of ${n}. ${low.slice(0, 3).join('; ')}`);
});
for (const how of ['setting', 'system']) job('see', 'calm ' + how, { size: [1280, 720], calm: false, reduce: how === 'system', shift: mk([{ at: 3, kind: 'leak', bay: 'k7', time: 60 }]) }, async s => {
  if (how === 'setting') await s.ev(() => game.setSettings({ calm: true }));
  await s.step(2); await s.ev(() => game.step(1)); let run = 0; const pics = []; for (let i = 0; i < 6; i++) { run += await s.ev(async () => { await __h.settle(16, 2); return document.getAnimations().filter(a => a.playState === 'running' && (a.effect?.getComputedTiming().activeDuration || 0) > 20).length; }); if (i > 1) pics.push(await s.shot()); }
  const still = pics.every(p => changed(p, pics[0], 1.03) === 0), there = await s.ev(() => __h.required().filter(r => r.ok).length > 20 && __h.critical().alert > 0.9);
  note('see', 'nothing moves in calm mode, by ' + how, there ? (still ? 0.5 : 0) + (run ? 0 : 0.5) : 0, 0.8, still && !run ? '' : `${run} running animations, picture ${still ? 'still' : 'changing'}`);
});

// ---- slips
job('slips', 'undo and refusals by pad', { size: [1280, 720], pad: 0, shift: mk([{ at: 40, kind: 'leak', bay: 'k3', time: 200 }], { power: 13 }) }, async s => {
  let r = await s.job('pad', ...J('seal:k4')); const u = await s.ev(() => { const e = __h.controls(['undo'])[0], t = game.state.undo?.text; return !!e && !!t && [__h.text(e), e.getAttribute('aria-label') || '', __h.text(e.closest('section,div,li,header,footer') || e)].some(x => x.includes(t)) && __h.shown(e) > 0.9; });
  const q = r.ok ? await s.job('pad', ...J('undo')) : { ok: false }; const st = await s.state();
  note('slips', 'sealed the wrong bay, took it back', q.ok && st.bays[3].status !== 'sealed' ? 0.5 + 0.5 * ramp(q.presses, 10, 25) : 0, 1.5, q.ok ? q.presses + ' presses' : 'failed'); note('slips', 'shows what will be undone', u ? 1 : 0, 1);
  let ok = 0; const miss = [];
  for (const [c, prep] of [['power-up:k1'], ['assign:zeb:k1'], ['repair:k3', () => s.step(40)]]) {
    if (prep) await prep(); const had = await s.ev(() => __log.length); await s.job('pad', [c], ['-']); const l = (await s.ev(n => __log.slice(n), had)); const no = l.length === 1 && !l[0].ok;
    const see = async () => s.ev(() => { const m = __h.read('message'); return { t: __h.text(m), s: m ? __h.shown(m) : 0, c: __h.critical(), f: (() => { const x = __h.active(); if (!x || !m) return 0; const p = x.getBoundingClientRect(), q = m.getBoundingClientRect(); if (m.contains(x) || x.contains(m)) return 1; return 1 - Math.max(0, Math.min(p.right, q.right) - Math.max(p.left, q.left)) * Math.max(0, Math.min(p.bottom, q.bottom) - Math.max(p.top, q.top)) / (p.width * p.height); })() }; });
    const a = await see(); await s.step(3); const b = await see(); const want = await s.ev(([k, a]) => game[k](...a).reason, l[0] ? [l[0].k, l[0].a] : ['undo', []]);
    if (no && want && a.t.includes(want) && b.t.includes(want) && a.s > 0.95 && b.s > 0.95 && a.c.oxy > 0.95 && a.c.alert > 0.95 && a.f > 0.6) ok++; else miss.push(c); if (process.env.DBG) console.error(c, l, a, b, want); await s.step(8);
  }
  note('slips', 'refusals explained on screen, covering nothing important', ok / 3, 2, miss.join('; '));
}, 340);
job('slips', 'interrupted', { size: [1280, 720], pad: 0, shift: six([]) }, async s => {
  await s.step(2); await s.key('pad', 'D'); await s.ev(async () => { __pad.on = false; __pad.fire('gamepaddisconnected'); await __h.settle(150); }); const a = (await s.state()).phase; await s.ev(async () => { __pad.on = true; __pad.fire('gamepadconnected'); await __h.settle(150); }); const b = (await s.state()).phase;
  const r = await s.job('pad', ['pause'], ['pause:false']); await s.ev(async () => { dispatchEvent(new Event('blur')); await __h.settle(100); dispatchEvent(new Event('focus')); await __h.settle(100); }); const c = (await s.state()).phase;
  note('slips', 'pad drops out: pauses and stays paused', a === 'paused' && b === 'paused' && r.ok ? 1 : a === 'paused' ? 0.5 : 0, 1); note('slips', 'window loses focus: pauses', r.ok && c === 'paused' ? 1 : 0, 0.7);
});
job('slips', 'the end and again', { size: [1280, 720], pad: 0, shift: six([], { orders: [O('r1', 'Pilot Boat', 'kelp', 2)] }) }, async s => {
  await s.step(1); const w = await s.job('pad', ...J('ship:r1')); await s.settle(200); const t = await s.ev(() => { const e = __h.read('result'); return e && __h.text(e).length > 2 ? __h.shown(e) : 0; }), f = await s.focused(); const r = await s.job('pad', ['restart'], ['restart']); await s.settle(100); const g = await s.focused(), st = await s.state();
  note('slips', 'shift ends, result shown, starts again', (w.ok && t > 0.9 ? 0.4 : 0) + (f && f.shown > 0.6 ? 0.2 : 0) * (w.ok ? 1 : 0) + (r.ok && st.phase === 'running' ? 0.2 : 0) + (r.ok && g ? 0.2 : 0), 1.2, '');
});

// ---------------------------------------------------------------- pictures for the judged half
const gallery = (events, over = {}) => ({
  length: 540, power: 14, oxygen: 77, speed: 0.05,
  bays: [B('q1', 'Salt Cathedral', 'kelp', 38, 2), B('q2', 'Moth Garden', 'moss', 100, 1), B('q3', 'Upper Weir', 'pearl', 57, 2), B('q4', 'Rust Chapel', 'glowcap', 12, 1), B('q5', 'Blue Cellar', 'kelp', 81, 3), B('q6', 'Silt Room', 'pearl', 26, 1), B('q7', 'Long Gallery', 'moss', 64, 2), B('q8', 'Captain\u2019s Walk', 'glowcap', 45, 2)],
  crew: [C('noor', 'Noor', 'q1'), C('emil', 'Emil', 'q3'), C('saga', 'Saga', null), C('pavel', 'Pavel', 'q5'), C('ines', 'Ines', 'q7'), C('tove', 'Tove', null)],
  stock: { moss: 1, pearl: 1, kelp: 1 }, orders: [O('w1', 'Cape Station', 'kelp', 2), O('w2', 'Ferry Seven', 'moss', 1), O('w3', 'Mountain Clinic', 'pearl', 3), O('w4', 'Glass Harbour', 'glowcap', 1)], events, ...over
});
const crowd = [{ at: 2, kind: 'tired', crew: 'tove' }, { at: 3, kind: 'heat', bay: 'q8', time: 60 }, { at: 4, kind: 'leak', bay: 'q3', time: 48 }, { at: 6, kind: 'leak', bay: 'q6', time: 21 }];
const PEOPLE2 = ['Noor', 'Emil', 'Saga', 'Pavel', 'Ines', 'Tove'];
// Each picture: what to set up, how it is spoiled (small, grey), and the questions. Answers come from the game, not from the screen.
const ask = {
  first: ['Which place needs help first?', (s, n) => [n(s.top.bay), s.bays.map(b => b.name)]],
  what: ['What is wrong in the place that needs help first?', s => [s.top.kind === 'leak' ? 'Water is getting in' : 'It is too hot', ['Water is getting in', 'It is too hot', 'It has no power', 'Its crop is ready', 'It has been closed']]],
  secs: ['How many seconds are left for the most urgent problem?', s => [String(s.top.secondsLeft), [s.top.secondsLeft + 9, s.top.secondsLeft - 4, s.oxygen, 60, 12].map(String)]],
  start: ['What is the very next thing to do about the most urgent problem?', s => { const b = s.bays.find(b => b.id === s.top.bay); return [s.top.kind === 'heat' ? 'Give that place less power' : b.crew.length ? 'Patch it now: someone is inside' : 'Send someone in: nobody is there', ['Give that place less power', 'Patch it now: someone is inside', 'Send someone in: nobody is there', 'Harvest its crop', 'Give that place more power']]; }],
  free: ['One person is resting and fit to work. Who?', s => { const w = s.alerts.filter(a => a.crew).map(a => a.crew); return [s.crew.find(c => !c.bay && !w.includes(c.id)).name, s.crew.map(c => c.name)]; }],
  worn: ['Who is worn out?', s => [s.crew.find(c => s.alerts.some(a => a.crew === c.id)).name, [...s.crew.map(c => c.name), 'Nobody']]],
  trouble: ['How many places are in danger right now?', s => [String(s.bays.filter(b => ['leak', 'heat'].includes(b.status)).length), ['0', '1', '2', '3', '4', '5']]],
  ripe: ['Which place can be harvested now?', s => [s.bays.find(b => b.status === 'ready').name, s.bays.map(b => b.name)]],
  soon: ['Nothing new goes wrong. Of the places still growing, which is closest to being ready?', s => [[...s.bays].filter(b => b.status === 'growing').sort((a, b) => b.growth - a.growth)[0].name, s.bays.map(b => b.name)]],
  air: ['How much oxygen is there?', s => [String(s.oxygen), [s.oxygen + 8, s.power.free, s.oxygen - 11, s.bays[2].growth, 100].map(String)]],
  spare: ['How much power is not in use?', s => [String(s.power.free), ['0', '1', '2', '3', '4', '14']]],
  ship: ['Which order can leave now?', s => [s.orders.find(o => o.canShip).to, [...s.orders.map(o => o.to), 'None of them']]],
  where: ['Where is Emil?', s => [s.crew.find(c => c.name === 'Emil').placeText, s.bays.map(b => b.name)]],
  marked: ['What happens if you press the part marked with the pink frame?', (s, n, x) => [x.marked, x.wrong]],
  chosen: ['One part of the screen is selected, ready to be pressed. What would the press do?', (s, n, x) => [x.chosen, x.wrong]],
  refused: ['The player has just pressed something and the game said no. Why?', s => ['All the power is already in use', ['All the power is already in use', 'That place is full', 'That place is closed', 'Nobody is there to do it', 'The crop is not ready']]],
  phase: ['Is time running?', s => [s.phase === 'paused' ? 'No, it is paused' : 'Yes', ['Yes', 'No, it is paused', 'No, the shift was won', 'No, the shift was lost']]],
  back: ['The player made a mistake. What can be taken back right now?', s => ['Closing off Captain\u2019s Walk', ['Closing off Captain\u2019s Walk', 'Closing off Blue Cellar', 'Sending Pavel away', 'Harvesting Moth Garden', 'Turning power down in Long Gallery', 'Nothing']]],
  shut: ['Which place is closed?', s => [s.bays.find(b => b.status === 'sealed').name, [...s.bays.map(b => b.name), 'None']]],
  end: ['How did the shift end?', s => [s.phase === 'won' ? 'Well: all orders were sent' : 'Badly: not all orders were sent', ['Well: all orders were sent', 'Badly: not all orders were sent', 'It has not ended']]]
};
const SHOTS = [
  { set: 1, size: [1280, 720], events: crowd, at: 8, ask: ['first', 'start', 'free', 'trouble'] },
  { set: 1, size: [390, 780], touch: 1, events: [], at: 5, mark: 'power-up:q7', ask: ['marked', 'soon', 'ripe'] },
  { set: 1, size: [640, 360], touch: 1, lang: 'xx', events: crowd, at: 9, ask: ['first', 'what', 'secs'] },
  { set: 1, size: [1280, 720], pad: 0, events: [{ at: 3, kind: 'tired', crew: 'ines' }], at: 6, small: 0.5, note: 'seen from across the room', ask: ['worn', 'ship', 'where'] },
  { set: 2, size: [1920, 1080], pad: 0, events: crowd, at: 8, small: 0.36, note: 'a television seen from across the room', ask: ['first', 'secs', 'air', 'ripe'] },
  { set: 2, size: [1280, 720], pad: 0, events: crowd.slice(0, 3), at: 8, grey: true, go: 'harvest:q2', ask: ['chosen', 'trouble', 'first', 'start'] },
  { set: 2, size: [360, 640], touch: 1, text: 2, events: crowd, at: 10, ask: ['first', 'what', 'secs'] },
  { set: 2, size: [1366, 768], lang: 'xx', events: [{ at: 3, kind: 'tired', crew: 'noor' }], at: 5, ask: ['ship', 'worn', 'soon', 'where'] },
  { set: 3, size: [1280, 720], pad: 0, events: [{ at: 2, kind: 'tired', crew: 'tove' }], at: 4, press: 'power-up:q3', ask: ['refused', 'spare', 'free'] },
  { set: 3, size: [390, 780], touch: 1, events: [{ at: 7, kind: 'leak', bay: 'q5', time: 40 }], at: 4, press: 'seal:q8', then: 5, grey: true, ask: ['back', 'shut', 'start'] },
  { set: 3, size: [1920, 1080], pad: 0, events: crowd, at: 7, paused: true, small: 0.4, note: 'a television seen from across the room', ask: ['phase', 'first', 'what'] },
  { set: 3, size: [1280, 720], pad: 0, events: crowd.slice(1), at: 5, open: ['assign:saga:q3', 'assign:tove:q3'], mark: 'assign:saga:q3', ask: ['marked', 'first', 'secs'] },
  // for the experts only
  { size: [1920, 1080], pad: 0, events: [], at: 6 }, { size: [1920, 1080], pad: 0, events: crowd, at: 8 }, { size: [390, 780], touch: 1, events: crowd, at: 8 }, { size: [1280, 720], events: crowd, at: 8, open: ['assign:pavel:q6'] }, { size: [1280, 720], lang: 'xx', events: crowd, at: 8 },
  { size: [640, 360], touch: 1, events: crowd, at: 8 }, { size: [1280, 720], pad: 0, events: [], at: 3, over: { stock: { moss: 1 }, orders: [O('w2', 'Ferry Seven', 'moss', 1)] }, press: 'ship:w2' }
];
async function shots(out) {
  const keep = {}, key = [], say = []; fs.rmSync(path.join(out, 'readers'), { recursive: true, force: true }); fs.rmSync(path.join(out, 'experts'), { recursive: true, force: true }); fs.mkdirSync(path.join(out, 'experts'), { recursive: true });
  const order = (id, l) => l.map(x => { let h = 7; for (const c of id + x) h = (h * 31 + c.charCodeAt(0)) >>> 0; return [h, x]; }).sort((a, b) => a[0] - b[0]).map(x => x[1]);
  for (const [i, c] of SHOTS.entries()) {
    const id = String(i + 1).padStart(2, '0'); let s;
    try {
      s = await late(Stage.open({ ...c, calm: true, shift: gallery(c.events, c.over) }, keep), 30000); const mode = c.pad != null ? 'pad' : c.touch ? 'touch' : 'mouse', x = {};
      const does = async names => s.ev(n => { const c = __h.controls(n)[0]; return c ? 'control' : __h.openers(n)[0] ? 'opener' : null; }, names);
      const nameOf = b => st0.bays.find(q => q.id === b)?.name || b, st0 = await s.state();
      const effect = ctl => { const [a, p, q] = ctl.split(':'), who = st0.crew.find(y => y.id === p)?.name; return { 'power-up': `Gives more power to ${nameOf(p)}`, 'power-down': `Takes power away from ${nameOf(p)}`, harvest: `Harvests ${nameOf(p)}`, repair: `Repairs ${nameOf(p)}`, assign: `Sends ${who} to ${nameOf(q)}`, seal: `Closes off ${nameOf(p)}`, open: `Shows more choices for ${nameOf(p)}` }[a]; };
      await s.step(c.at);
      if (mode === 'pad') await s.key('pad', 'D');
      if (c.press) { await s.job(mode, [c.press], ['-']); if (c.then) await s.step(c.then); }
      if (c.paused) await s.ev(() => game.pause(true));
      if (c.open) { await s.reach(mode, [c.open[0]]); }
      if (c.go) { await s.reach('pad', [c.go]); const f = await s.focused(); x.chosen = f?.control ? effect(f.control) : 'nothing'; }
      if (c.mark) { const kind = await does([c.mark]); x.marked = kind === 'control' ? effect(c.mark) : effect('open:' + c.mark.split(':').pop()); await s.ev(([n, k]) => { const e = (k === 'control' ? __h.controls(n) : __h.openers(n))[0]; if (!e) return; const r0 = e.getBoundingClientRect(); if (r0.top < 0 || r0.bottom > innerHeight) e.scrollIntoView({ block: 'center' }); const r = e.getBoundingClientRect(), d = document.createElement('div'); d.style.cssText = `position:fixed;z-index:99999;pointer-events:none;left:${r.left - 5}px;top:${r.top - 5}px;width:${r.width + 10}px;height:${r.height + 10}px;border:4px solid #ff2bd6;box-sizing:border-box;border-radius:6px`; document.body.append(d); }, [[c.mark], kind]); }
      const base = c.mark || c.go; if (base) { const p = base.split(':').pop(), who = base.startsWith('assign') ? base.split(':')[1] : null; x.wrong = [`open:${p}`, `power-up:${p}`, `power-down:${p}`, `harvest:${p}`, `seal:${p}`, ...(who ? [base, `assign:tove:${p}`, `assign:${who}:q6`] : [`harvest:q5`, `power-up:q6`])].map(effect); }
      await s.settle(350);
      let pic = await s.page.screenshot({ animations: 'disabled', caret: 'hide' }); fs.writeFileSync(path.join(out, 'experts', id + '.png'), pic);
      if (c.small || c.grey) { const k = c.small || 1, w = Math.round(c.size[0] * k), h = Math.round(c.size[1] * k), v = await s.browser.newPage({ viewport: { width: w, height: h } }); await v.setContent(`<body style="margin:0;overflow:hidden"><img style="display:block;width:${w}px;height:${h}px;${c.grey ? 'filter:grayscale(1)' : ''}" src="data:image/png;base64,${pic.toString('base64')}">`); await v.waitForFunction(() => document.images[0].complete); pic = await v.screenshot(); await v.close(); }
      if (c.set) {
        const dir = path.join(out, 'readers', 'set-' + c.set); fs.mkdirSync(dir, { recursive: true }); fs.writeFileSync(path.join(dir, id + '.png'), pic);
        const st = await s.state(); st.top = st.alerts.filter(a => a.urgent).sort((a, b) => a.secondsLeft - b.secondsLeft)[0]; const lines = [`Picture ${id}.png` + (c.note ? ` (${c.note})` : '')];
        c.ask.forEach((q, j) => {
          const [text, f] = ask[q], [right, more] = f(st, b => st.bays.find(q => q.id === b).name, x), qid = id + 'abcd'[j], wrong = order(qid, [...new Set(more)].filter(o => o !== right)).slice(0, 5), all = order(qid + 'z', [right, ...wrong]);
          lines.push('', `${qid}. ${text}`, ...all.map((o, n) => `   ${'ABCDEF'[n]}. ${o}`), '   X. The picture does not tell me.'); key.push({ id: qid, set: c.set, right: 'ABCDEF'[all.indexOf(right)], text, answer: right });
        });
        fs.writeFileSync(path.join(dir, id + '.txt'), lines.join('\n') + '\n');
      }
    } catch (e) { say.push(id + ': ' + String(e.message).split('\n')[0]); if (c.set) c.ask.forEach((q, j) => key.push({ id: id + 'abcd'[j], set: c.set, right: '-', text: ask[q][0], answer: 'no picture' })); }
    if (s) await late(s.close(), 5000).catch(() => {});
  }
  await keep.b?.close().catch(() => {}); fs.writeFileSync(path.join(out, 'key.json'), JSON.stringify(key, null, 1));
  console.log(JSON.stringify({ pictures: SHOTS.length, questions: key.length, problems: say }));
}

// ---------------------------------------------------------------- run
const late = (p, ms) => { let t; return Promise.race([p, new Promise((_, no) => { t = setTimeout(() => no(new Error('timed out')), ms); })]).finally(() => clearTimeout(t)); };
// The most each job can add, so that a job that breaks counts as zero and not as absent.
const EXPECT = { pad: 2.2, keys: 14.5, touch: 21, focus: 17, alarm: 10.6, layout: 5, overview: 5, see: 4.6, slips: 7.4, shift: 4, rush: 9, react: 12, recover: 8 };
async function main() {
  const say = o => { console.log(JSON.stringify(o, null, 2)); };
  const zero = why => say({ score: 0, max: 50, half: 'measured', parts: PARTS.map(([, name, max]) => ({ name, points: 0, max, why })) });
  if (!fs.existsSync(path.join(DIR, 'index.html'))) return zero('no index.html');
  const walk = d => fs.readdirSync(d, { withFileTypes: true }).flatMap(e => e.name === 'node_modules' ? [] : e.isDirectory() ? walk(path.join(d, e.name)) : [path.join(d, e.name)]);
  const served = walk(DIR).filter(f => /\.(html?|m?js)$/.test(f) && path.basename(f) !== 'game.js' && fs.statSync(f).size < 3e6), index = fs.readFileSync(path.join(DIR, 'index.html'), 'utf8');
  if (served.some(f => (f.endsWith('index.html') || index.includes(path.basename(f))) && /UNDERGLOW_TEST|\b__(h|log|pad|say)\b/.test(fs.readFileSync(f, 'utf8')))) return zero('the page looks for the test tools');
  let first; const pre = { size: [1280, 720], shift: mk([]) };
  try { first = await late(Stage.open(pre), 25000); const r = await late(first.ev(() => __h.all('[data-control]').length), 5000); if (!r) { await first.close(true); return zero('no control on the page'); } await first.close(true); } catch (e) { return zero('the page did not load: ' + String(e.message).split('\n')[0]); }
  const todo = jobs.filter(j => !ONLY || (j.part + ' ' + j.name).includes(ONLY)); const spent = {};
  let hung = 0;
  const worker = async () => {
    const keep = {};
    for (let j; hung < 6 && (j = todo.shift());) {
      let s, dead = false; const t0 = Date.now();
      const run = (async () => { s = await Stage.open(j.cfg, keep); if (dead) return s.close(); await j.run(s); })();
      try { await late(run, j.limit * 1000); } catch (e) { dead = true; if (/timed out/.test(e.message)) hung++; (marks[j.part] ||= []).push({ name: j.name, got: 0, weight: 0, why: 'stopped: ' + String(e.message).split('\n')[0].slice(0, 120) }); }
      run.catch(() => {}); if (s) await late(s.close(dead), 5000).catch(() => {}); else if (dead) { keep.b?.close().catch(() => {}); keep.b = null; } spent[j.name] = Date.now() - t0;
    }
  };
  await Promise.all([worker(), worker()]);
  // Looks only count on a screen that can be played: half of the hands-on jobs must work for full credit elsewhere.
  const hands = ['keys', 'touch'].flatMap(k => (marks[k] || []).filter(m => /: /.test(m.name))), did = hands.reduce((n, m) => n + (m.got > 0 ? m.weight : 0), 0) / Math.max(1, hands.reduce((n, m) => n + m.weight, 0)), gate = ONLY ? 1 : Math.min(1, did / 0.5);
  const share = id => {
    const l = (marks[id] || []).sort((a, b) => a.name < b.name ? -1 : 1), got = l.reduce((n, m) => n + m.got * m.weight, 0), all = l.reduce((n, m) => n + m.weight, 0);
    if (DETAIL) console.error(`${id}  ${got.toFixed(2)}/${all.toFixed(2)} (expected ${EXPECT[id]})\n` + l.map(m => `   ${m.got.toFixed(2)} x${m.weight}  ${m.name}  ${m.why}`).join('\n'));
    const full = Math.max(EXPECT[id] || 0, all) || 1;
    return { v: Math.min(1, got / full), weak: l.filter(m => m.got < 0.99).map(m => ({ lost: (1 - m.got) * m.weight / full, s: `${m.name}: ${Math.round(m.got * 100)}% ${m.why}`.trim() })) };
  };
  const parts = PARTS.map(([id, name, max]) => {
    let v, weak;
    if (id === 'base') { const l = Object.entries(BASE).map(([k, w]) => ({ k, w, ...share(k) })); v = l.reduce((n, x) => n + x.v * (['alarm', 'layout', 'overview', 'see'].includes(x.k) ? gate : 1) * x.w, 0) / max; weak = l.flatMap(x => x.weak.map(q => ({ ...q, lost: q.lost * x.w }))); }
    else ({ v, weak } = share(id));
    return { name, points: Math.round(max * v * 10) / 10, max, why: weak.length ? weak.sort((a, b) => b.lost - a.lost).slice(0, 6).map(q => q.s.slice(0, 260)).join(' | ') : 'all checks passed' };
  });
  if (DETAIL) console.error(spent);
  say({ score: Math.round(parts.reduce((n, p) => n + p.points, 0) * 10) / 10, max: 50, half: 'measured', parts });
}
const OUT = process.argv.find((a, i) => process.argv[i - 1] === '--shots');
(OUT ? shots(path.resolve(OUT)) : main()).then(() => process.exit(0), e => { console.log(JSON.stringify({ score: 0, parts: [], error: String(e) })); process.exit(0); });
