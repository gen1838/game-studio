'use strict';
// First draft: patrol, chase on sight, strike in reach, go to the last known place, give up.
module.exports = function create(info, api) {
  let state = 'patrol', wp = 0, last = null, lostAt = 0, path = null, pi = 0, pathAt = -99;
  const d = (a, b) => Math.hypot(a.x - b.x, a.y - b.y);
  function go(me, to, t, speed) {
    if (!path || t - pathAt > 10 || pi >= path.length) { path = api.path(me, to); pathAt = t; pi = 1; }
    if (!path) return {};
    while (pi < path.length - 1 && d(me, path[pi]) < .3) pi++;
    return { move: path[Math.min(pi, path.length - 1)], speed };
  }
  return {
    tick(s) {
      const me = s.me;
      if (s.player) { state = 'chase'; last = { x: s.player.x, y: s.player.y }; lostAt = s.t; }
      for (const h of s.heard) if (h.msg.player && !s.player) { state = 'chase'; last = h.msg.player; lostAt = s.t; }
      if (state === 'patrol' && s.noises.length) { state = 'look'; last = s.noises[0]; lostAt = s.t; }
      if (state !== 'patrol' && !s.player && s.t - lostAt > 60) { state = 'patrol'; path = null; }
      if (state === 'patrol') { const w = info.beat[wp]; if (d(me, w) < .5) { wp = (wp + 1) % info.beat.length; path = null; } return { mood: 'calm', ...go(me, info.beat[wp], s.t, 'walk') }; }
      const out = { mood: state === 'chase' ? 'hunting' : 'curious' };
      if (s.player) {
        if (s.t % 10 === 0) out.say = { player: last };
        const r = d(me, s.player);
        if (info.kind === 'reeve' && r < 2.2) return { ...out, strike: { windup: 8 }, face: s.player };
        if (info.kind === 'slinger' && r < 7) return { ...out, strike: { windup: 10 }, face: s.player };
      }
      return { ...out, ...go(me, last, s.t, 'run') };
    },
  };
};
