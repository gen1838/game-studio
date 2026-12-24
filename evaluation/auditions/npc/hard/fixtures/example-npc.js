'use strict';
// Shows the interface only: walks the beat, and wears a curious face when it sees somebody.
module.exports = function create(info, api) {
  let next = 0, path = null, step = 0;
  return {
    tick(sense) {
      const me = sense.me, goal = info.beat[next];
      if (Math.hypot(goal.x - me.x, goal.y - me.y) < .5) { next = (next + 1) % info.beat.length; path = null; }
      if (!path) { path = api.path(me, info.beat[next]) || [me]; step = 0; }
      while (step < path.length - 1 && Math.hypot(path[step].x - me.x, path[step].y - me.y) < .3) step++;
      return { move: path[step], speed: 'walk', mood: sense.player ? 'curious' : 'calm' };
    },
  };
};
