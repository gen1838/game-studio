// Plays a production build from title to door with real key presses, then measures frame times.
// It has no test hooks to read, so it watches the same screen elements a player sees.
import { writeFileSync } from 'node:fs';
import { launchClean, untilReady } from '../tests/lib.mjs';

const [file, out] = process.argv.slice(2);
const FRAME_BUDGET_MS = 16.67;
// A steady miss fails the package. Single slow frames are recorded, because this machine is not a player's device.
const MEDIAN_LIMIT_MS = FRAME_BUDGET_MS * 1.25;
const game = await launchClean(file, { width: 1280, height: 720 });
try {
  const page = await game.open();
  const loadMs = await page.evaluate(() => performance.getEntriesByType('navigation')[0].domContentLoadedEventEnd);
  let cleared = false, tries = 0;
  // Key timing uses the real clock here, so allow a few attempts and record how many were needed.
  while (!cleared && tries < 4) {
    tries += 1;
    await page.keyboard.press(tries === 1 ? 'Enter' : 'KeyR');
    await page.evaluate(() => {
      const frames = []; globalThis.frames = frames; let last = performance.now();
      const f = (t) => { frames.push(t - last); last = t; if (globalThis.frames === frames) requestAnimationFrame(f); };
      requestAnimationFrame(f);
    });
    await page.keyboard.down('ArrowRight');
    await page.waitForTimeout(930); await page.keyboard.press('Space');
    await page.waitForTimeout(330); await page.keyboard.up('ArrowRight');
    await untilReady(page);
    await page.keyboard.down('ArrowRight');
    await page.waitForTimeout(330); await page.keyboard.press('Space');
    await page.waitForTimeout(1300);
    await page.keyboard.up('ArrowRight');
    cleared = (await page.textContent('#heading')) === 'You made it';
  }
  await page.screenshot({ path: `${out}/finished.png` });
  const frames = (await page.evaluate(() => globalThis.frames)).slice(2).sort((a, b) => a - b);
  const at = (q) => +frames[Math.floor(frames.length * q)].toFixed(2);
  const result = { finished_room: cleared, attempts: tries, script_errors: game.errors, load_ms: Math.round(loadMs), frames: frames.length, frame_ms_median: at(0.5), frame_ms_p95: at(0.95), budget_ms: FRAME_BUDGET_MS, environment: 'Headless Chromium with software drawing, 1280 x 720. Not a player device.' };
  writeFileSync(`${out}/smoke.json`, JSON.stringify(result, null, 2) + '\n');
  console.log(JSON.stringify(result));
  if (!cleared || game.errors.length) { console.error('FAIL  the packaged game could not be finished'); process.exitCode = 1; }
  if (result.frame_ms_median > MEDIAN_LIMIT_MS) { console.error(`FAIL  median frame ${result.frame_ms_median} ms is over the ${MEDIAN_LIMIT_MS.toFixed(1)} ms limit`); process.exitCode = 1; }
} finally { await game.close(); }
