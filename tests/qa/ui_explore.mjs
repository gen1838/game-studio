import { mkdirSync } from 'node:fs';
import { launchClean, state, events, untilPhase } from '../lib.mjs';

const build = process.argv[2];
const out = `tests/qa/evidence/${build}`;
mkdirSync(out, { recursive: true });
const game = await launchClean(`builds/${build}/index.html`, { width: 960, height: 540 });
const page = await game.open();
console.log('browser', game.browser.version());
console.log(await page.evaluate(() => {
  const b = document.body.cloneNode(true);
  b.querySelectorAll('script,style').forEach((n) => n.remove());
  return b.innerHTML;
}));
console.log('title', JSON.stringify(await state(page)));
await page.screenshot({ path: `${out}/ui_explore-title.png` });
await page.keyboard.press('Enter');
await untilPhase(page, 'playing');
const dash = () => page.evaluate(() => document.getElementById('dash').outerHTML);
console.log('ready', await dash());
await page.screenshot({ path: `${out}/ui_explore-playing.png` });
for (const key of ['Space', 'KeyX', 'ShiftLeft', 'KeyK', 'KeyJ']) {
  const before = (await events(page)).length;
  await page.keyboard.press(key);
  await page.waitForTimeout(100);
  console.log(key, JSON.stringify((await events(page)).slice(before)));
  if ((await events(page)).length > before) break;
}
console.log('cooling', await dash(), JSON.stringify(await state(page)));
await page.screenshot({ path: `${out}/ui_explore-cooling.png` });
await page.keyboard.press('Escape');
await page.waitForTimeout(200);
console.log('paused', JSON.stringify(await state(page)), await dash());
await page.screenshot({ path: `${out}/ui_explore-paused.png` });
console.log('page errors', game.errors);
await game.close();
