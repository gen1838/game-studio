import assert from 'node:assert/strict';
import test from 'node:test';
import { createInput } from '../../game/src/shell/input.js';

function setup() {
  const pad = { connected: true, axes: [0, 0], buttons: Array.from({ length: 17 }, () => ({ pressed: false })) };
  Object.defineProperty(globalThis, 'navigator', { value: { getGamepads: () => [pad] }, configurable: true });
  const actions = [];
  const input = createInput(new EventTarget(), (action) => { actions.push(action); return false; });
  return { pad, actions, input };
}

test('a gamepad button held through releaseAll needs a release and a fresh press', () => {
  for (const [index, action] of [[0, 'dash'], [2, 'dash'], [9, 'pause'], [8, 'restart']]) {
    const { pad, actions, input } = setup();
    pad.buttons[index].pressed = true; input.pollPad();
    assert.deepEqual(actions, [action]);
    // Losing focus can report both blur and visibilitychange.
    input.releaseAll(); input.releaseAll();
    for (let i = 0; i < 5; i++) input.pollPad();
    assert.deepEqual(actions, [action]);
    assert.equal(input.read().dashPressed, false);
    pad.buttons[index].pressed = false; input.pollPad();
    pad.buttons[index].pressed = true; input.pollPad();
    assert.deepEqual(actions, [action, action]);
    assert.equal(input.read().dashPressed, action === 'dash');
  }
});
test('held stick movement resumes after releaseAll', () => {
  const { pad, input } = setup();
  pad.axes[0] = 1; input.pollPad();
  assert.equal(input.read().move, 1);
  input.releaseAll();
  assert.equal(input.read().move, 0);
  input.pollPad();
  assert.equal(input.read().move, 1);
});
