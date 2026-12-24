// The pilot's own kite: a small kite of cloth and wood at the foot of the screen, speed on its left, height on its right.
import { svg } from './ui.js';

const INK = '#1b1512', CREAM = '#fff6e0', RED = '#b3151b', GOLD = '#ffc23c';

export function createDials({ hud, game }) {
  const s = svg('svg', { class: 'dials', viewBox: '-210 -60 420 100' }, hud);
  const wing = (side) => svg('path', { d: `M${side * 4} -14L${side * 88} -34L${side * 78} -2L${side * 4} 10Z`, stroke: INK, 'stroke-width': 4, 'stroke-linejoin': 'round' }, s);
  const left = wing(-1), right = wing(1);
  const tail = svg('path', { d: 'M0 8L-24 34L24 34Z', stroke: INK, 'stroke-width': 4, 'stroke-linejoin': 'round' }, s);
  const rips = { left: svg('path', { d: 'M-70 -34L-58 -16L-70 -8L-52 2M-36 -26L-28 -10L-38 0', class: 'rip' }, s), right: svg('path', { d: 'M70 -34L58 -16L70 -8L52 2M36 -26L28 -10L38 0', class: 'rip' }, s), tail: svg('path', { d: 'M-6 14L4 22L-6 34', class: 'rip' }, s) };
  // Speed on the left and height on the right: two cords with a bead. They hang back while all is well.
  const cord = (x) => {
    const g = svg('g', { transform: `translate(${x} 0)` }, s);
    svg('path', { d: 'M-46 -6H46', stroke: INK, 'stroke-width': 9, 'stroke-linecap': 'round', opacity: 0.55 }, g);
    const run = svg('path', { stroke: CREAM, 'stroke-width': 5, 'stroke-linecap': 'round' }, g);
    const mark = svg('path', { stroke: GOLD, 'stroke-width': 4 }, g);
    return { g, run, set(v, danger) { const e = -46 + 92 * Math.max(0.02, Math.min(1, v)); run.setAttribute('d', `M-46 -6H${e.toFixed(1)}`); mark.setAttribute('d', `M${(-46 + 92 * danger).toFixed(1)} -15V3`); } };
  };
  const fast = cord(-152), high = cord(152);
  const alarm = (g, art) => { const a = svg('g', { class: 'alarm' }, g); svg('path', { d: 'M-56 -44H56V14H-56Z', fill: RED, stroke: CREAM, 'stroke-width': 4 }, a); svg('path', { d: art, fill: 'none', stroke: CREAM, 'stroke-width': 7, 'stroke-linejoin': 'round' }, a); return a; };
  const stall = alarm(fast.g, 'M-20 -30L0 -14L20 -30M-20 -14L0 2L20 -14');
  const low = alarm(high.g, 'M-46 4q11.5 -12 23 0t23 0t23 0t23 0M0 -8V-34M-13 -22L0 -35L13 -22');
  low.firstChild.setAttribute('fill', INK); low.firstChild.setAttribute('stroke', GOLD);
  const say = (name, text) => { const w = document.createElement('div'); w.className = `say ${name}`; w.textContent = text; hud.append(w); return w; };
  const sayStall = say('stall', 'Stalling: dive'), sayLow = say('low', 'Too low: climb');
  // Air: feathers up or down beside the kite in the middle of the view.
  const air = svg('svg', { class: 'air', viewBox: '-20 -40 40 80' }, hud);
  const up = svg('g', {}, air), down = svg('g', {}, air);
  for (const y of [-22, 0, 22]) {
    svg('path', { d: `M-14 ${y + 8}L0 ${y - 6}L14 ${y + 8}`, class: 'up' }, up);
    svg('path', { d: `M-14 ${y - 8}L0 ${y + 6}L14 ${y - 8}`, class: 'down' }, down);
  }
  const bolts = document.createElement('div'); bolts.className = 'bolts'; hud.append(bolts);
  const pins = Array.from({ length: 6 }, () => { const i = document.createElement('i'); bolts.append(i); return i; });
  const none = document.createElement('b'); none.textContent = 'No bolts'; bolts.append(none);

  return {
    update() {
      const { me } = game.state;
      for (const [k, el] of [['left', left], ['right', right], ['tail', tail]]) {
        const h = me.hurt[k];
        el.setAttribute('fill', h > 0.66 ? RED : h > 0.2 ? '#e08a2a' : CREAM);
        el.setAttribute('opacity', h > 0.2 ? 1 : 0.5);
        rips[k].style.display = h > 0.2 ? '' : 'none';
      }
      fast.set(me.speed / me.topSpeed, me.stallSpeed / me.topSpeed);
      high.set(me.height / 260, me.lowHeight / 260);
      const slow = me.stalled || me.speed < me.stallSpeed * 1.25, deep = me.height < me.lowHeight;
      stall.style.display = sayStall.style.display = slow ? '' : 'none';
      low.style.display = sayLow.style.display = deep ? '' : 'none';
      up.style.display = me.air > 1.5 ? '' : 'none';
      down.style.display = me.air < -1.5 ? '' : 'none';
      pins.forEach((p, i) => { p.className = i < me.bolts ? 'full' : ''; });
      bolts.classList.toggle('empty', me.bolts < 1);
    },
  };
}
