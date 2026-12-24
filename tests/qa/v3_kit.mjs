// QA kit. Frame stepper (fake requestAnimationFrame time), fake standard gamepad, check logger.
// Keys are always real browser key events sent through Playwright.
import { mkdirSync, writeFileSync } from 'node:fs';
import { launchClean, state, events } from '../lib.mjs';

export const build = process.argv[2] ?? 'test-6b67efb89dff';
export const out = `tests/qa/evidence/${build}`;
export const file = `builds/${build}/index.html`;
mkdirSync(out, { recursive: true });

export function logger(name) {
  const rows = [];
  return {
    rows,
    ok(label, pass, detail) { rows.push({ label, pass: !!pass, detail }); console.log(pass ? 'ok  ' : 'BAD ', label, JSON.stringify(detail) ?? ''); },
    note(label, detail) { rows.push({ label, note: true, detail }); console.log('note', label, JSON.stringify(detail) ?? ''); },
    save() { writeFileSync(`${out}/${name}.json`, JSON.stringify({ build, script: name, rows }, null, 1)); console.log(rows.filter((r) => r.pass === false).length, 'bad of', rows.length); },
  };
}

// Hand-driven frames: nothing moves until step() is called.
export const stepperInit = () => {
  let q = []; let id = 0; let now = 1000;
  window.requestAnimationFrame = (cb) => { q.push([++id, cb]); return id; };
  window.cancelAnimationFrame = (i) => { q = q.filter((e) => e[0] !== i); };
  performance.now = () => now;
  window.__qaFrame = (ms) => { now += ms; const run = q; q = []; for (const [, cb] of run) cb(now); };
  // Advance until the simulation has moved on n ticks (or give up).
  window.__qaTicks = (n) => {
    const t0 = __studio.state().tick; let guard = 0;
    while (__studio.state().tick < t0 + n && guard++ < n * 40 + 200) window.__qaFrame(1000 / 120 / 4);
    return __studio.state().tick - t0;
  };
};

export const padInit = () => {
  const mk = () => ({ id: 'QA pad (STANDARD GAMEPAD)', index: 0, connected: true, mapping: 'standard', timestamp: 0,
    axes: [0, 0, 0, 0], buttons: Array.from({ length: 17 }, () => ({ pressed: false, touched: false, value: 0 })) });
  window.__pad = mk(); window.__padOn = true;
  const get = () => (window.__padOn ? [window.__pad, null, null, null] : [null, null, null, null]);
  Object.defineProperty(Navigator.prototype, 'getGamepads', { configurable: true, value: get });
  window.__btn = (i, on) => { window.__pad.buttons[i] = { pressed: on, touched: on, value: on ? 1 : 0 }; window.__pad.timestamp++; };
  window.__axis = (i, v) => { window.__pad.axes[i] = v; window.__pad.timestamp++; };
};

export async function start({ step = false, pad = false, font = 0, ...opts } = {}) {
  const game = await launchClean(file, opts);
  if (step) await game.ctx.addInitScript(stepperInit);
  if (pad) await game.ctx.addInitScript(padInit);
  if (font) await game.ctx.addInitScript((f) => {
    const set = () => { document.documentElement.style.fontSize = f; };
    if (document.documentElement) set();
    document.addEventListener('DOMContentLoaded', set);
  }, `${font}%`);
  const page = await game.open();
  return { game, page };
}
export const ticks = (page, n) => page.evaluate((k) => __qaTicks(k), n);
export const btn = (page, i, on) => page.evaluate(([a, b]) => __btn(a, b), [i, on]);
export const axis = (page, i, v) => page.evaluate(([a, b]) => __axis(a, b), [i, v]);
export const evs = async (page, type) => (await events(page)).filter((e) => !type || e.type === type);
export const hud = (page) => page.evaluate(() => {
  const d = document.getElementById('dash'); const f = document.getElementById('fill'); const a = d.querySelector('.arrow');
  return { ready: d.dataset.ready, label: document.getElementById('dash-label').textContent, offset: f.style.strokeDashoffset,
    fill: getComputedStyle(f).visibility + '/' + getComputedStyle(f).display + '/' + getComputedStyle(f).opacity,
    arrow: getComputedStyle(a).visibility + '/' + getComputedStyle(a).display + '/' + getComputedStyle(a).opacity };
});
export { state, events };
