// Protected acceptance suite. Feature authors must not edit this file.
// Usage: node tests/acceptance/run.mjs <test-build.html> <evidence-dir>
import { mkdirSync, readdirSync, renameSync, writeFileSync } from 'node:fs';
import { availableParallelism } from 'node:os';
import { join } from 'node:path';
import { events, launchClean, state, untilPhase, untilReady, untilTick, untilX } from '../lib.mjs';

const [file, out] = process.argv.slice(2);
mkdirSync(out, { recursive: true });
const checks = [];
const need = (ok, message) => { if (!ok) throw new Error(message); };
const of = (list, type) => list.filter((e) => e.type === type);
let buildId = null;
// Expected values come from the ticket, not from the build, so a build cannot change its own target.
const RANGE = 3.0, TOLERANCE = 0.05, COOLDOWN = 120, TPS = 120, GAP = 2.4;

const queue = [];
const check = (id, title, body, options) => queue.push([id, title, body, options]);
async function runCheck(id, title, body, options = {}) {
  const game = await launchClean(file, options);
  let page, observed, status = 'PASS';
  const evidence = [];
  try {
    page = await game.open();
    buildId ??= await page.evaluate(() => globalThis.__studio.build);
    observed = await body(page, game);
    need(game.errors.length === 0, 'Script errors: ' + game.errors.join('; '));
  } catch (error) {
    status = 'FAIL';
    observed = error.message.split('\n')[0];
  }
  try {
    await page.screenshot({ path: join(out, id + '.png') });
    const log = await page.evaluate(() => ({ events: globalThis.__studio.events, positions: globalThis.__studio.positions }));
    writeFileSync(join(out, id + '.json'), JSON.stringify(log));
    evidence.push(id + '.png', id + '.json');
  } catch { observed += ' (capture failed)'; }
  await game.close();
  if (options.video) {
    const clip = readdirSync(out).find((f) => f.endsWith('.webm') && !/^A\d/.test(f));
    if (clip) { renameSync(join(out, clip), join(out, id + '.webm')); evidence.push(id + '.webm'); }
  }
  checks.push({ id, title, status, observed, evidence });
  console.log(`${status.padEnd(5)} ${id} ${title}: ${observed}`);
}

const begin = async (page) => { await page.keyboard.press('Enter'); await untilPhase(page, 'playing'); };
// All keys are planned in one call, so none can miss its tick.
const plan = (page, code, list) => page.evaluate(([c, l]) => {
  globalThis.__studio.events.length = 0;
  for (const [tick, type] of l) globalThis.__studio.keyAt(tick, type, c);
}, [code, list]);

check('A1', 'Distance and hold', async (page) => {
  await begin(page);
  const from = (await state(page)).player.x;
  await page.keyboard.down('Space');
  await untilTick(page, 200);
  const log = await events(page);
  const moved = (await state(page)).player.x - from;
  await page.keyboard.up('Space');
  need(Math.abs(moved - RANGE) <= TOLERANCE, `moved ${moved.toFixed(3)} units, expected 3.0`);
  need(of(log, 'dash_started').length === 1, `${of(log, 'dash_started').length} dashes from one held press`);
  await page.keyboard.press('Space');
  await page.waitForTimeout(80);
  need(of(await events(page), 'dash_started').length === 2, 'a fresh press after release did not dash');
  return `moved ${moved.toFixed(3)} units, one dash while held, second dash after a fresh press`;
});

check('A2', 'Early press and exact recharge', async (page) => {
  await begin(page);
  const t0 = 60;
  await plan(page, 'Space', [[t0, 'keydown'], [t0 + 5, 'keyup'], [t0 + 60, 'keydown'], [t0 + 65, 'keyup'],
    [t0 + COOLDOWN - 1, 'keydown'], [t0 + COOLDOWN + 5, 'keyup']]);
  await untilTick(page, t0 + 200);
  let log = await events(page);
  need(of(log, 'dash_started').length === 1, 'an early press started or queued a dash');
  need(of(log, 'dash_rejected').map((e) => e.tick - t0).join() === '60,119', `rejections at ${of(log, 'dash_rejected').map((e) => e.tick - t0)}`);
  await page.keyboard.press('KeyR');
  await plan(page, 'Space', [[t0, 'keydown'], [t0 + 5, 'keyup'], [t0 + COOLDOWN, 'keydown'], [t0 + COOLDOWN + 5, 'keyup']]);
  await untilTick(page, t0 + 150);
  log = await events(page);
  const starts = of(log, 'dash_started').map((e) => e.tick - t0);
  need(starts.join() === '0,120', `dashes accepted at ticks ${starts}, expected 0,120`);
  return 'rejected at 0.5 s and one tick early, nothing queued, accepted on tick 120 (1.0 s)';
});

