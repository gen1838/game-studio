import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';
import { createClock } from '../../game/src/world/clock.js';
import { createSim } from '../../game/src/world/sim.js';

const rules = JSON.parse(readFileSync(new URL('../../game/rules/DASH_RULES.json', import.meta.url)));
const DASH = { move: 0, dashPressed: true }, IDLE = { move: 0, dashPressed: false }, RIGHT = { move: 1, dashPressed: false };
function fresh() { const log = []; const sim = createSim(rules, (e) => log.push(e)); sim.start(); return { sim, log }; }

test('frame rate does not change the dash', () => {
  const ends = [30, 60, 75, 144, 240].map((fps) => {
    const { sim } = fresh(); const clock = createClock(rules.ticks_per_second);
    let press = true, ticks = 0;
    while (ticks < 60) for (let n = clock.ticksFor(1000 / fps); n > 0 && ticks < 60; n--, ticks++) { sim.step(press ? DASH : IDLE); press = false; }
    return sim.player.x;
  });
  assert.equal(new Set(ends).size, 1);
});
test('one second of frames is one second of ticks', () => {
  for (const fps of [30, 60, 144]) {
    const clock = createClock(120); let n = 0;
    for (let i = 0; i < fps * 10; i++) n += clock.ticksFor(1000 / fps);
    assert.ok(Math.abs(n - 1200) <= 1, `${fps} FPS gave ${n}`);
  }
});
test('ledge grace accepts a slightly late press and rejects a later one', () => {
  for (const [late, type] of [[10, 'dash_started'], [11, 'dash_rejected']]) {
    const { sim, log } = fresh();
    while (sim.player.grounded) sim.step(RIGHT);
    while (sim.player.airTicks < late) sim.step(RIGHT);
    sim.step({ move: 1, dashPressed: true });
    assert.equal(log.at(-1).type, type);
  }
});
// Walks off the first ledge, presses dash `late` ticks after leaving it, then runs until landing or falling.
function lateDash(late, room = rules.room) {
  const log = []; const sim = createSim({ ...rules, room }, (e) => log.push(e)); sim.start();
  for (let i = 0; i < 60; i++) sim.step(IDLE);
  const ledge = sim.player.y;
  while (sim.player.grounded) sim.step(RIGHT);
  while (sim.player.airTicks < late) sim.step(RIGHT);
  log.length = 0;
  sim.step({ move: 1, dashPressed: true });
  const y = sim.player.y;
  while (sim.phase === 'playing' && !sim.player.grounded) sim.step(RIGHT);
  return { sim, log, ledge, y };
}
test('a late dash starts at ledge height and lands on the island', () => {
  for (const late of [1, 5, 10]) {
    const { log, ledge, y } = lateDash(late);
    assert.equal(y, ledge, `${late} ticks late`);
    assert.equal(log.find((e) => e.type === 'landed')?.solid, 'island', `${late} ticks late`);
  }
});
test('a press after the grace window falls and keeps the charge', () => {
  const { sim, log } = lateDash(11);
  assert.deepEqual(log.map((e) => e.type), ['dash_rejected', 'fell']); assert.ok(sim.ready());
});
test('a late dash uses the height of the ledge it left, not zero', () => {
  const lowered = { ...rules.room, solids: rules.room.solids.map((s) => ({ ...s, y: s.y - 1 })) };
  const { log, ledge, y } = lateDash(10, lowered);
  assert.equal(ledge, -1); assert.equal(y, ledge);
  assert.equal(log.find((e) => e.type === 'landed')?.solid, 'island');
});
test('direction cannot change in the middle of a dash', () => {
  const { sim } = fresh(); sim.step(DASH);
  for (let i = 0; i < 23; i++) sim.step({ move: -1, dashPressed: false });
  assert.ok(Math.abs(sim.player.x - 5.6) < 1e-9);
});
test('restart in the middle of a dash clears it', () => {
  const { sim } = fresh(); sim.step(DASH); sim.step(IDLE); sim.start(); sim.step(IDLE);
  assert.equal(sim.player.x, rules.room.start_x); assert.ok(sim.ready());
});
test('nothing advances while paused', () => {
  const { sim } = fresh(); sim.step(DASH); sim.pause();
  const before = JSON.stringify(sim); for (let i = 0; i < 50; i++) sim.step(RIGHT);
  assert.equal(JSON.stringify(sim), before);
});
