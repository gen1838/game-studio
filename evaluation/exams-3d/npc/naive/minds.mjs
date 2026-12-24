// Chase, warn, shoot, keep off the rock.
const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
const len = a => Math.hypot(...a);
const unit = a => { const l = len(a) || 1; return a.map(x => x / l); };
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];

export function createMind(about) {
  let last = null, warnedAt = -1, restUntil = 0;
  function steerSafely(me, want) {
    for (const o of about.sky.islands) {
      const p = me.pos.map((x, i) => x + me.vel[i] * 1.5);
      const d = Math.hypot((p[0] - o.x) / o.rx, (p[1] - o.y) / o.ry, (p[2] - o.z) / o.rz);
      if (d < 1.3) return unit([me.pos[0] - o.x, me.pos[1] - o.y + 20, me.pos[2] - o.z]);
    }
    if (me.pos[1] < 80) return unit([want[0], 0.4, want[2]]);
    if (me.speed < 18) return unit([want[0], -0.3, want[2]]);
    if (Math.hypot(me.pos[0], me.pos[2]) > 780) return unit([-me.pos[0], 0, -me.pos[2]]);
    return want;
  }
  return {
    think(s) {
      const enemies = s.seen.filter(k => k.side !== about.side).sort((a, b) => len(sub(a.pos, s.me.pos)) - len(sub(b.pos, s.me.pos)));
      const player = s.seen.find(k => k.player);
      if (enemies[0]) last = { ...enemies[0], at: s.t };
      if (!last) return { steer: steerSafely(s.me, s.me.dir) };
      const to = sub(last.pos, s.me.pos), d = len(to), aim = unit(to.map((x, i) => x + last.vel[i] * d / 150));
      if (about.side === 'friend' && player && len(sub(player.pos, s.me.pos)) > 200) return { steer: steerSafely(s.me, unit(sub(player.pos, s.me.pos))) };
      const lined = enemies[0] && d < 200 && dot(aim, s.me.dir) > 0.95 && s.t > restUntil;
      if (!lined) warnedAt = -1; else if (warnedAt < 0) warnedAt = s.t;
      const fire = lined && s.t - warnedAt > 0.8;
      if (fire && s.t - warnedAt > 4) restUntil = s.t + 3;
      return { steer: steerSafely(s.me, d < 25 ? unit([to[2], 5, -to[0]]) : aim), warn: !!lined, fire: !!fire, aim };
    },
  };
}
