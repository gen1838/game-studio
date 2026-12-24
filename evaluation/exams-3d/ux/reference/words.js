// Captions and prompts: real words, on dark cloth.
export function createWords({ hud, game, view }) {
  const box = document.createElement('div'); box.className = 'captions'; hud.append(box);
  const ask = document.createElement('div'); ask.className = 'prompt'; ask.innerHTML = '<kbd></kbd><span></span>'; hud.append(ask);
  const [key, what] = ask.children;
  let last = '';
  function side(pos) {
    if (!pos) return 0;
    const m = view.camera.matrixWorldInverse.elements, x = m[0] * pos[0] + m[4] * pos[1] + m[8] * pos[2] + m[12], z = m[2] * pos[0] + m[6] * pos[1] + m[10] * pos[2] + m[14];
    return Math.abs(x) < 0.35 * Math.abs(z) && z < 0 ? 0 : Math.sign(x);
  }
  return {
    update() {
      const { captions, prompt } = game.state, mode = game.settings.captions;
      const list = captions.filter((c) => mode === 'all' || (mode === 'speech' && c.kind === 'speech')).sort((a, b) => (a.kind === 'speech' ? -1 : 1) - (b.kind === 'speech' ? -1 : 1));
      const now = JSON.stringify(list.map((c) => [c.id, c.text, c.kind === 'sound' ? side(c.pos) : 0]));
      if (now !== last) {
        last = now;
        box.replaceChildren(...list.map((c) => {
          const p = document.createElement('p'), s = c.kind === 'sound' ? side(c.pos) : 0; p.className = `${c.kind} side${s}`;
          if (c.who) { const b = document.createElement('b'); b.textContent = c.who; p.append(b, ' '); }
          if (s < 0) p.insertAdjacentHTML('beforeend', '<i class="arrow left"></i>');
          p.append(Object.assign(document.createElement('span'), { textContent: c.text }));
          if (s > 0) p.insertAdjacentHTML('beforeend', '<i class="arrow right"></i>');
          return p;
        }));
      }
      ask.style.display = prompt ? '' : 'none';
      if (prompt) {
        const d = game.input.device, label = d === 'touch' ? '' : game.input.label(d, prompt.action);
        if (key.textContent !== label) key.textContent = label;
        key.style.display = label ? '' : 'none';
        if (what.textContent !== prompt.text) what.textContent = prompt.text;
      }
    },
  };
}
