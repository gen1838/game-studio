// A minds file: the smallest one that flies. It shows the shape, not the way.
export function createMind(about) {
  return {
    think(s) {
      const foe = s.seen.find(k => k.side !== about.side);
      if (!foe) return { steer: s.me.dir, fire: false, warn: false };
      return { steer: foe.pos.map((x, i) => x - s.me.pos[i]), fire: true, warn: false };
    },
  };
}
