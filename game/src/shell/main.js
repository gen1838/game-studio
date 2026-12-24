import { createSim } from '../world/sim.js';
import { createClock } from '../world/clock.js';
import { createView } from '../art/view.js';
import { createHud } from '../ui/hud.js';
import { createAudio } from '../audio/cues.js';
import { createInput } from './input.js';
import { loadSave, recordClear } from './save.js';
import { installTestHook } from './testhook.js';

const rules = globalThis.DASH_RULES;
let store = null;
try { store = localStorage; } catch { /* private mode: play without saving */ }

let save = loadSave(store);
let stored = true;
let hook = null;
const audio = createAudio(readMuted());

function readMuted() { try { return store?.getItem('one-dash-muted') === '1'; } catch { return false; } }

const sim = createSim(rules, (e) => {
  audio.play(e.type);
  view.onEvent(e);
  hook?.onEvent(e);
  if (e.type === 'cleared') ({ save, stored } = recordClear(store, save, e.time));
});
const view = createView(document.getElementById('room'), rules);
const clock = createClock(rules.ticks_per_second);

function start() {
  if (sim.phase === 'cleared') sim.attempt = 0;
  sim.start();
  input.clearPending();
  clock.reset();
}
function mute() {
  audio.muted = !audio.muted;
  try { store?.setItem('one-dash-muted', audio.muted ? '1' : '0'); } catch { /* not saved */ }
  hud.setMuted(audio.muted);
}
function mainAction() {
  audio.unlock();
  if (sim.phase === 'paused') { sim.resume(); input.clearPending(); clock.reset(); } else if (sim.phase !== 'playing') start();
}

const hud = createHud(rules, { main: mainAction, restart: start, mute, pause: () => sim.pause() });
hud.setMuted(audio.muted);

const input = createInput(window, (action, source) => {
  audio.unlock();
  if (action === 'mute') { mute(); return true; }
  if (sim.phase === 'playing') {
    if (action === 'pause') { sim.pause(); return true; }
    if (action === 'restart') { start(); return true; }
    return false;
  }
  // Shift also moves focus backwards with Tab, so in menus it does nothing.
  if (String(source).startsWith('Shift')) return true;
  if (action === 'dash' || action === 'confirm') { mainAction(); return true; }
  if (action === 'pause' && sim.phase === 'paused') { mainAction(); return true; }
  if (action === 'restart' && sim.phase !== 'title') { start(); return true; }
  return false;
});
for (const action of ['left', 'right', 'dash']) input.bindTouch(document.getElementById('touch-' + action), action);
const leave = () => { input.releaseAll(); sim.pause(); };
window.addEventListener('blur', leave);
document.addEventListener('visibilitychange', () => { if (document.hidden) leave(); });

/* TEST-ONLY */
hook = installTestHook(sim, rules, globalThis.BUILD_ID);
/* END-TEST-ONLY */

let last = performance.now();
function frame(now) {
  const elapsed = now - last;
  last = now;
  input.pollPad();
  if (sim.phase === 'playing') {
    for (let n = clock.ticksFor(elapsed); n > 0 && sim.phase === 'playing'; n--) {
      hook?.beforeTick();
      sim.step(input.read());
      hook?.afterTick();
    }
  }
  view.draw(sim, now, Math.min(elapsed, 100) / 1000);
  hud.render(sim, save, stored, input.device());
  requestAnimationFrame(frame);
}
requestAnimationFrame(frame);
