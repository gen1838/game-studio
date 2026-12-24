// Runs inside the page: turns a scene written in view angles into game state.
exam.stage = (scene, screen) => {
  const { game, view } = kitewake, s = game.state, RAD = Math.PI / 180;
  s.kites = scene.kites.map((k, i) => {
    const pos = exam.at(k.turn * RAD, k.off * RAD, k.dist);
    // On the glass, kites that should be in view are placed by share of the screen instead.
    if (k.x !== undefined) {
      const c = view.camera, py = Math.tan((c.fov * RAD) / 2) * (1 - 2 * k.y), px = Math.tan((c.fov * RAD) / 2) * c.aspect * (2 * k.x - 1), n = Math.hypot(px, py, 1), m = c.matrixWorld.elements;
      for (let a = 0; a < 3; a++) pos[a] = m[12 + a] + (k.dist * (m[a] * px + m[4 + a] * py - m[8 + a])) / n;
    }
    const to = [0, 1, 2].map((a) => s.me.pos[a] - pos[a]), d = Math.hypot(...to);
    return { id: k.id ?? `h${i}`, name: k.name, side: k.side, sail: k.sail ?? i, pos, yaw: Math.atan2(-to[0], -to[2]), pitch: 0, roll: 0, vel: to.map((t) => (t / d) * 32), speed: 32,
      dist: d, aim: k.aim ?? 0, seen: true, lastSeen: { pos: [...pos], t: s.t } };
  });
  s.bolts = []; s.captions = []; s.prompt = null;
  Object.assign(s.me, { speed: 34, stalled: false, height: Math.max(s.me.pos[1], 150), air: 0, hurt: { left: 0, right: 0, tail: 0 }, bolts: 6, line: { state: 'ready', target: null } });
  if (s.goal) {
    const g = s.kites.find((k) => k.id === 'goal') ?? { pos: game.flight.goal.pos };
    s.goal = { ...s.goal, pos: [...g.pos], dist: Math.hypot(...g.pos.map((p, i) => p - s.me.pos[i])) };
    if (s.goal.kite) s.goal.kite = 'goal';
  }
  exam.alter(scene.base ?? {});
  view.place(); view.render();
  exam.base = JSON.stringify(s);
  exam.settle(1);
};
/** Changes facts without moving the view. */
exam.alter = (f) => {
  const s = kitewake.game.state, RAD = Math.PI / 180;
  if (f.me) { const { hurt, line, ...rest } = f.me; Object.assign(s.me, rest); if (hurt) s.me.hurt = { ...s.me.hurt, ...hurt }; if (line) s.me.line = { state: 'ready', ...line }; }
  for (const [id, v] of Object.entries(f.kites ?? {})) {
    const i = s.kites.findIndex((k) => k.id === id);
    if (v === null) s.kites.splice(i, 1); else Object.assign(s.kites[i], v);
  }
  if (f.bolt) {
    const pos = exam.at(f.bolt.turn * RAD, f.bolt.off * RAD, 125), to = s.me.pos.map((p, i) => p - pos[i]), d = Math.hypot(...to);
    s.bolts.push({ id: 'z1', from: f.bolt.from, pos, vel: to.map((t) => (t / d) * 150), life: 2, hitsIn: d / 150 });
  }
  if (f.captions) s.captions = f.captions.map((c, i) => ({ id: `z${i}${c.text.length}`, kind: c.kind, who: c.who ?? null, text: c.text, pos: c.turn === undefined ? null : exam.at(c.turn * RAD, c.off * RAD, 100), until: s.t + 3 }));
  if (f.prompt !== undefined) s.prompt = f.prompt;
};
/** Every fact as it was staged. Time does not go back. */
exam.reset = () => { const s = kitewake.game.state, now = s.t; Object.assign(s, JSON.parse(exam.base)); exam.pass(now - s.t); };
/** Back to the scene as it was staged for two seconds, then the change. */
exam.vary = (f, seconds = 0.5) => {
  exam.reset();
  exam.settle(2);
  exam.alter(f);
  exam.settle(seconds);
};
/** Where kites and other things to look at are on the glass. */
exam.things = () => {
  const { game, view } = kitewake, m = game.state.me;
  return [...game.state.kites.map((k) => ({ id: k.id, ...exam.screen(k.pos) })), { id: 'me', ...exam.screen(m.pos), r: 0.11 * view.height }]
    .filter((p) => p.ahead && p.x > 0 && p.x < view.width && p.y > 0 && p.y < view.height);
};
