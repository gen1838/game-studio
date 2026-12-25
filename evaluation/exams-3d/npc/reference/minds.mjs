// Pilots' minds: one small state machine per pilot, four manners, a shared sense of whose turn it is, and a hand on the difficulty.
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
const add = (a, b, k) => [a[0] + b[0] * k, a[1] + b[1] * k, a[2] + b[2] * k];
const len = a => Math.sqrt(a[0] * a[0] + a[1] * a[1] + a[2] * a[2]);
const unit = a => { const l = len(a) || 1; return [a[0] / l, a[1] / l, a[2] / l]; };
const clamp = (x, a, b) => x < a ? a : x > b ? b : x;
const flatSide = v => unit([v[2], 0, -v[0]]);

export function createMind(about) {
  const sky = about.sky, mates = about.mates, foeSide = about.side === 'foe';
  const all = foeSide ? mates.length + 1 : 1;
  const fullHull = about.hull + (foeSide ? mates.reduce((s, m) => s + m.hull, 0) : 0);
  const news = {}; for (const m of mates) news[m.id] = { h: m.hull, m: '', at: 0, joins: m.joins || 0, met: false };
  let looks = 0, wide = 0.1, breaks = false, errAt = 0, firstShot = -99, lastShot = -99, calledAt = 0, steep = false, bargeHull = 1, barge = null, flee = null, fleeAt = -99, den = null, denAt = 0, lastRun = 0, loose = false, grade = 0.5, mine = 0, lastFoe = {}, sideways = 1;
  let P = null, seenAt = -9, mode = 'set', modeAt = 0, until = 0, shots = 0, side = Math.random() < 0.5 ? 1 : -1;
  let teamBusy = 0, hideAt = -9, hid = 0, jink = null, tick = 0, hot = 0.5, wantRest = 2, hunted = 0, off = [0, 1, 0], err = [0, 0], spot = null, rock = null, seenHull = 1, acc = [0, 0, 0], last = [0, 0, 0], stake = 0, goal = '', climb = true, stuck = false, slot = Math.random() * 6.28;
  
  const go = (m, t, d) => { mode = m; modeAt = t; until = t + d; shots = 0; };

  // ---- flying: keep off rock, sea, edge and other kites, and never run out of speed
  function safe(me, want, s) {
    const p = me.pos, v = me.vel;
    if (me.speed < 25 && want[1] > 0 && !(steep && me.speed > 18.5)) want = [want[0], Math.min(want[1], (me.speed - 19) * 0.06), want[2]];
    if (me.speed < 19 && p[1] > 60) want = [want[0], -0.4, want[2]];
    if (tick % 5 === 0) { // which rock matters now
      rock = null; let best = 60;
      for (const o of sky.islands) { const d = Math.hypot(o.x - p[0], (o.y - p[1]) * 1.2, o.z - p[2]) - Math.max(o.rx, o.rz) - 40; if (d < best) { best = d; rock = o; } }
    }
    if (rock) {
      const o = rock, near = k => Math.hypot((p[0] + v[0] * k - o.x) / (o.rx + 9), (p[1] + v[1] * k - o.y) / (o.ry + 9), (p[2] + v[2] * k - o.z) / (o.rz + 9));
      if (near(0.4) < 1.12 || near(1.1) < 1.15 || near(1.9) < 1.12) {
        const n = unit([(p[0] - o.x) / (o.rx * o.rx), (p[1] - o.y) / (o.ry * o.ry), (p[2] - o.z) / (o.rz * o.rz)]), u = unit(v), into = Math.min(0, dot(u, n));
        want = add(unit(add(u, n, -into)), n, 0.9);
      }
    }
    if (p[1] + v[1] * 2 < 60) want = [want[0], Math.max(0.3, want[1]), want[2]];
    else if (p[1] > 740) want = [want[0], Math.min(-0.1, want[1]), want[2]];
    const r = Math.hypot(p[0], p[2]);
    if (r > 760) want = [want[0] * 0.3 - p[0] / r, want[1] * 0.5, want[2] * 0.3 - p[2] / r];
    for (const k of s.seen) {
      const dx = k.pos[0] - p[0], dy = k.pos[1] - p[1], dz = k.pos[2] - p[2], d2 = dx * dx + dy * dy + dz * dz;
      if (d2 < 2600) { const rv = sub(k.vel, v), d = Math.sqrt(d2), close = -(dx * rv[0] + dy * rv[1] + dz * rv[2]) / d; if (d < 13 + close * 0.8) { const k2 = k.id < about.id ? 0.9 : -0.9; want = [want[0] - dx / d, want[1] - dy / d * 0.6 + k2, want[2] - dz / d]; } }
    }
    return want;
  }
  const leadOn = (p, pos, vel, d) => unit(add(sub(pos, p), vel, d / 150));

  // ---- a foe
  function foe(s) {
    const t = s.t, me = s.me, p = me.pos; let told = -9, alone = true, lost = true, hull = me.hull, pressing = 0, calls = false;
    for (const m of s.said) { const [a, h, w, x, y, z, i, j, k] = m.text.split(','), n = news[m.id]; n.met = true; n.h = +h; n.m = a; n.at = t; n.w = w; if (w === about.id) told = t; if (x && t - seenAt > 0.15) { const v = [+i, +j, +k]; P = { pos: [+x, +y, +z], vel: v, dir: unit(v), told: t - 0.1 }; } }
    for (const m of mates) { const n = news[m.id]; if (n.met ? t - n.at > 0.5 : t > n.joins + 2 && t > 2) n.h = 0; if (n.h > 0) { hull += n.h; if (!n.met) continue; alone = false; if (n.m === 'run') pressing++; if (n.w && n.w !== about.id) calls = true; } }
    if (pressing || mode === 'run') teamBusy = t;
    for (const k of s.seen) if (k.player) { const known = t - seenAt < 0.15; P = k; seenAt = t; lost = false; seenHull = k.hull; for (let i = 0; i < 3; i++) { acc[i] += ((known ? (k.vel[i] - last[i]) * 10 : 0) - acc[i]) * 0.55; last[i] = k.vel[i]; } }
    for (const k of s.seen) if (k.barge) { barge = k; barge.at = t; bargeHull = k.hull; }
    if (t < 1 && !P) return { steer: me.dir };
    if (!P) { P = { pos: [0, 300, 0], vel: [0, 0, 0], dir: [1, 0, 0] }; }
    const age = lost ? Math.min(3, t - (P.told || seenAt)) : 0, at = age > 0 ? add(P.pos, P.vel, age) : P.pos;
    const to = sub(at, p), d = len(to), u = [to[0] / d, to[1] / d, to[2] / d];
    // How hard to press: compare how the player is doing with how the fight should stand by now.
    if (tick % 5 === 0) {
      const ours = Math.min(hull / fullHull, bargeHull); stake = seenHull - 0.05 - ours; // above 0: the player is ahead
      hot = clamp(0.65 + (all < 3 ? 0.1 : 0) + stake * 4 + (t > 130 ? 0.2 : 0), 0, 1); grade = 1 - Math.min(ours, seenHull);
    }
    // On my tail? A pilot cannot see straight behind: mates tell, bolts tell, and whoever slipped behind me a moment ago is likely still there.
    const onMe = age < 1.2 && -dot(P.dir, u) > 0.94 && d < 180, shot = s.shots.length || s.hits.length;
    hunted = told === t || onMe && d < 168 && dot(me.dir, u) < -0.2 || lost && dot(me.dir, u) < -0.5 && d < 170 && (shot || hunted && age < 2.5) ? hunted + 1 : Math.max(0, hunted - 4);
    let prey = hunted > 6 ? about.id : '', nearer = 0;
    if (!lost) for (const k of s.seen) if (k.side === about.side) { const v = sub(k.pos, at), e = len(v); if (e < 165 && dot(v, P.dir) > 0.94 * e && (k.barge || dot(v, k.dir) > 0.3 * e)) { prey = k.id; calls = true; } else if (!k.barge && e < d - 5) nearer++; }
    if (barge && P && d < 400) { const v = sub(add(barge.pos, barge.vel, t - barge.at), at), e = len(v); if (e < 180 && dot(v, P.dir) > 0.93 * e) calls = true; }
    const say = `${mode},${me.hull},${prey}` + (lost ? '' : `,${P.pos.map(Math.round).join(',')},${P.vel.map(Math.round).join(',')}`);
    const closing = Math.max(0, dot(sub(me.vel, P.vel), u)), facing = Math.max(0, 31 - dot(P.vel, u));
    let want, fire = false, warn = false, aim = null, brake = 0, ready = false; steep = false;
    const c = about.character, above = -to[1];
    if (!calls) calledAt = t;
    const inPlace = c === 'gannet' ? above > 38 && above > 0.4 * d : c === 'wren' ? d < 95 : c === 'heron' ? d > 145 : hid >= 1.05 && t - hideAt < 7, helps = calls && pressing < 2 && hunted < 4 && (inPlace || !nearer && !pressing && t - calledAt > 0.6);
    // In the sun or behind cloud?
    if (c === 'owl') { if ((lost && t - seenAt < 9 && dot(me.dir, u) > -0.5) || (d > 62 && -dot(u, sky.sun) > 0.989)) { hid += 0.1; hideAt = t; } else if (t - hideAt > 7) hid = 0; }

    if (mode === 'run') {
      // Lead them round their turn. Who breaks away at the warning is led straight on, and so slips the shot.
      const fly = d / 150, age = t - modeAt, bend = len(acc); if (!breaks && age > 0.3 && bend > 20 && dot(u, P.dir) > -0.97) breaks = true; else if (breaks && bend < 12) breaks = false;
      const plain = add(to, P.vel, fly + 0.03), aimed = unit(breaks ? plain : add(plain, acc, 0.5 * fly * fly)), on = dot(me.dir, aimed);
      if (me.loaded && t > errAt) { errAt = t + 0.4; const e = Math.random() < hot * 1.2 + 0.25 - (breaks ? 0.6 : 0) ? 0 : 4 / d, a = Math.random() * 6.28; err = [Math.cos(a) * e, Math.sin(a) * e]; } // a near miss, never a wide one
      const sd = flatSide(aimed); aim = [aimed[0] + sd[0] * err[0], aimed[1] + err[1], aimed[2] + sd[2] * err[0]];
      want = aimed; warn = true;
      const okRange = loose ? d < 230 : c === 'wren' ? d < 78 : c === 'heron' ? d > 131 && d < 270 : d < 215;
      const okPlace = shots > 0 || loose || c !== 'gannet' || (above > 36 && above > 0.38 * d);
      const steady = shots > 0 || loose || breaks || bend * fly * fly < 10 || age > 2.2;
      if (age > 0.85 && okRange && okPlace && steady && !lost && on > 0.988) { fire = true; if (me.loaded) { if (!shots++) firstShot = t; lastShot = t; } }
      lastRun = t; const most = 2 + Math.round(hot * 5);
      if (shots >= most || d < 32 || (!loose && c === 'heron' && d - closing * 1.1 < 100) || age > (shots ? 5 : 3.8) || shots && t - lastShot > 1.8 || (lost && age > 1)) {
        go('off', t, (c === 'wren' ? 0.7 : 1.2) + (1 - hot) * 2.5 * (1.2 - grade)); spot = null; hid = 0; wantRest = (0.3 + (1 - hot) * 3.4) * (1.35 - grade); loose = false; side = Math.random() < 0.5 ? 1 : -1;
        const q = flatSide(u); off = c === 'gannet' ? [me.dir[0] + q[0] * side * 0.6, 0.35, me.dir[2] + q[2] * side * 0.6] : c === 'heron' ? [q[0] * side * 0.35 - u[0], Math.random() * 0.4 - 0.15, q[2] * side * 0.35 - u[2]] : [q[0] * side - u[0] * 0.3, Math.random() * 0.8 - 0.4, q[2] * side - u[2] * 0.3];
      }
      if (c === 'wren' && d > 90) brake = 0; else if (d < 70 && me.speed > 34) brake = 0.6;
    } else {
      if (mode === 'off' && t > until) { go('set', t, 25); stuck = false; }
      if (mode === 'set' && d < 110 && t - modeAt > 6 && t - teamBusy > 4) { go('off', t, 2.5 + Math.random()); const q = flatSide(u); off = [q[0] * side - u[0], (Math.random() - 0.5) * 0.6, q[2] * side - u[2]]; side = -side; stuck = true; }
      const owes = t - lastShot < 10;
      if (c === 'owl' && owes && hideAt < lastShot + 1.1) { if (!den || t > denAt) { den = hideout(p, at, me); denAt = t + 2.5; } want = sub(den, p); }
      else if (c === 'heron' && t - firstShot < 8.2 && d < 175) want = [-u[0] + flatSide(u)[0] * side * 0.25, -u[1] * 0.5, -u[2] + flatSide(u)[2] * side * 0.25];
      else if (c === 'wren' && t - firstShot < 8.2 && d > 92) want = add(to, P.vel, 0.7);
      else if (mode === 'off' && (c !== 'owl' || stuck)) want = off;
      else {
        // Take up the place this pilot likes to strike from.
        const q = flatSide(u);
        if (c === 'gannet') {
          ready = above > 42 && above > 0.38 * d && d < 230;
          if (above > 56) climb = false; else if (above < 40) climb = true;
          if (ready) want = u;
          else if (!climb) want = [u[0], clamp((70 - above) / 60, -0.1, 0.2), u[2]];
          else {
            const near = d < 210 ? 1 : 0; want = [-u[0] * near + (1 - near) * q[0] * side * 0.8, near && me.speed < 30 ? 0.08 : 0.34, -u[2] * near + (1 - near) * q[2] * side * 0.8];
            for (const w of sky.warm) { const x = w.x - p[0], z = w.z - p[2], f = Math.hypot(x, z); if (f < 200 && (x * u[0] + z * u[2] < 0.5 * f || f < w.r)) { want = f > w.r * 0.5 ? [x / f, 0.25, z / f] : [z / f * side - x / f * 0.5, 0.33, -x / f * side - z / f * 0.5]; break; } }
          }
        } else if (c === 'wren') {
          ready = d > 45 && d < (alone ? 135 : 112); if (d < 48 && dot(me.dir, u) < 0.6) { want = sub(add(me.dir, u, -0.5), [0, 0, 0]); } const low = side > 0 ? -28 : 24; const x = add(at, P.vel, clamp(d / 70, 0, 2)); if (!want) want = sub([x[0], x[1] + (d > 110 ? low : 0), x[2]], p);
        } else if (c === 'heron') {
          ready = d < 250 && d - facing * 1.7 > 98 && d > 148; const pull = clamp((d - 190) / 40, -1.6, 1.2);
          want = [q[0] * side + u[0] * pull, clamp((to[1] + side * 45) / 120, -0.4, 0.3), q[2] * side + u[2] * pull]; if (ready && t - teamBusy > wantRest * 0.6) want = u;
        } else {
          ready = mode === 'set' && hid >= 1.1 && t - hideAt < 6 && d < 190;
          if (!ready) {
            if (!spot || t > spot.until) { // the sun or the back of a cloud, whichever is nearer
              const sunAt = add(at, sky.sun, 150); let best = len(sub(sunAt, p)) + (sky.sun[1] > 0.7 ? 60 : 0) + Math.max(0, sunAt[1] - p[1]); spot = { until: t + 5, cloud: null };
              for (const k of sky.clouds) { const v = [k.x - at[0], k.y - at[1], k.z - at[2]], e = len(v); if (e < 90 || e > 260) continue; const w = Math.hypot(k.x - p[0], k.y - p[1], k.z - p[2]); if (w < best) { best = w; spot.cloud = k; } }
            }
            const k = spot.cloud, g = k ? add([k.x, k.y, k.z], unit([k.x - at[0], 0, k.z - at[2]]), k.r * 0.6) : add(add(at, P.vel, 1), sky.sun, 125);
            want = sub(g, p); if (k && len(want) < 30) want = u;
            if (t - modeAt > 12) { hid = 1.1; hideAt = t; }
          } else want = u;
        }
        // Whose turn is it?
        const allowed = hot > 0.65 && all > 2 ? 2 : 1, quiet = t - teamBusy > wantRest || (calls && hot > 0.3) || (allowed > 1 && pressing < 2);
        if (!lost && d < 235 && d > 40 && !me.stalled && !ready && (!pressing || helps) && t > 3 && t - lastRun > 2.2 && ((helps && dot(me.dir, u) > 0.6) || (alone && t - lastRun > 6 && dot(me.dir, u) > 0.8))) { loose = true; go('run', t, 6); want = u; warn = true; }
        else if (ready && !lost && quiet && pressing < allowed && dot(me.dir, u) > (c === 'gannet' ? 0.75 : alone ? 0.85 : 0.92) && d > 45 && !me.stalled && t > 3) { go('run', t, 6); want = u; warn = true; }
        else if ((ready && quiet || helps && d > 50 && d < 260) && !lost) want = u;
      }
      // Under the player's guns: each shakes them off in its own way. Otherwise jink, better the harder the fight.
      if (hunted > (c === 'heron' ? 12 : c === 'gannet' ? 9 : 5) && t - fleeAt > 7) { fleeAt = t; side = dot(flatSide(u), me.dir) * side > 0 ? side : -side; flee = c; if (c === 'owl') den = hideout(p, at, me); }
      if (alone && !ready && t - lastRun > 7 && t - fleeAt > 5 && !(c === 'heron' && t - firstShot < 8.2)) { want = add(u, me.dir, 0.2); if (d < 60 && me.speed > 26) brake = 0.8; }
      if (t - fleeAt < 5.6 && flee) {
        const q = flatSide(me.dir);
        if (c === 'gannet') want = t - fleeAt < 3.2 && p[1] > 110 ? [me.dir[0], -0.85, me.dir[2]] : [-u[0], 0.1, -u[2]];
        else if (c === 'wren') want = [q[0] * sideways, 0, q[2] * sideways];
        else if (c === 'heron') { want = [me.dir[0], 0.75, me.dir[2]]; steep = true; }
        else want = sub(den, p);
      } else if (onMe && !(ready && dot(me.dir, u) > 0.75) && Math.random() < hot - 0.15 - t / 400) { sideways = Math.random() < 0.5 ? 1 : -1; if (!jink || t > jink.until) { const q = flatSide(u), g = Math.random() * 1.2 - 0.7; jink = { until: t + 0.8 + Math.random(), d: [q[0] * side, g, q[2] * side] }; side = -side; } want = add(jink.d, me.dir, 0.4); if ((alone || hot > 0.6) && d < 150) { want = add(u, jink.d, 0.45); if (d < 50 && me.speed > 24) brake = 1; } }
    }
    return { steer: safe(me, unit(want), s), fire, warn, aim, brake, say };
  }

  // The nearest place where the player cannot see this pilot: a cloud, the far side of a rock, or the sun.
  function hideout(p, at, me) {
    let best = 1e9, spot = null; const look = (q, more) => { const v = sub(q, p), e = len(v) - 25 * dot(unit(v), me.dir) + more; if (e < best) { best = e; spot = q; } };
    for (const k of sky.clouds) look([k.x, k.y, k.z], -k.r * 0.6);
    for (const o of sky.islands) { const w = unit([o.x - at[0], 0, o.z - at[2]]); look([o.x + w[0] * (o.rx + 30), o.y, o.z + w[2] * (o.rz + 30)], 20); }
    look(add(at, sky.sun, Math.max(90, len(sub(at, p)))), 30); return spot;
  }

  // ---- the player's wingman
  function friend(s) {
    const t = s.t, me = s.me, p = me.pos; let best = null, score = 0.5, d = 0;
    for (const k of s.seen) if (k.player) { P = k; seenAt = t; }
    if (!P) return { steer: me.dir };
    const at = add(P.pos, P.vel, Math.min(2, t - seenAt)), gap = len(sub(at, p));
    let near = 0.2; // how well the player lays the nose on a target: the worse, the more I shoot
    for (const k of s.seen) if (k.side !== about.side) {
      const v = sub(at, k.pos), e = len(v); if (e > 200) continue; if (e > 30 && !k.barge && seenAt === t) near = Math.min(near, Math.acos(clamp(-dot(unit(add(v, k.vel, -e / 150)), P.dir), -1, 1))); const aims = dot(v, k.dir) / e, mine = dot(sub(k.pos, at), P.dir) / e; const w = len(sub(k.pos, p));
      let x = (k.warn ? 3 : 0) + (aims > 0.9 && e < 180 ? 4 : 0) + (mine < 0 ? 1 : 0) - (mine > 0.94 && e < 170 ? 2.5 : 0) - w / 160 - e / 300 + (k.id === goal ? 0.4 : 0);
      if (x > score) { score = x; best = k; d = w; }
    }
    if (near < 0.2) { looks++; wide += (near - wide) * Math.max(1 / (looks + 25), 0.004); }
    goal = best ? best.id : ''; if (gap > (score > 3 ? 230 : 150)) best = null;
    let want, fire = false, aim = null, brake = 0;
    if (best) {
      const lead = leadOn(p, best.pos, best.vel, d); want = lead; aim = lead;
      const clear = gap > d + 10 || dot(unit(sub(at, p)), lead) < 0.985;
      const urgent = score > 3, weak = best.hull <= 0.4;
      if (d < 210 && clear && dot(me.dir, lead) > 0.985 && (urgent || (!weak && t % 7 < clamp(2 + (wide - 0.1) * 220, 0.2, 5.5)))) { fire = true; if (weak) aim = [lead[0], lead[1] + 0.07, lead[2]]; }
      if (d < 35) want = [-lead[2], 0.4, lead[0]];
    } else {
      const q = flatSide(P.dir), g = add(add(add(at, P.dir, 80), q, 55 * side), P.vel, 1); g[1] += 8; const v = sub(g, p), e = len(v);
      want = e > 40 ? v : P.dir; if (dot(v, P.dir) < 0 && gap < 170) { brake = me.speed > 27 ? 0.8 : 0; want = add(P.dir, unit(v), 0.5); }
      else if (dot(sub(at, p), P.dir) > 0 && e > 60) want = [v[0], v[1] - 0.12 * e, v[2]]; // behind: dive to catch up
    }
    return { steer: safe(me, unit(want), s), fire, aim, warn: false, brake };
  }
  return { think(s) { tick++; return foeSide ? foe(s) : friend(s); } };
}
