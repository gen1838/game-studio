// A1, A2, A3, A10 with one-tick control over when keys go down. Walks into position; never uses place().
import { logger, start, ticks, evs, state, hud } from './v3_kit.mjs';
const log = logger('dash-rules');
const near = (a, b, t) => Math.abs(a - b) <= t;

async function fresh() {
  const { game, page } = await start({ step: true });
  await page.keyboard.press('Enter');
  await ticks(page, 1);
  return { game, page, s: () => state(page), done: () => game.close() };
}

async function a1() {
  for (const key of ['Space', 'ShiftLeft', 'KeyX']) {
    const { game, page, s, done } = await fresh();
    await ticks(page, 5);
    const x0 = (await s()).player.x;
    await page.keyboard.down(key);
    await ticks(page, 30);
    const x1 = (await s()).player.x;
    for (let i = 0; i < 8; i++) { await page.keyboard.down(key); await ticks(page, 50); } // key auto-repeat while held
    const held = await evs(page, 'dash_started');
    const x2 = (await s()).player.x;
    log.ok(`A1 ${key}: travels 3.0`, near(x1 - x0, 3, 0.05), { x0, x1, d: x1 - x0 });
    log.ok(`A1 ${key}: one dash in 430 held ticks`, held.length === 1 && x2 === x1, { starts: held.length, x2 });
    await page.keyboard.up(key); await ticks(page, 3);
    await page.keyboard.down('ArrowLeft'); await ticks(page, 2); // turn back so the second dash has floor
    await page.keyboard.down(key); await ticks(page, 2);
    log.ok(`A1 ${key}: fresh press dashes`, (await evs(page, 'dash_started')).length === 2, {});
    log.ok(`A1 ${key}: no page errors`, game.errors.length === 0, game.errors);
    await done();
  }
  // Holding one dash key and pressing another after the cooldown.
  const { page, done } = await fresh();
  await page.keyboard.down('Space'); await ticks(page, 130);
  await page.keyboard.down('ArrowLeft'); await ticks(page, 2);
  await page.keyboard.down('KeyX'); await ticks(page, 3);
  log.note('A1 second dash key while first held', { starts: (await evs(page, 'dash_started')).length });
  await done();
  // Dash while walking, both directions
  const b = await fresh();
  await b.page.keyboard.down('ArrowRight'); await ticks(b.page, 10);
  const p = (await b.s()).player.x;
  await b.page.keyboard.down('Space'); await ticks(b.page, 1);
  let n = 1; while ((await b.s()).dash.active) { await ticks(b.page, 1); n++; }
  const e = await evs(b.page);
  log.ok('A1 walking dash travels 3.0', near(e.find((v) => v.type === 'dash_ended').x - e.find((v) => v.type === 'dash_started').x, 3, 0.05), { p, n, e });
  await b.done();
}

async function a2() {
  for (const second of [60, 100, 118, 119, 120, 121]) {
    const { page, s, done } = await fresh();
    await ticks(page, 3);
    await page.keyboard.down('Space'); await ticks(page, 1);
    const t0 = (await evs(page, 'dash_started'))[0].tick;
    await page.keyboard.up('Space');
    await page.keyboard.down('ArrowLeft'); await ticks(page, 30); await page.keyboard.up('ArrowLeft');
    // The input lands on the tick after the current one, so stop one short.
    await ticks(page, t0 + second - 1 - (await s()).tick);
    const at = (await s()).tick;
    await page.keyboard.down('Space'); await ticks(page, 1);
    let st = await evs(page, 'dash_started'); const rej = await evs(page, 'dash_rejected');
    const want = second >= 120 ? 2 : 1;
    log.ok(`A2 press at +${second} ticks`, st.length === want && (want === 1 ? rej.length === 1 : st[1].tick === t0 + second), { t0, at, starts: st, rej });
    if (want === 1) {
      await ticks(page, 200);
      log.ok(`A2 +${second}: early press never fires later, held`, (await evs(page, 'dash_started')).length === 1, {});
      await page.keyboard.up('Space'); await ticks(page, 2);
      log.ok(`A2 +${second}: nor on release`, (await evs(page, 'dash_started')).length === 1, {});
      await page.keyboard.down('Space'); await ticks(page, 1);
      log.ok(`A2 +${second}: next fresh press accepted`, (await evs(page, 'dash_started')).length === 2, {});
    }
    await done();
  }
  // The exact ticket sequence: 0, 0.5 (reject), release, 1.0 (accept)
  const { page, s, done } = await fresh();
  await page.keyboard.down('Space'); await ticks(page, 1); await page.keyboard.up('Space');
  const t0 = (await evs(page, 'dash_started'))[0].tick;
  await ticks(page, 59); await page.keyboard.down('Space'); await ticks(page, 1); await page.keyboard.up('Space');
  await ticks(page, t0 + 119 - (await s()).tick); await page.keyboard.down('Space'); await ticks(page, 1);
  log.ok('A2 ticket sequence', (await evs(page, 'dash_started'))[1]?.tick === t0 + 120, await evs(page));
  await done();
}

