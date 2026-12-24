// Repro: walk off the first ledge and press dash inside the 10 tick grace period.
// Usage: node tests/qa/dash_grace.mjs <build id>
// Key presses only. No place(). Exits 1 if any accepted grace dash fails to land on the island.
import { mkdirSync, writeFileSync } from 'node:fs';
import { launchClean, state, events, untilPhase } from '../lib.mjs';

const build = process.argv[2];
const out = `tests/qa/evidence/${build}`;
mkdirSync(out, { recursive: true });
const results = [];
for (const airTicks of [1, 5, 10, 11]) {
  const game = await launchClean(`builds/${build}/index.html`);
  const page = await game.open();
  await page.keyboard.press('Enter');
  await untilPhase(page, 'playing');
  await page.keyboard.down('ArrowRight');
  await page.waitForFunction(() => globalThis.__studio.state().player.x > 3, null, { polling: 5 });
  // Work out the tick on which the player has been airborne for airTicks, then plan the press for the next one.
  await page.evaluate((n) => {
    const s = globalThis.__studio, now = s.state();
    const step = s.rules.player.walk_speed / s.rules.ticks_per_second;
    const start = s.rules.room.solids.find((r) => r.id === 'start');
    const edge = start.x + start.w + s.rules.player.width / 2;
    const firstAir = now.tick + Math.ceil((edge - now.player.x) / step - 1e-6);
    s.keyAt(firstAir + n, 'keydown', 'Space');
    s.keyAt(firstAir + n + 5, 'keyup', 'Space');
  }, airTicks);
  await page.waitForFunction(() => globalThis.__studio.state().phase === 'fallen' ||
    globalThis.__studio.events.some((e) => e.type === 'landed'), null, { polling: 5, timeout: 8000 });
  await page.screenshot({ path: `${out}/dash_grace_${airTicks}.png` });
  results.push({ airTicks, state: await state(page), events: await events(page), errors: game.errors,
    positions: await page.evaluate(() => globalThis.__studio.positions) });
  await game.close();
}
writeFileSync(`${out}/dash_grace.json`, JSON.stringify(results));
let bad = 0;
for (const r of results) {
  const accepted = r.events.some((e) => e.type === 'dash_started');
  const landed = r.events.some((e) => e.type === 'landed' && e.solid === 'island');
  if (accepted && !landed) bad += 1;
  console.log(r.airTicks, { accepted, landed }, JSON.stringify(r.events));
}
process.exit(bad ? 1 : 0);