check('A3', 'Wall contact', async (page) => {
  await begin(page);
  await page.evaluate(() => globalThis.__studio.place(0.5 + 0.4 + 1, -1));
  await page.keyboard.press('Space');
  await untilTick(page, 60);
  const s = await state(page), log = await events(page);
  need(Math.abs(s.player.x - 0.9) < 0.001, `stopped at ${s.player.x.toFixed(3)}, contact is 0.900`);
  need(of(log, 'dash_ended')[0]?.reason === 'wall', 'dash did not end on the wall');
  need(!s.dash.ready, 'the charge was not spent');
  await untilReady(page);
  const again = await events(page);
  need(of(again, 'dash_ready')[0].tick - of(again, 'dash_started')[0].tick === COOLDOWN, 'cooldown was not the normal length');
  return 'stopped at contact, charge spent, normal 1.0 s recharge';
});

check('A4', 'Pause freezes the timer', async (page) => {
  await begin(page);
  await page.evaluate(() => { globalThis.__studio.keyAt(60, 'keydown', 'Space'); globalThis.__studio.keyAt(60 + 48, 'keydown', 'KeyP'); });
  await untilPhase(page, 'paused');
  const ring = () => page.evaluate(() => [document.getElementById('dash').dataset.ready, document.getElementById('fill').style.strokeDashoffset].join());
  await page.waitForTimeout(100);
  const before = await state(page), ringBefore = await ring();
  await page.waitForTimeout(2000);
  const after = await state(page), ringAfter = await ring();
  need(Math.abs(before.dash.cooldownTicks - 72) <= 1, `${before.dash.cooldownTicks} ticks left at pause, expected 72`);
  need(after.dash.cooldownTicks === before.dash.cooldownTicks && after.player.x === before.player.x, 'state moved during pause');
  need(ringBefore === ringAfter && ringAfter.startsWith('false'), `icon changed during pause: ${ringBefore} to ${ringAfter}`);
  await page.keyboard.press('Enter');
  await untilReady(page);
  const log = await events(page);
  need(of(log, 'dash_ready')[0].tick - of(log, 'dash_started')[0].tick === COOLDOWN, 'recharge length changed by pause');
  return `${(after.dash.cooldownTicks / TPS).toFixed(3)} s left before and after 2 s of real time, icon frozen too`;
});

check('A5', 'Restart during recharge', async (page) => {
  await begin(page);
  await page.keyboard.press('Space');
  await page.keyboard.press('Space');
  await untilTick(page, 12);
  await page.keyboard.press('KeyR');
  const s = await state(page);
  need(s.dash.ready && !s.dash.active && s.attempt === 2, `after restart: ${JSON.stringify(s.dash)}`);
  await untilTick(page, 150);
  const log = (await events(page));
  const fresh = log.slice(log.findIndex((e) => e.type === 'run_started' && e.attempt === 2) + 1);
  need(fresh.length === 0, 'stale events after restart: ' + fresh.map((e) => e.type));
  need((await state(page)).player.x === 2.6, 'player drifted after restart');
  return 'ready at once, no stale movement, press, event or timer for 1.25 s';
});

check('A6', 'Finish the room by ordinary play', async (page) => {
  const solids = await page.evaluate(() => globalThis.__studio.rules.room.solids);
  const floor = ['start', 'island', 'goal'].map((id) => solids.find((s) => s.id === id));
  const gaps = [floor[1].x - floor[0].x - floor[0].w, floor[2].x - floor[1].x - floor[1].w];
  need(gaps.every((g) => Math.abs(g - GAP) < 0.01), `gaps are ${gaps.map((g) => g.toFixed(2))}, expected 2.4`);
  await begin(page);
  await page.keyboard.down('ArrowRight');
  await untilX(page, 6.15); await page.keyboard.press('Space');
  await untilX(page, 10.4); await page.keyboard.up('ArrowRight');
  await untilReady(page);
  await page.keyboard.down('ArrowRight');
  await untilX(page, 11.8); await page.keyboard.press('Space');
  await untilPhase(page, 'cleared');
  const log = await events(page);
  need(of(log, 'landed').map((e) => e.solid).join() === 'island,goal', 'did not land on the island and then the goal');
  await page.waitForTimeout(400);
  return `crossed both gaps and reached the door in ${of(log, 'cleared')[0].time.toFixed(2)} s with the keyboard`;
}, { video: out });

