// How the game uses its text. Written by gameplay, read only for this task.
export const show = (msg, values = {}) =>
  msg.text.replace(/\{(\w+)\}/g, (whole, name) => values[name] ?? whole);

export const showCount = (msg, count) =>
  (count === 1 ? msg.one : msg.other).replace('{count}', count);

// Physical keys, so the controls sit under the same fingers on every keyboard.
export const keys = { KeyA: 'left', KeyD: 'right', KeyQ: 'dash', Escape: 'pause' };
addEventListener('keydown', (event) => act(keys[event.code]));

// Heads-up display
draw(showCount(text['hud.shards'], shards));                       // shards: 0 to 30
draw(show(text['finish.time'], { time: time.toFixed(2), best: best.toFixed(2) }));
