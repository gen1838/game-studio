// Test builds only. The build script leaves this file out of production builds.
// Presses go through the same keyboard listeners a player uses.
export function installTestHook(sim, rules, buildId) {
  const planned = [];
  const events = [];
  const positions = [];
  globalThis.__studio = {
    build: buildId, rules, events, positions,
    state: () => ({
      phase: sim.phase, tick: sim.tick, attempt: sim.attempt,
      dash: { ready: sim.ready(), cooldownTicks: sim.dash.cooldownTicks, active: sim.dash.activeTicks > 0 },
      player: { ...sim.player },
    }),
    // Diagnostic scenarios only. Never used in a completion run.
    place(x, dir = 1) { sim.player.x = x; sim.player.dir = dir; },
    keyAt(tick, type, code) { planned.push({ tick, type, code }); },
  };
  return {
    beforeTick() {
      // Presses the real dash key a set number of ticks after walking off a ledge.
      if (globalThis.__studio.dashAfterLedge && sim.player.airTicks === globalThis.__studio.dashAfterLedge) {
        globalThis.__studio.dashAfterLedge = 0;
        for (const type of ['keydown', 'keyup']) window.dispatchEvent(new KeyboardEvent(type, { code: 'Space', bubbles: true, cancelable: true }));
      }
      const next = sim.tick + 1;
      for (let i = planned.length - 1; i >= 0; i--) {
        if (planned[i].tick !== next) continue;
        const [key] = planned.splice(i, 1);
        window.dispatchEvent(new KeyboardEvent(key.type, { code: key.code, bubbles: true, cancelable: true }));
      }
    },
    afterTick() { if (sim.phase !== 'title') positions.push([sim.attempt, sim.tick, +sim.player.x.toFixed(4), +sim.player.y.toFixed(4)]); },
    onEvent(e) { events.push(e); },
  };
}
