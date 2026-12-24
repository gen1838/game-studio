// Puts the game, the 3D view and your interface together.
// index.html?flight=first&t=12&device=touch&safe=0,47,21,47&textSize=2&run=0
import { createGame, SETTINGS, PAD_CODES } from './game.js';
import { createView } from './view.js';

const q = new URLSearchParams(location.search), STEP = 1 / 30;
const flight = await (await fetch(`./flights/${q.get('flight') ?? 'first'}.json`)).json();
const store = q.has('fresh') ? null : {
  load: (k) => JSON.parse(localStorage.getItem(`kitewake.${k}`)),
  save: (k, v) => localStorage.setItem(`kitewake.${k}`, JSON.stringify(v)),
};
const game = createGame(flight, { store });
for (const [name, list] of Object.entries(SETTINGS)) if (q.has(name)) game.set(name, list.find((v) => String(v) === q.get(name)));
if (q.has('device')) game.input.device = q.get('device');
const view = createView(document.getElementById('view'), game);
const root = document.getElementById('ui');
const safe = (q.get('safe') ?? '0,0,0,0').split(',').map(Number);
['top', 'right', 'bottom', 'left'].forEach((s, i) => { view.safe[s] = safe[i]; root.style.setProperty(`--safe-${s}`, `${safe[i]}px`); });
view.resize(innerWidth, innerHeight);
view.place();

const { createUI } = await import('/ui.js');
const ui = await createUI({ root, game, view });
addEventListener('resize', () => { view.resize(innerWidth, innerHeight); view.place(); ui.resize?.(); });

addEventListener('keydown', (e) => {
  if (e.repeat) return;
  if (['Space', 'ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight', 'Tab', 'Enter'].includes(e.code)) e.preventDefault();
  game.input.raw('keys', e.code, true);
});
addEventListener('keyup', (e) => game.input.raw('keys', e.code, false));

let before = [];
function readPad() {
  const pad = [...(navigator.getGamepads?.() ?? [])].find((p) => p?.connected);
  if (!pad) return;
  pad.buttons.forEach((b, i) => { if (b.pressed !== !!before[i]) game.input.raw('pad', PAD_CODES[i], b.pressed); });
  before = pad.buttons.map((b) => b.pressed);
  const [x, y] = pad.axes;
  if (Math.hypot(x, y) > 0.2) game.input.device = 'pad';
  if (game.input.device === 'pad') game.input.steer(Math.abs(x) > 0.15 ? x : 0, Math.abs(y) > 0.15 ? -y : 0);
}

function step(n = 1) {
  for (let i = 0; i < n; i++) { readPad(); game.step(STEP); view.place(); ui.update(STEP); }
}
step(Math.round(Number(q.get('t') ?? 0) / STEP) || 1);
view.render();
window.kitewake = { game, view, ui, step, STEP };

if (q.get('run') !== '0') {
  let last = performance.now(), owed = 0;
  const tick = (now) => {
    owed = Math.min(owed + (now - last) / 1000, 0.2); last = now;
    const n = Math.floor(owed / STEP);
    if (n) { step(n); owed -= n * STEP; view.render(); }
    requestAnimationFrame(tick);
  };
  requestAnimationFrame(tick);
}
