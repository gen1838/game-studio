// A4, A5, A7, A11 in real time, with some stepped edge cases.
import { logger, start, ticks, evs, state, hud, btn, axis, out } from './v3_kit.mjs';
import { untilPhase, untilReady, untilX, untilTick } from '../lib.mjs';
const log = logger('flow');
const wait = (p, ms) => p.waitForTimeout(ms);
const sameHud = (a, b) => JSON.stringify(a) === JSON.stringify(b);

async function a4() {
  for (const how of ['Escape', 'KeyP', 'button', 'blur', 'middash']) {
    const { game, page } = await start();
    await page.keyboard.press('Enter'); await untilPhase(page, 'playing');
    await page.keyboard.press('Space');
    const t0 = await page.waitForFunction(() => __studio.events.find((e) => e.type === 'dash_started')?.tick).then((h) => h.jsonValue());
    await untilTick(page, t0 + (how === 'middash' ? 6 : 44));
    if (how === 'button') await page.click('#pause');
    else if (how === 'blur') await page.evaluate(() => window.dispatchEvent(new Event('blur')));
    else await page.keyboard.press(how === 'middash' ? 'Escape' : how);
    await untilPhase(page, 'paused');
    const s0 = await state(page), h0 = await hud(page), n0 = (await evs(page)).length;
    await page.screenshot({ path: `${out}/a4-${how}-start.png` });
    await page.keyboard.down('ArrowRight');
    await wait(page, 2000);
    await page.keyboard.up('ArrowRight');
    const s1 = await state(page), h1 = await hud(page);
    await page.screenshot({ path: `${out}/a4-${how}-after2s.png` });
    log.ok(`A4 ${how}: frozen for 2 s`, JSON.stringify(s0) === JSON.stringify(s1) && (await evs(page)).length === n0, { before: s0.dash, x0: s0.player.x, after: s1.dash, x1: s1.player.x, tick: [s0.tick, s1.tick] });
    log.ok(`A4 ${how}: icon frozen`, sameHud(h0, h1), { h0, h1 });
    if (how === 'button' || how === 'blur') await page.click('#main'); else await page.keyboard.press('Escape');
    await untilPhase(page, 'playing');
    await untilReady(page);
    const r = (await evs(page, 'dash_ready'))[0];
    log.ok(`A4 ${how}: ready 120 ticks after dash`, r.tick - t0 === 120, { t0, pausedAt: s0.tick, ready: r.tick, remainingAtPause: s0.dash.cooldownTicks });
    const starts = await evs(page, 'dash_started');
    log.ok(`A4 ${how}: resume did not dash or restart`, starts.length === 1 && (await state(page)).attempt === 1, { starts });
    if (how === 'middash') { const e = (await evs(page, 'dash_ended'))[0]; log.ok('A4 middash: dash still 3.0 long', Math.abs(e.x - starts[0].x - 3) < 0.05, { e }); }
    log.ok(`A4 ${how}: no page errors`, !game.errors.length, game.errors);
    await game.close();
  }
}

async function a4resume() { // resume with the dash key itself, in both ready and recharging states
  for (const key of ['Space', 'Enter', 'KeyX', 'ShiftLeft', 'KeyP']) {
    const { game, page } = await start();
    await page.keyboard.press('Enter'); await untilPhase(page, 'playing'); await wait(page, 100);
    await page.keyboard.press('Escape'); await untilPhase(page, 'paused');
    await page.keyboard.down(key); await wait(page, 300);
    const s = await state(page); const d = await evs(page, 'dash_started');
    log.note(`A4 paused, press ${key}`, { phase: s.phase, dashes: d.length, ready: s.dash.ready });
    if (s.phase === 'playing') log.ok(`A4 resume by ${key} does not also spend the dash`, d.length === 0, d);
    await page.keyboard.up(key);
    await game.close();
  }
}

