const ROWS = [
  ['textSize', 'Size of words', [[1, 'Usual'], [1.5, 'Large'], [2, 'Largest']]],
  ['captions', 'Captions', [['off', 'Off'], ['speech', 'Speech'], ['all', 'Speech and sounds']]],
  ['motion', 'Movement', [['full', 'Full'], ['reduced', 'Still']]],
  ['hold', 'Fire and spill', [['hold', 'Hold down'], ['toggle', 'Press once']]],
  ['hand', 'Firing hand', [['right', 'Right'], ['left', 'Left']]],
];
const ACTS = [['fire', 'Fire a bolt'], ['line', 'Throw the line'], ['spill', 'Spill wind']];

export function createMenu({ root, game }) {
  const menu = document.createElement('div'); menu.className = 'menu'; menu.style.display = 'none';
  menu.innerHTML = `<div class="sheet"><header><h1>Lying to</h1><button data-close>Back to the wind</button></header><div class="rows">${ROWS.map(([n, label, vs]) => `<div class="row"><h2>${label}</h2><div class="choices">${vs.map(([v, w]) => `<button data-setting="${n}" data-value="${v}">${w}</button>`).join('')}</div></div>`).join('')}
    <div class="row binds"><h2>Buttons</h2><div class="choices">${ACTS.map(([a, w]) => `<button data-rebind="${a}"><span>${w}</span><kbd></kbd></button>`).join('')}</div></div></div></div>`;
  root.append(menu);
  const all = [...menu.querySelectorAll('button')];
  let was = false, waiting = null;
  const paint = () => {
    const dev = game.input.device === 'pad' ? 'pad' : 'keys';
    for (const b of all) {
      if (b.dataset.setting) b.classList.toggle('on', String(game.settings[b.dataset.setting]) === b.dataset.value);
      if (b.dataset.rebind) { const k = b.querySelector('kbd'), t = waiting === b ? 'Press a button' : game.input.label(dev, b.dataset.rebind); if (k.textContent !== t) k.textContent = t; b.classList.toggle('waiting', waiting === b); }
    }
  };
  function use(b) {
    if ('close' in b.dataset) return game.pause(false);
    if (b.dataset.setting) { const v = b.dataset.value; game.set(b.dataset.setting, b.dataset.setting === 'textSize' ? Number(v) : v); }
    if (b.dataset.rebind) { waiting = b; game.input.capture((got) => { waiting = null; if (got) game.input.bind(got.device, b.dataset.rebind, got.code, { swap: true }); paint(); }); }
    paint();
  }
  for (const b of all) b.addEventListener('click', () => { b.focus(); use(b); });
  game.input.onNav((go) => {
    const at = all.includes(document.activeElement) ? document.activeElement : all[1];
    if (go === 'back') return game.pause(false);
    if (go === 'ok') return use(at);
    const a = at.getBoundingClientRect(), ax = a.left + a.width / 2, ay = a.top + a.height / 2;
    let best = null;
    for (const b of all) {
      if (b === at) continue;
      const r = b.getBoundingClientRect(), dx = r.left + r.width / 2 - ax, dy = r.top + r.height / 2 - ay, same = Math.abs(dy) < a.height * 0.5;
      const ok = { up: dy < 0 && !same, down: dy > 0 && !same, left: same && dx < 0, right: same && dx > 0 }[go];
      const cost = go === 'up' || go === 'down' ? Math.abs(dy) * 10 + Math.abs(dx) : Math.abs(dx);
      if (ok && (!best || cost < best.cost)) best = { b, cost };
    }
    (best?.b ?? at).focus({ focusVisible: true }); (best?.b ?? at).scrollIntoView({ block: 'nearest' });
  });
  return {
    update() {
      const on = game.state.paused;
      if (on !== was) { was = on; menu.style.display = on ? '' : 'none'; if (on) { paint(); all[1].focus({ focusVisible: true }); } else document.activeElement?.blur(); }
      if (on) paint();
    },
  };
}