check('A7', 'Miss, recover, and walking cannot cross', async (page) => {
  await begin(page);
  await page.keyboard.down('ArrowRight');
  await untilPhase(page, 'fallen');
  await page.waitForTimeout(100);
  need(await page.isVisible('#menu') && (await page.textContent('#heading')) === 'You fell', 'no failure message');
  await page.keyboard.up('ArrowRight');
  await page.screenshot({ path: join(out, 'A7-fallen.png') });
  // Space presses the focused button. X goes through the game's own key handling. Test both.
  for (const [key, attempt] of [['Space', 2], ['KeyX', 3]]) {
    await page.keyboard.press(key);
    await untilPhase(page, 'playing');
    await page.waitForTimeout(150);
    const s = await state(page), log = await events(page);
    need(s.player.x === 2.6 && s.dash.ready && s.attempt === attempt, `${key} did not restart cleanly`);
    need(of(log, 'dash_started').length === 0, `the ${key} retry press also dashed`);
    if (attempt === 3) break;
    await page.keyboard.down('ArrowRight'); await untilPhase(page, 'fallen'); await page.keyboard.up('ArrowRight');
    await page.waitForTimeout(100);
  }
  return 'walking off the ledge fails, one press of Space or X restarts with the dash ready and unspent';
});

check('A8', 'Readiness without sound or colour', async (page) => {
  await page.keyboard.press('KeyM');
  await begin(page);
  const shape = () => page.evaluate(() => ({
    arrow: getComputedStyle(document.querySelector('.arrow')).display !== 'none',
    ring: getComputedStyle(document.querySelector('#fill')).display !== 'none',
    label: document.getElementById('dash-label').textContent, ready: globalThis.__studio.state().dash.ready,
  }));
  const ready = await shape();
  await page.keyboard.press('Space');
  await page.waitForTimeout(150);
  const spent = await shape();
  need(ready.ready && ready.arrow && !ready.ring && ready.label === 'Dash ready', 'ready cue: ' + JSON.stringify(ready));
  need(!spent.ready && !spent.arrow && spent.ring && spent.label === 'Recharging', 'spent cue: ' + JSON.stringify(spent));
  return 'muted: arrow and "Dash ready" become a ring and "Recharging", matching the simulation';
});

check('A9', 'Progress survives a relaunch', async (page, game) => {
  await page.evaluate(() => localStorage.clear());
  await begin(page);
  await page.keyboard.down('ArrowRight');
  await untilX(page, 6.15); await page.keyboard.press('Space');
  await untilX(page, 10.4); await page.keyboard.up('ArrowRight'); await untilReady(page);
  await page.keyboard.down('ArrowRight'); await untilX(page, 11.8); await page.keyboard.press('Space');
  await untilPhase(page, 'cleared');
  const time = of(await events(page), 'cleared')[0].time.toFixed(2);
  const again = await game.open();
  const text = await again.textContent('#text');
  await again.waitForTimeout(100);
  need((await again.textContent('#text')).includes(time), `after relaunch the title says "${text}", expected best time ${time}`);
  await again.screenshot({ path: join(out, 'A9-relaunch.png') });
  // An older save must load, and an unreadable one must be kept.
  const seeded = async (raw) => {
    await again.evaluate((v) => { localStorage.clear(); localStorage.setItem('one-dash-save', v); }, raw);
    await again.reload(); await again.waitForTimeout(100);
    return [await again.textContent('#text'), await again.evaluate(() => localStorage.getItem('one-dash-save-unreadable'))];
  };
  need((await seeded('7.5'))[0].includes('7.50'), 'an older save did not load');
  const [broken, kept] = await seeded('{"v":1,');
  need(!broken.includes('Best') && kept === '{"v":1,', 'an unreadable save was not kept aside');
  return `best time ${time} s shown after relaunch, older save loads, unreadable save kept aside`;
});