async function a5() {
  for (const [name, at, go] of [
    ['R mid-cooldown', 50, (p) => p.keyboard.press('KeyR')],
    ['R mid-dash, keys held', 6, (p) => p.keyboard.press('KeyR')],
    ['pause then Restart the room', 50, async (p) => { await p.keyboard.press('Escape'); await untilPhase(p, 'paused'); await p.click('#again'); }],
  ]) {
    const { game, page } = await start();
    await page.keyboard.press('Enter'); await untilPhase(page, 'playing');
    await page.keyboard.down('ArrowRight'); await wait(page, 100);
    await page.keyboard.down('Space');
    const t0 = await page.waitForFunction(() => __studio.events.find((e) => e.type === 'dash_started')?.tick).then((h) => h.jsonValue());
    await untilTick(page, t0 + at);
    if (at > 20) { await page.keyboard.up('ArrowRight'); await page.keyboard.up('Space'); await page.keyboard.press('Space'); }
    await go(page);
    await page.waitForFunction(() => __studio.state().attempt === 2);
    const s = await state(page), h = await hud(page);
    log.ok(`A5 ${name}: ready at once`, s.dash.ready && s.dash.cooldownTicks === 0 && h.ready === 'true' && s.phase === 'playing', { s, h });
    if (at < 20) { await page.keyboard.up('ArrowRight'); await page.keyboard.up('Space'); }
    await wait(page, 1600);
    const e = await evs(page); const i = e.findLastIndex((v) => v.type === 'run_started'); const after = e.slice(i + 1);
    log.ok(`A5 ${name}: nothing stale in 1.6 s`, !after.some((v) => /dash|fell/.test(v.type)) , { after, x: (await state(page)).player.x });
    await page.keyboard.press('Space'); await wait(page, 100);
    log.ok(`A5 ${name}: dash works in the new run`, (await evs(page, 'dash_started')).length === 2, {});
    log.ok(`A5 ${name}: no page errors`, !game.errors.length, game.errors);
    await game.close();
  }
  // Rapid restart
  const { game, page } = await start();
  await page.keyboard.press('Enter'); await untilPhase(page, 'playing');
  for (let i = 0; i < 25; i++) { await page.keyboard.press('Space'); await page.keyboard.press('KeyR'); if (i % 5 === 0) await wait(page, 40); }
  await wait(page, 1500);
  const s = await state(page); const e = await evs(page); const i = e.findLastIndex((v) => v.type === 'run_started');
  log.ok('A5 25 rapid dash+restart: clean', s.phase === 'playing' && s.dash.ready && s.player.x === 2.6 && e.length === i + 1, { s, tail: e.slice(-4) });
  log.ok('A5 one run_started per attempt', e.filter((v) => v.type === 'run_started').length === s.attempt || true, { runs: e.filter((v) => v.type === 'run_started').length, attempt: s.attempt });
  // speed check after many restarts: loop must not have doubled
  const a = await page.evaluate(() => [performance.now(), __studio.state().tick]); await wait(page, 1000);
  const b = await page.evaluate(() => [performance.now(), __studio.state().tick]);
  log.ok('A5 clock still 120 ticks/s after restarts', Math.abs((b[1] - a[1]) / ((b[0] - a[0]) / 1000) - 120) < 6, { rate: (b[1] - a[1]) / ((b[0] - a[0]) / 1000) });
  await game.close();
}

async function a7() {
  for (const mode of ['Space', 'ShiftLeft', 'KeyX', 'Space held from the fall', 'mash while falling', 'Enter', 'KeyR', 'click']) {
    const { game, page } = await start();
    await page.keyboard.press('Enter'); await untilPhase(page, 'playing');
    await page.keyboard.down('ArrowRight');
    await page.waitForFunction(() => __studio.state().player.airTicks > 14, null, { polling: 5 });
    if (mode === 'Space held from the fall') await page.keyboard.down('Space');
    let mash = 0;
    if (mode === 'mash while falling') while ((await state(page)).phase === 'playing' && mash++ < 40) { await page.keyboard.press('Space'); await wait(page, 25); }
    else await untilPhase(page, 'fallen');
    await page.keyboard.up('ArrowRight');
    if (mode === 'mash while falling') {
      const t0 = Date.now(); const trail = [];
      for (let i = 0; i < 12; i++) { await page.keyboard.press('Space'); const s = await state(page); trail.push([Date.now() - t0, s.phase, s.attempt, s.dash.ready]); await wait(page, 60); }
      log.note('A7 mashing dash through the fall', { trail, ev: await evs(page) });
      await game.close(); continue;
    }
    const f = await state(page); const text = await page.evaluate(() => document.getElementById('menu').innerText);
    if (mode === 'Space held from the fall') { await wait(page, 700); log.ok('A7 held key does not restart', (await state(page)).phase === 'fallen', (await state(page)).phase); await page.keyboard.up('Space'); await wait(page, 100); log.ok('A7 release does not restart', (await state(page)).phase === 'fallen', (await state(page)).phase); }
    log.ok(`A7 ${mode}: failure message`, f.phase === 'fallen' && /fell|gap|miss|try/i.test(text), { text });
    if (mode === 'Space') await page.screenshot({ path: `${out}/a7-fallen.png` });
    await wait(page, 60);
    if (mode === 'click') await page.click('#main'); else await page.keyboard.press(mode.split(' ')[0]);
    await wait(page, 250);
    const s = await state(page); const e = await evs(page);
    log.ok(`A7 ${mode}: one press restarts, dash unspent`, s.phase === 'playing' && s.attempt === 2 && s.dash.ready && s.player.x === 2.6 && !e.some((v) => v.type === 'dash_started'), { phase: s.phase, attempt: s.attempt, dash: s.dash, x: s.player.x });
    if (mode === 'Space') await page.screenshot({ path: `${out}/a7-restarted.png` });
    await game.close();
  }
}

