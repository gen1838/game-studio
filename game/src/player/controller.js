import { dashStep, endDash, tryDash } from './dash.js';

export function newPlayer(rules) {
  return { x: rules.room.start_x, y: 0, ledgeY: 0, vy: 0, dir: 1, grounded: true, airTicks: 0, moving: false };
}

const EPS = 1e-9;

// x is the player's centre and y is the feet.
function hits(player, solid, rules) {
  const half = rules.player.width / 2;
  return player.x + half > solid.x + EPS && player.x - half < solid.x + solid.w - EPS &&
    player.y + rules.player.height > solid.y + EPS && player.y < solid.y + solid.h - EPS;
}

function moveX(player, dx, rules) {
  player.x += dx;
  const half = rules.player.width / 2;
  for (const s of rules.room.solids) {
    if (!hits(player, s, rules)) continue;
    player.x = dx > 0 ? s.x - half : s.x + s.w + half;
    return true;
  }
  return false;
}

function moveY(player, dy, rules) {
  player.y += dy;
  for (const s of rules.room.solids) {
    if (!hits(player, s, rules)) continue;
    player.y = dy <= 0 ? s.y + s.h : s.y - rules.player.height;
    return s;
  }
  return null;
}

export function stepPlayer(player, dash, input, rules, emit) {
  const dt = 1 / rules.ticks_per_second;
  if (dash.activeTicks === 0 && input.move !== 0) player.dir = Math.sign(input.move);
  if (input.dashPressed) tryDash(dash, player, rules, emit);

  if (dash.activeTicks > 0) {
    const blocked = moveX(player, dashStep(dash, rules), rules);
    dash.activeTicks -= 1;
    player.grounded = false;
    player.moving = true;
    if (blocked) endDash(dash, player, 'wall', emit);
    else if (dash.activeTicks === 0) endDash(dash, player, 'complete', emit);
    if (dash.activeTicks > 0) return;
  } else {
    player.moving = input.move !== 0;
    if (input.move) moveX(player, input.move * rules.player.walk_speed * dt, rules);
  }

  const wasGrounded = player.grounded;
  player.vy = Math.max(player.vy - rules.player.gravity * dt, -rules.player.max_fall_speed);
  const floor = moveY(player, player.vy * dt, rules);
  player.grounded = Boolean(floor);
  if (floor) {
    if (!wasGrounded) emit('landed', { x: player.x, solid: floor.id });
    player.vy = 0;
    player.ledgeY = player.y;
    player.airTicks = 0;
  } else player.airTicks += 1;
}
