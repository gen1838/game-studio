// Charge, throw and feint. Owner: gameplay.
import tuning from './tuning.json' with { type: 'json' };

// mode:
//   'idle'      no live press
//   'waiting'   pressed while not allowed to charge; remembered while the button stays down
//   'charging'  charge counts from startTick
// down: the button as this file last saw it, so a repeated 'down' is not a new press.
export function createThrow() {
  return { mode: 'idle', startTick: 0, readyAt: 0, down: false };
}

// Order inside a tick: start a remembered press if allowed, then take each edge in turn.
// Starting first means a release in the first allowed tick is a throw at minimum power.
export function updateThrow(s, player, input, match) {
  startIfAllowed(s, player, match);

  for (const edge of input.edges) {
    if (edge === 'down') {
      if (!s.down) {
        s.down = true;
        s.mode = 'waiting';
        startIfAllowed(s, player, match);
      }
    } else if (edge === 'up') {
      s.down = false;
      if (s.mode === 'charging') release(s, player, match);
      s.mode = 'idle';
    } else if (edge === 'feint' && s.mode === 'charging') {
      s.mode = 'idle';
      s.readyAt = match.tick + tuning.feintCooldownTicks;
    }
  }

  // Edges are drained unseen during a pause, so take the true state from the input.
  s.down = input.held;
}

function startIfAllowed(s, player, match) {
  if (s.mode === 'waiting' && player.stagger === 0 && match.tick >= s.readyAt) {
    s.mode = 'charging';
    s.startTick = match.tick;
  }
}

function release(s, player, match) {
  const charge = Math.min(1, (match.tick - s.startTick) / tuning.chargeTicksFull);
  const power = tuning.minPower + (tuning.maxPower - tuning.minPower) * charge;
  match.balls.push({
    owner: player.id,
    x: player.pos.x,
    y: player.pos.y,
    vx: Math.cos(player.aim) * power,
    vy: -Math.sin(player.aim) * power, // aim is clockwise, world y grows upwards
    age: 0,
  });
  s.readyAt = match.tick + tuning.throwCooldownTicks;
}

// Called by match.js with 'hit', 'pause' or 'round'.
// Always drops a charge or a remembered press. Only a new round clears the wait,
// because match.tick starts again from 0.
export function resetThrow(s, reason) {
  s.mode = 'idle';
  if (reason === 'round') {
    s.startTick = 0;
    s.readyAt = 0;
  }
  // A release during the pause is never seen here, so the next 'down' must count as a press.
  if (reason === 'pause') s.down = false;
}