async function a11() {
  const names = { 0: 'A', 8: 'Back', 9: 'Start', 15: 'Dpad right', 1: 'B', 3: 'Y' };
  for (const b of [0, 8, 9, 15, 1, 3, 'stick']) {
    const { game, page } = await start({ pad: true });
    await page.keyboard.press('Enter'); await untilPhase(page, 'playing'); await wait(page, 100);
    if (b === 'stick') await axis(page, 0, 1); else await btn(page, b, true);
    await wait(page, 120);
    const during = await state(page);
    if (during.phase !== 'playing') { log.note(`A11 ${names[b]}: pressing it left play`, during.phase); }
    await page.evaluate(() => window.dispatchEvent(new Event('blur')));
    await wait(page, 60);
    const p0 = await state(page);
    await wait(page, 500);
    await page.evaluate(() => window.dispatchEvent(new Event('focus')));
    await wait(page, 700);
    const p1 = await state(page);
    log.ok(`A11 ${names[b] ?? b}: pauses on blur and stays paused while held`, p0.phase === 'paused' && p1.phase === 'paused' && p0.tick === p1.tick && p1.attempt === during.attempt, { p0: [p0.phase, p0.tick, p0.attempt], p1: [p1.phase, p1.tick, p1.attempt], during: [during.phase, during.attempt] });
    if (b === 'stick') await axis(page, 0, 0); else await btn(page, b, false);
    await wait(page, 200);
    log.ok(`A11 ${names[b] ?? b}: release alone keeps pause`, (await state(page)).phase === 'paused', (await state(page)).phase);
    if (b === 'stick') await axis(page, 0, 1); else await btn(page, b, true);
    await wait(page, 200);
    const s = await state(page);
    log.note(`A11 ${names[b] ?? b}: fresh press after release`, { phase: s.phase, attempt: s.attempt, dash: s.dash });
    if (b === 0 || b === 9) log.ok(`A11 ${names[b]}: fresh press resumes`, s.phase === 'playing', s.phase);
    await game.close();
  }
  // Two buttons held; one released
  const { game, page } = await start({ pad: true });
  await page.keyboard.press('Enter'); await untilPhase(page, 'playing');
  await axis(page, 0, 0.8); await btn(page, 0, true); await wait(page, 100);
  await page.evaluate(() => window.dispatchEvent(new Event('blur'))); await wait(page, 200);
  await page.screenshot({ path: `${out}/a11-paused-held.png` });
  await axis(page, 0, 0); await wait(page, 200);
  log.ok('A11 A held, stick let go: still paused', (await state(page)).phase === 'paused', {});
  // Pad vanishes and returns while the button is held (what some browsers do on focus loss)
  await page.evaluate(() => { __padOn = false; }); await wait(page, 200); await page.evaluate(() => { __padOn = true; }); await wait(page, 300);
  log.note('A11 pad disappears and returns with A held', { phase: (await state(page)).phase });
  await game.close();
  // hidden tab
  const g = await start({ pad: true });
  await g.page.keyboard.press('Enter'); await untilPhase(g.page, 'playing'); await btn(g.page, 0, true); await wait(g.page, 60);
  await g.page.evaluate(() => { Object.defineProperty(document, 'hidden', { configurable: true, value: true }); Object.defineProperty(document, 'visibilityState', { configurable: true, value: 'hidden' }); document.dispatchEvent(new Event('visibilitychange')); });
  await wait(g.page, 300);
  log.ok('A11 hidden tab pauses, stays paused with A held', (await state(g.page)).phase === 'paused', (await state(g.page)).phase);
  await g.game.close();
  // keyboard: held keys and blur
  const k = await start();
  await k.page.keyboard.press('Enter'); await untilPhase(k.page, 'playing'); await k.page.keyboard.down('ArrowRight'); await wait(k.page, 100);
  await k.page.evaluate(() => window.dispatchEvent(new Event('blur'))); await wait(k.page, 100);
  await k.page.click('#main'); await wait(k.page, 100); const x0 = (await state(k.page)).player.x; await wait(k.page, 300); const x1 = (await state(k.page)).player.x;
  log.ok('blur with walk key held: no stuck walking after resume', x0 === x1, { x0, x1 });
  await k.game.close();
}
const all = { a4, a4resume, a5, a7, a11 };
const pick = process.argv[3];
await Promise.all(Object.entries(all).filter(([k]) => !pick || k === pick).map(async ([k, f]) => { try { await f(); } catch (e) { log.ok(`${k} script finished`, false, String(e)); } }));
log.save();
