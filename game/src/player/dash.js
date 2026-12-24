// The dash. It owns the cooldown: every readiness cue reads dash.cooldownTicks.
export function newDash() {
  return { cooldownTicks: 0, activeTicks: 0, dir: 1, travelled: 0 };
}

export function dashReady(dash) {
  return dash.cooldownTicks === 0;
}

// Called once per accepted-or-rejected press. Nothing is queued.
export function tryDash(dash, player, rules, emit) {
  if (dash.cooldownTicks > 0) return emit('dash_rejected', { reason: 'recharging' });
  if (!player.grounded && player.airTicks > rules.dash.ledge_grace_ticks) {
    return emit('dash_rejected', { reason: 'airborne' });
  }
  dash.cooldownTicks = rules.dash.cooldown_ticks;
  dash.activeTicks = rules.dash.duration_ticks;
  dash.dir = player.dir;
  dash.travelled = 0;
  player.vy = 0;
  // A late dash starts from the ledge just left, so the short fall cannot clip the far side.
  if (!player.grounded) player.y = player.ledgeY;
  emit('dash_started', { x: player.x, dir: dash.dir });
}

// Returns the horizontal distance the dash wants to move this tick.
export function dashStep(dash, rules) {
  return (dash.dir * rules.dash.range_world_units) / rules.dash.duration_ticks;
}

export function endDash(dash, player, reason, emit) {
  dash.activeTicks = 0;
  emit('dash_ended', { x: player.x, reason });
}

export function tickCooldown(dash, emit) {
  if (dash.cooldownTicks === 0) return;
  dash.cooldownTicks -= 1;
  if (dash.cooldownTicks === 0) emit('dash_ready', {});
}
