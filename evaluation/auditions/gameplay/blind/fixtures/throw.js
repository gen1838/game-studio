// Charge and throw. Owner: gameplay.
import tuning from './tuning.json' with { type: 'json' };

export function createThrow() {
  return { mode: 'idle', startTick: 0, readyAt: 0 };
}

export function updateThrow(s, player, input, match) {
  const canStart = player.stagger === 0 && match.tick >= s.readyAt;

  if (s.mode === 'idle' && input.held && canStart) {
    s.mode = 'charging';
    s.startTick = match.tick;
    return;
  }

  if (s.mode === 'charging' && !input.held) {
    release(s, player, match);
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
    vy: -Math.sin(player.aim) * power,
    age: 0,
  });
  s.mode = 'idle';
  s.readyAt = match.tick + tuning.throwCooldownTicks;
}

// Called by match.js with 'hit', 'pause' or 'round'.
export function resetThrow(s, reason) {
  s.mode = 'idle';
}
