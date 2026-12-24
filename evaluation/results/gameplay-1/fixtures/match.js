// Match loop. Owner: technical lead. Runs at 60 ticks a second.
// World: x grows to the right, y grows upwards.
// player.aim is in radians, clockwise from +x, as the touch stick reports it.
import tuning from './tuning.json' with { type: 'json' };
import { createThrow, updateThrow, resetThrow } from './throw.js';

export function createPlayer(id, spawn) {
  return { id, spawn, pos: { ...spawn }, aim: 0, hp: 3, stagger: 0, throw: createThrow() };
}

export function createMatch(players) {
  return { tick: 0, round: 1, paused: false, players, balls: [] };
}

export function startRound(m) {
  m.tick = 0;
  m.round += 1;
  m.balls.length = 0;
  for (const p of m.players) {
    p.pos = { ...p.spawn };
    p.hp = 3;
    p.stagger = 0;
    resetThrow(p.throw, 'round');
  }
}

export function setPaused(m, paused) {
  if (paused && !m.paused) for (const p of m.players) resetThrow(p.throw, 'pause');
  m.paused = paused;
}

export function hitPlayer(m, p) {
  p.hp -= 1;
  p.stagger = tuning.staggerTicks;
  resetThrow(p.throw, 'hit');
}

export function step(m, inputs) {
  if (m.paused) {
    for (const p of m.players) inputs[p.id].drain();
    return;
  }
  m.tick += 1;
  for (const p of m.players) {
    if (p.stagger > 0) p.stagger -= 1;
    updateThrow(p.throw, p, inputs[p.id].drain(), m);
  }
  stepBalls(m);
}

function stepBalls(m) {
  for (let i = m.balls.length - 1; i >= 0; i--) {
    const b = m.balls[i];
    b.age += 1;
    b.x += b.vx / 60;
    b.y += b.vy / 60;
    if (b.age > tuning.ballLifeTicks) { m.balls.splice(i, 1); continue; }
    for (const p of m.players) {
      if (p.id === b.owner && b.age < tuning.ballGraceTicks) continue;
      if (Math.hypot(p.pos.x - b.x, p.pos.y - b.y) < 0.6) {
        hitPlayer(m, p);
        m.balls.splice(i, 1);
        break;
      }
    }
  }
}
