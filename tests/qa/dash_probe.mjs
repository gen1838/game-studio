// Discovery: what a new player sees and which keys do what. Ordinary input only.
import { mkdirSync, writeFileSync } from 'node:fs';
import { launchClean, state, events, untilPhase } from '../lib.mjs';

const build = process.argv[2];
const out = `tests/qa/evidence/${build}`;
mkdirSync(out, { recursive: true });
const game = await launchClean(`builds/${build}/index.html`);
const page = await game.open();
const log = { browser: game.browser.version(), text: await page.evaluate(() => document.body.innerText) };
await page.screenshot({ path: `${out}/dash_title.png` });
await page.keyboard.press('Enter');
await untilPhase(page, 'playing');
log.start = await state(page);
log.hook = await page.evaluate(() => Object.keys(globalThis.__studio));
await page.screenshot({ path: `${out}/dash_playing.png` });
await page.keyboard.down('ArrowRight');
await page.waitForTimeout(200);
await page.keyboard.up('ArrowRight');
log.walked = await state(page);
log.keys = {};
for (const key of ['Space', 'ShiftLeft', 'KeyX', 'KeyJ', 'KeyK']) {
  const n = (await events(page)).length;
  await page.keyboard.press(key);
  await page.waitForTimeout(1300);
  log.keys[key] = { events: (await events(page)).slice(n), state: await state(page) };
  await page.keyboard.press('KeyR');
  await page.waitForTimeout(200);
  log.keys[key].afterR = await state(page);
}
log.errors = game.errors;
writeFileSync(`${out}/dash_probe.json`, JSON.stringify(log, null, 1));
console.log(JSON.stringify(log, null, 1));
await game.close();