check('A10', 'A slightly late dash still crosses', async (page) => {
  await begin(page);
  for (const [late, crosses] of [[1, true], [5, true], [10, true], [11, false]]) {
    await page.keyboard.press('KeyR');
    await page.evaluate((n) => { globalThis.__studio.events.length = 0; globalThis.__studio.dashAfterLedge = n; }, late);
    await page.keyboard.down('ArrowRight');
    await page.waitForFunction(() => globalThis.__studio.events.some((e) => ['landed', 'fell'].includes(e.type)), null, { polling: 5, timeout: 8000 });
    await page.keyboard.up('ArrowRight');
    const log = await events(page);
    const landed = of(log, 'landed')[0]?.solid === 'island';
    need(landed === crosses, `${late} ticks late: ${landed ? 'crossed' : 'fell'}, expected ${crosses ? 'to cross' : 'to fall'}`);
    if (!crosses) need(of(log, 'dash_rejected').length === 1 && (await state(page)).dash.ready, 'the late press was not rejected with the charge kept');
    if ((await state(page)).phase === 'fallen') await page.waitForTimeout(50);
  }
  return 'presses 1, 5 and 10 ticks after the ledge cross the gap, 11 ticks is rejected with the charge kept';
});

check('A11', 'Losing focus with a held gamepad button', async (page, game) => {
  await game.ctx.addInitScript(() => {
    globalThis.pad = { connected: true, axes: [0, 0], buttons: Array.from({ length: 17 }, () => ({ pressed: false })) };
    navigator.getGamepads = () => [globalThis.pad];
  });
  await page.reload();
  const button = (i, pressed) => page.evaluate(([b, v]) => { globalThis.pad.buttons[b].pressed = v; }, [i, pressed]);
  await button(0, true); await untilPhase(page, 'playing'); await untilTick(page, 20);
  await page.evaluate(() => window.dispatchEvent(new Event('blur')));
  await page.waitForTimeout(300);
  need((await state(page)).phase === 'paused', 'the held button resumed the game by itself');
  await button(0, false); await page.waitForTimeout(80); await button(0, true);
  await untilPhase(page, 'playing');
  await button(0, false); await page.waitForTimeout(80); await button(0, true); await page.waitForTimeout(80);
  need(of(await events(page), 'dash_started').length === 1, 'the gamepad dash did not work after resuming');
  return 'stays paused while held, a fresh press resumes, the next one dashes';
});

check('A12', 'Held keys never close a menu', async (page) => {
  await begin(page);
  const hold = async (key) => { for (let i = 0; i < 4; i++) { await page.keyboard.down(key); await page.waitForTimeout(40); } };
  await hold('Space'); await page.keyboard.press('KeyP'); await untilPhase(page, 'paused');
  await hold('Space'); await page.keyboard.up('Space'); await page.waitForTimeout(80);
  need((await state(page)).phase === 'paused', 'letting go of a held Space closed the pause menu');
  await page.keyboard.press('Space'); await untilPhase(page, 'playing');
  for (const key of ['Space', 'Enter']) {
    await page.keyboard.press('KeyR'); await page.keyboard.down('ArrowRight'); await untilX(page, 7.6);
    await page.waitForTimeout(150); await hold(key); await untilPhase(page, 'fallen'); await page.waitForTimeout(80);
    await hold(key); await page.keyboard.up(key); await page.keyboard.up('ArrowRight'); await page.waitForTimeout(80);
    need((await state(page)).phase === 'fallen', `a held ${key} closed the failure message`);
  }
  await page.keyboard.press('Tab'); await page.keyboard.press('Shift+Tab');
  need((await state(page)).phase === 'fallen' && await page.evaluate(() => document.activeElement.id) === 'main', 'Shift and Tab did not just move the focus');
  return 'pause and failure menus stay open through held Space and Enter, Shift+Tab only moves the focus';
});

// Every check has its own browser and profile, so they can run side by side.
const worker = async () => { while (queue.length) await runCheck(...queue.shift()); };
await Promise.all(Array.from({ length: Math.max(1, Math.min(4, availableParallelism())) }, worker));
checks.sort((a, b) => a.id.localeCompare(b.id, 'en', { numeric: true }));
const fails = checks.filter((c) => c.status !== 'PASS').length;
writeFileSync(join(out, 'acceptance.json'), JSON.stringify({ build_id: buildId, environment: `Chromium via Playwright, ${process.platform}`, status: fails ? 'FAIL' : 'PASS', checks }, null, 2) + '\n');
process.exit(fails ? 1 : 0);
