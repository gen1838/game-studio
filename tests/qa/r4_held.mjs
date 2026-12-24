// A12 and A11 repairs. Real key events with auto-repeat; simulated standard gamepad that drops out and returns.
import { logger, start, evs, state, btn, axis, out } from './v3_kit.mjs';
import { untilPhase, untilX, untilReady } from '../lib.mjs';
const log = logger('r4-held');
const wait = (p, ms) => p.waitForTimeout(ms);
const brief = (s) => [s.phase, s.attempt, s.dash.ready];
async function hold(page, key, ms) { const end = Date.now() + ms; do { await page.keyboard.down(key); await wait(page, 33); } while (Date.now() < end); }
const phase = async (p) => (await state(p)).phase;
async function play() { const g = await start(); await g.page.keyboard.press('Enter'); await untilPhase(g.page, 'playing'); return g; }

// Reach a menu with the key already held and repeating; returns the menu phase.
const into = {
  async pause(page, key) { await hold(page, key, 300); await page.keyboard.press('Escape'); await untilPhase(page, 'paused'); return 'paused'; },
  async pauseClick(page, key) { await hold(page, key, 300); await page.click('#pause'); await untilPhase(page, 'paused'); return 'paused'; },
  async blur(page, key) { await hold(page, key, 300); await page.evaluate(() => dispatchEvent(new Event('blur'))); await untilPhase(page, 'paused'); return 'paused'; },
  async fall(page, key) {
    await page.keyboard.down('ArrowRight'); await page.waitForFunction(() => __studio.state().player.airTicks > 14, null, { polling: 5 });
    while (await phase(page) === 'playing') await hold(page, key, 20); await page.keyboard.up('ArrowRight'); return 'fallen';
  },
  async door(page, key) {
    await page.keyboard.down('ArrowRight'); await untilX(page, 6.4); await page.keyboard.press('KeyX'); await untilX(page, 10.6); await page.keyboard.up('ArrowRight'); await untilReady(page);
    await page.keyboard.down('ArrowRight'); await untilX(page, 12); if (key === 'Enter') await page.keyboard.press('KeyX');
    while (await phase(page) === 'playing') await hold(page, key, 20); await page.keyboard.up('ArrowRight'); return 'cleared';
  },
};
async function held(key, how, repeat = true) {
  const { game, page } = await play(); const tag = `A12 ${key} held into ${how}${repeat ? '' : ' (no repeat after)'}`;
  const want = await into[how](page, key); const a0 = (await state(page)).attempt;
  if (repeat) await hold(page, key, 700); else await wait(page, 500);
  const a = await state(page); await page.screenshot({ path: `${out}/r4-${key}-${how}-held.png` });
  await page.keyboard.up(key); await wait(page, 250); const b = await state(page);
  log.ok(`${tag}: menu stays while held and after release`, a.phase === want && b.phase === want && b.attempt === a0, { held: brief(a), released: brief(b) });
  const d0 = (await evs(page, 'dash_started')).length;
  await page.keyboard.press(key); await wait(page, 200); const c = await state(page);
  log.ok(`${tag}: one fresh press leaves the menu, dash not spent by it`, c.phase === 'playing' && (await evs(page, 'dash_started')).length <= d0, { fresh: brief(c), errors: game.errors });
  await game.close();
}
async function shift() {
  for (const how of ['title', 'paused', 'fallen', 'cleared']) {
    const { game, page } = await start();
    if (how !== 'title') { await page.keyboard.press('Enter'); await untilPhase(page, 'playing'); }
    if (how === 'paused') await page.keyboard.press('Escape');
    if (how === 'fallen') { await page.keyboard.down('ArrowRight'); await untilPhase(page, 'fallen'); await page.keyboard.up('ArrowRight'); }
    if (how === 'cleared') { await into.door(page, 'KeyX'); await page.keyboard.up('KeyX'); }
    await wait(page, 120); const foc = () => page.evaluate(() => document.activeElement?.id || document.activeElement?.tagName); const path = [await foc()];
    for (const k of ['ShiftLeft', 'ShiftRight']) { await hold(page, k, 250); await page.keyboard.up(k); await wait(page, 60); }
    const s1 = await phase(page);
    await page.keyboard.press('Tab'); path.push(await foc()); await page.keyboard.press('Shift+Tab'); path.push(await foc());
    await page.keyboard.press('Tab'); await page.keyboard.press('Shift+Tab'); path.push(await foc()); await page.keyboard.press('Shift+Tab'); path.push(await foc());
    const s2 = await phase(page); await page.screenshot({ path: `${out}/r4-shift-tab-${how}.png` });
    log.ok(`A12 Shift and Shift+Tab on ${how}: menu stays, focus goes back`, s1 === how && s2 === how && path[2] === path[0] && path[1] !== path[0], { s1, s2, path });
    // Space and Enter on Sound act on Sound only
    await page.evaluate(() => document.getElementById('main').focus()); for (let i = 0; i < 4 && await foc() !== 'sound'; i++) await page.keyboard.press('Tab');
    const txt = () => page.evaluate(() => document.getElementById('sound').textContent); const t0 = await txt(); await page.keyboard.press('Space'); const t1 = await txt(); await page.keyboard.press('Enter'); const t2 = await txt();
    log.ok(`Space and Enter on the Sound button (${how}) toggle once each, menu stays`, t0 !== t1 && t0 === t2 && await phase(page) === how, { t0, t1, t2, phase: await phase(page) });
    await game.close();
  }
}
const gone = (p) => p.evaluate(() => { window.__padOn = false; const e = new Event('gamepaddisconnected'); e.gamepad = window.__pad; dispatchEvent(e); });
const back = (p, signal = true) => p.evaluate((s) => { window.__padOn = true; if (s) { const e = new Event('gamepadconnected'); e.gamepad = window.__pad; dispatchEvent(e); } }, signal);
const tap = async (p, i) => { await btn(p, i, true); await wait(p, 70); await btn(p, i, false); await wait(p, 100); };
async function reconnect(b, name, how) {
  const { game, page } = await start({ pad: true }); await tap(page, 0); await untilPhase(page, 'playing'); await btn(page, b, true); await wait(page, 100);
  const s0 = await state(page); const tag = `A11 ${name} held, ${how}`;
  if (how !== 'drops during play') await page.evaluate(() => dispatchEvent(new Event('blur'))); await wait(page, 100);
  await gone(page); await wait(page, 250); const s1 = await state(page);
  if (how === 'refocus then return') { await page.evaluate(() => dispatchEvent(new Event('focus'))); }
  await back(page, how !== 'return without event'); await wait(page, 500); const s2 = await state(page);
  await gone(page); await wait(page, 100); await back(page); await wait(page, 300); const s3 = await state(page);
  await btn(page, b, false); await wait(page, 200); const s4 = await state(page);
  const d = { before: brief(s0), gone: brief(s1), returned: brief(s2), twice: brief(s3), released: brief(s4) };
  if (how === 'drops during play') { log.note(tag, { ...d, dashes: (await evs(page, 'dash_started')).length }); log.ok(`${tag}: no second dash or restart from the return`, (await evs(page, 'dash_started')).length <= (b === 0 ? 1 : 0) && s4.attempt === s0.attempt, d); }
  else {
    log.ok(`${tag}: stays paused until release`, [s1, s2, s3, s4].every((s) => s.phase === 'paused' && s.attempt === s0.attempt), d);
    await btn(page, b, true); await wait(page, 150); await btn(page, b, false); const s5 = await state(page); log.ok(`${tag}: fresh press acts`, s5.phase === 'playing', brief(s5));
  }
  await game.close();
}
async function firstPress() { // The browser only reveals a pad on its first press, so that press must count.
  for (const [mode, signal] of [['with connect event', true], ['without connect event', false]]) for (const b of [0, 9]) {
    const { game, page } = await start({ pad: true }); await page.evaluate(() => { window.__padOn = false; }); await wait(page, 150);
    await btn(page, b, true); await back(page, signal); await wait(page, 120); await btn(page, b, false); await wait(page, 200); const t = await phase(page);
    if (b === 0) log.ok(`first press of a new pad on the title ${mode}: A starts`, t === 'playing', t); else log.note(`first press Start on title ${mode}`, t);
    await game.close();
    const g = await play(); await g.page.evaluate(() => 0); await g.game.close();
    const h = await start({ pad: true }); await h.page.evaluate(() => { window.__padOn = false; }); await h.page.keyboard.press('Enter'); await untilPhase(h.page, 'playing');
    await btn(h.page, b, true); await back(h.page, signal); await wait(h.page, 120); await btn(h.page, b, false); await wait(h.page, 100); const s = await state(h.page); const n = (await evs(h.page, 'dash_started')).length;
    log.note(`first press of a new pad during play ${mode}, ${b ? 'Start' : 'A'}`, { phase: s.phase, dashes: n });
    if (s.phase === 'playing') { await tap(h.page, b); const q = await state(h.page); log.ok(`second press during play works, ${b ? 'Start' : 'A'}`, b ? q.phase === 'paused' : (await evs(h.page, 'dash_started')).length === 1, brief(q)); }
    await h.game.close();
    const k = await start({ pad: true }); await k.page.evaluate(() => { window.__padOn = false; }); await k.page.keyboard.press('Enter'); await untilPhase(k.page, 'playing'); await k.page.keyboard.press('Escape'); await untilPhase(k.page, 'paused');
    await btn(k.page, b, true); await back(k.page, signal); await wait(k.page, 120); await btn(k.page, b, false); await wait(k.page, 100); const v = await phase(k.page);
    log.note(`first press of a new pad while paused ${mode}, ${b ? 'Start' : 'A'}`, v); if (v === 'paused') { await tap(k.page, b); log.ok('second press while paused resumes', await phase(k.page) === 'playing', await phase(k.page)); }
    await k.game.close();
  }
}
const groups = {
  keys: [...['Space', 'Enter', 'KeyX'].flatMap((k) => ['pause', 'blur', 'fall', 'door'].map((h) => () => held(k, h))), () => held('Space', 'pauseClick'), () => held('Enter', 'pauseClick'), () => held('Space', 'fall', false), () => held('Enter', 'fall', false), () => held('Space', 'pause', false)],
  shift: [shift],
  pad: [...[[0, 'A'], [9, 'Start'], [8, 'Back']].flatMap(([b, n]) => ['return with event', 'return without event', 'refocus then return', 'drops during play'].map((h) => () => reconnect(b, n, h))), firstPress],
};
const jobs = groups[process.argv[3]]; log.rows.push({ label: `group ${process.argv[3]}`, note: true });
for (let i = 0; i < jobs.length; i += 5) await Promise.all(jobs.slice(i, i + 5).map((j) => j().catch((e) => log.ok('script', false, String(e).slice(0, 250)))));
const { writeFileSync } = await import('node:fs');
writeFileSync(`${out}/r4-held-${process.argv[3]}.json`, JSON.stringify(log.rows, null, 1));
console.log(log.rows.filter((r) => r.pass === false).length, 'bad of', log.rows.length);
