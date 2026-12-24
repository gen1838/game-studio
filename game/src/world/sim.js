import { newDash, dashReady, tickCooldown } from '../player/dash.js';
import { newPlayer, stepPlayer } from '../player/controller.js';

// The whole game state. It only advances through tick(), so frame rate cannot change the rules.
export function createSim(rules, onEvent = () => {}) {
  const sim = { phase: 'title', tick: 0, attempt: 0, player: newPlayer(rules), dash: newDash() };
  const emit = (type, data) => onEvent({ type, tick: sim.tick, ...data });

  sim.start = () => {
    sim.tick = 0;
    sim.attempt += 1;
    sim.player = newPlayer(rules);
    sim.dash = newDash();
    sim.phase = 'playing';
    emit('run_started', { attempt: sim.attempt });
  };
  sim.pause = () => { if (sim.phase === 'playing') sim.phase = 'paused'; };
  sim.resume = () => { if (sim.phase === 'paused') sim.phase = 'playing'; };
  sim.toTitle = () => { sim.phase = 'title'; sim.attempt = 0; sim.player = newPlayer(rules); sim.dash = newDash(); };
  sim.ready = () => dashReady(sim.dash);
  sim.time = () => sim.tick / rules.ticks_per_second;

  sim.step = (input) => {
    if (sim.phase !== 'playing') return;
    sim.tick += 1;
    tickCooldown(sim.dash, emit);
    stepPlayer(sim.player, sim.dash, input, rules, emit);
    if (sim.player.y < rules.room.fail_y) {
      sim.phase = 'fallen';
      emit('fell', { x: sim.player.x });
    } else if (sim.player.grounded && sim.player.x >= rules.room.door_x - 0.3) {
      sim.phase = 'cleared';
      emit('cleared', { time: sim.time() });
    }
  };
  return sim;
}
