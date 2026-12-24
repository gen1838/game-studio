// Turns keyboard, gamepad and touch into { move, dashPressed } plus menu actions.
// A dash needs a fresh press: holding, key repeat and presses made before a run starts never count.
const KEYS = {
  ArrowLeft: 'left', KeyA: 'left', ArrowRight: 'right', KeyD: 'right',
  Space: 'dash', ShiftLeft: 'dash', ShiftRight: 'dash', KeyX: 'dash',
  Escape: 'pause', KeyP: 'pause', KeyR: 'restart', KeyM: 'mute', Enter: 'confirm',
};
const PAD = { 0: 'dash', 2: 'dash', 9: 'pause', 8: 'restart', 14: 'left', 15: 'right' };

export function createInput(target, onAction) {
  const held = new Set();
  // Gamepad actions ignored after releaseAll until they are seen released.
  const padBlocked = new Set();
  let dashPressed = false;
  let device = 'keyboard';
  const press = (source, action) => {
    const id = source + ':' + action;
    if (held.has(id)) return;
    held.add(id);
    // onAction returns true when a menu used the press, so it must not also dash.
    if (onAction(action, source)) return;
    if (action === 'dash') dashPressed = true;
  };
  const release = (source, action) => held.delete(source + ':' + action);
  const down = (action) => [...held].some((id) => id.endsWith(':' + action));

  target.addEventListener('keydown', (e) => {
    const action = KEYS[e.code];
    if (!action || e.ctrlKey || e.metaKey || e.altKey) return;
    // A key held since before a menu opened must not press the menu's button.
    if (e.repeat) return e.preventDefault();
    // Let focused buttons handle their own Enter and Space.
    if (e.target.closest?.('button') && (e.code === 'Enter' || e.code === 'Space')) return;
    e.preventDefault();
    device = 'keyboard';
    press(e.code, action);
  });
  target.addEventListener('keyup', (e) => {
    const action = KEYS[e.code];
    if (action) release(e.code, action);
  });

  function bindTouch(button, action) {
    const off = () => release('touch', action);
    button.addEventListener('pointerdown', (e) => {
      e.preventDefault();
      device = 'touch';
      button.setPointerCapture?.(e.pointerId);
      press('touch', action);
    });
    for (const type of ['pointerup', 'pointercancel', 'lostpointercapture']) button.addEventListener(type, off);
  }

  // Movement may resume while held. Everything else needs a fresh press.
  function blockPad() {
    for (const action of Object.values(PAD)) if (action !== 'left' && action !== 'right') padBlocked.add(action);
  }

  let hadPad = false;
  function pollPad() {
    const pad = [...(navigator.getGamepads?.() ?? [])].find((p) => p?.connected);
    if (!pad) {
      if (hadPad) { for (const action of Object.values(PAD)) release('pad', action); blockPad(); }
      hadPad = false;
      return;
    }
    hadPad = true;
    const now = new Set();
    for (const [index, action] of Object.entries(PAD)) if (pad.buttons[index]?.pressed) now.add(action);
    if (pad.axes[0] < -0.4) now.add('left');
    if (pad.axes[0] > 0.4) now.add('right');
    for (const action of new Set(Object.values(PAD))) {
      if (!now.has(action)) { padBlocked.delete(action); release('pad', action); }
      else if (!padBlocked.has(action)) { device = 'gamepad'; press('pad', action); }
    }
  }

  return {
    bindTouch, pollPad,
    device: () => device,
    read() {
      const input = { move: (down('right') ? 1 : 0) - (down('left') ? 1 : 0), dashPressed };
      dashPressed = false;
      return input;
    },
    clearPending() { dashPressed = false; },
    releaseAll() {
      held.clear();
      dashPressed = false;
      blockPad();
    },
  };
}
