# QA guide

Work in this order. Play first and read code last.

1. Read the ticket goal in `tickets/<ID>.json`. Do not open `game/src` yet.
2. Play `builds/<build id>/index.html` with ordinary keys. Write a small script in `tests/qa/` and run it with `node tests/qa/<name>.mjs`.
3. Look at your screenshots with the Read tool. A script can pass while the screen is wrong.
4. Try to break it: odd timing, resizing, losing focus, rapid restarts, pausing in the middle of a dash.
5. Then read `evidence/<build id>/acceptance.json`, the protected suite's results.
6. Write the report. Copy the fields in `docs/report-template.json`.

## Starting point for a script

```js
import { mkdirSync } from 'node:fs';
import { launchClean, state, events, untilPhase, untilReady, untilX } from '../lib.mjs';

const build = process.argv[2];
const out = `tests/qa/evidence/${build}`;
mkdirSync(out, { recursive: true });
const game = await launchClean(`builds/${build}/index.html`, { width: 960, height: 540 });
const page = await game.open();              // every launch is a fresh profile
await page.keyboard.press('Enter');
await untilPhase(page, 'playing');           // title, playing, paused, fallen, cleared
await page.screenshot({ path: `${out}/playing.png` });
console.log(await state(page), await events(page), game.errors);
await game.close();
```

`launchClean` also accepts Playwright context options such as `hasTouch` and `isMobile`.
Test builds expose `__studio.state()` and `__studio.events` for reading. `__studio.place(x, dir)` is for
diagnostic setups only. Never use it in a run that claims to finish the room.

## Report rules

- One entry for every check ID in the ticket. Use PASS, FAIL, BLOCKED or NOT_RUN.
- PASS and FAIL need `observed` text and `evidence` paths that exist, written from the project root,
  inside `evidence/<build id>/` or `tests/qa/evidence/<build id>/`.
- List problems outside the ticket under `defects` with `"check": null`.
- Put anything only a person can judge, such as fun or clarity, under `unverified`.