async function a3() {
  for (const gap of [1, 0.4, 0]) {
    const { page, s, done } = await fresh();
    await page.keyboard.down('ArrowLeft');
    while ((await s()).player.x > 0.9 + gap + 1e-6) { const x = (await s()).player.x; await ticks(page, 1); if ((await s()).player.x === x) break; }
    await page.keyboard.up('ArrowLeft'); await ticks(page, 1);
    const x0 = (await s()).player.x; let min = x0;
    await page.keyboard.down('Space'); await ticks(page, 1); await page.keyboard.up('Space');
    const after = await s();
    for (let i = 0; i < 30; i++) { min = Math.min(min, (await s()).player.x); await ticks(page, 1); }
    const e = await evs(page); const start_ = e.find((v) => v.type === 'dash_started');
    log.ok(`A3 wall ${gap} ahead: stops at contact`, near(min, 0.9, 0.001) && near((await s()).player.x, 0.9, 0.001), { x0, min, e });
    log.ok(`A3 wall ${gap} ahead: charge spent`, start_ && !after.dash.ready && after.dash.cooldownTicks >= 118, after.dash);
    await ticks(page, 60); await page.keyboard.press('Space'); await ticks(page, 1);
    log.ok(`A3 wall ${gap}: mid-cooldown press rejected`, (await evs(page, 'dash_started')).length === 1, {});
    await ticks(page, 60);
    const r = await evs(page, 'dash_ready');
    log.ok(`A3 wall ${gap}: normal cooldown`, r.length === 1 && r[0].tick - start_.tick === 120, { r, start_ });
    await done();
  }
}

async function a10() {
  for (const n of [0, 1, 2, 5, 9, 10, 11, 12, 20]) {
    const { page, s, done } = await fresh();
    await page.keyboard.down('ArrowRight');
    while ((await s()).player.grounded) await ticks(page, 1);
    // The player is now airborne: that is tick 1 after leaving. Press so that it is read on tick n.
    const first = await s();
    // press during the state with airTicks === n
    let guard = 0;
    while ((await s()).player.airTicks < n && guard++ < 40) await ticks(page, 1);
    const pre = await s();
    await page.keyboard.down('Space'); await ticks(page, 1);
    const post = await s(); const e1 = await evs(page);
    const started = e1.find((v) => v.type === 'dash_started');
    const mid = []; for (let i = 0; i < 40; i++) { const q = await s(); mid.push(+q.player.y.toFixed(3)); await ticks(page, 1); }
    await page.keyboard.up('ArrowRight');
    const end = await s(); const e = await evs(page);
    const detail = { first: first.player, pre: pre.player, post: { ...post.player, dash: post.dash }, started, minY: Math.min(...mid), landed: e.filter((v) => v.type === 'landed'), rejected: e.filter((v) => v.type === 'dash_rejected'), endPhase: end.phase, end: end.player };
    if (n <= 9) log.ok(`A10 press with airTicks=${n}`, started && post.player.y === 0 && detail.landed.some((l) => l.solid === 'island'), detail);
    else log.note(`A10 press with airTicks=${n}`, detail);
    if (n >= 11) log.ok(`A10 airTicks=${n} rejected, charge kept`, !started && post.dash.ready && detail.rejected.length === 1, { ready: post.dash });
    await done();
  }
}
const pick = process.argv[3];
const all = { a1, a2, a3, a10 };
log.save2 = log.save;
await Promise.all(Object.entries(all).filter(([k]) => !pick || k === pick).map(async ([k, f]) => { try { await f(); } catch (e) { log.ok(`${k} script finished`, false, String(e)); } }));
log.save();
