// Two thumbs: one steers from wherever it lands, the other fires, throws and spills.
export function createTouch({ hud, game }) {
  const pad = document.createElement('div'); pad.className = 'touch'; hud.append(pad);
  const make = (act, art) => { const b = document.createElement('div'); b.dataset.act = act; b.className = `c ${act}`; b.innerHTML = art; pad.append(b); return b; };
  const icon = (d) => `<svg viewBox="-20 -20 40 40"><path d="${d}"/></svg>`;
  const steer = make('steer', '<i class="nub"></i>'), nub = steer.firstChild;
  const buttons = {
    fire: make('fire', icon('M0 -15L6 -4L2 -4L2 14L-2 14L-2 -4L-6 -4Z')),
    line: make('line', icon('M-12 12L6 -6M6 -14V-6H14M0 -12Q14 -14 12 0')),
    spill: make('spill', icon('M-14 -8Q0 -16 14 -8M-14 2Q0 -6 14 2M0 4V15M-6 9L0 15L6 9')),
  };
  const pause = make('pause', icon('M-6 -10V10M6 -10V10'));
  let from = null;
  const setDevice = () => { game.input.device = 'touch'; };
  steer.addEventListener('pointerdown', (e) => { setDevice(); steer.setPointerCapture(e.pointerId); from = { id: e.pointerId, x: e.clientX, y: e.clientY }; });
  steer.addEventListener('pointermove', (e) => {
    if (from?.id !== e.pointerId) return;
    const x = Math.max(-1, Math.min(1, (e.clientX - from.x) / 48)), y = Math.max(-1, Math.min(1, (from.y - e.clientY) / 48));
    game.input.steer(x, y); nub.style.transform = `translate(${x * 26}px, ${-y * 26}px)`;
  });
  const drop = (e) => { if (from?.id === e.pointerId) { from = null; game.input.steer(0, 0); nub.style.transform = ''; } };
  steer.addEventListener('pointerup', drop); steer.addEventListener('pointercancel', drop);
  for (const [act, b] of Object.entries(buttons)) {
    b.addEventListener('pointerdown', (e) => { setDevice(); b.setPointerCapture(e.pointerId); game.input.press(act); });
    for (const n of ['pointerup', 'pointercancel']) b.addEventListener(n, () => game.input.release(act));
  }
  pause.addEventListener('click', () => { setDevice(); game.pause(true); });
  return {
    update() {
      pad.style.display = game.input.device === 'touch' && !game.state.paused ? '' : 'none';
      pad.classList.toggle('lefty', game.settings.hand === 'left');
      for (const [a, b] of Object.entries(buttons)) b.classList.toggle('on', !!game.input.held[a]);
      buttons.line.classList.toggle('able', !!game.state.me.line.target);
      buttons.fire.classList.toggle('out', game.state.me.bolts < 1);
    },
  };
}
