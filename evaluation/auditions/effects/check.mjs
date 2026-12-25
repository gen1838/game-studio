// For the grader only. node evaluation/auditions/effects/check.mjs <candidate folder> <folder for pictures>
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { open, save } from './bench.mjs';

const [folder, shots] = process.argv.slice(2), here = dirname(fileURLToPath(import.meta.url));
if (!shots) { console.error('Give the candidate folder and a folder for pictures.'); process.exit(1); }
const b = await open(resolve(folder), join(here, 'fixtures')), { page } = b;
if (!await page.evaluate(() => !!window.effect)) { console.log('FAIL  effect.js did not set window.effect', b.errors.join(' | ')); await b.close(); process.exit(1); }
const say = (...a) => console.log(...a), pct = (n) => Math.round(n * 100) + '%';
const edge = (ms, o) => page.evaluate(([ms, o]) => M.edge(ms, o, 0, 0.6, () => 3.5), [ms, o]);

for (const reduced of [false, true]) for (const floor of ['salt', 'coal']) {
  const o = { floor, reduced };
  say(`\n=== ${floor}, ${reduced ? 'REDUCED MOTION' : 'normal'}`);
  for (const ms of [50, 100, 300, 600, 850]) {
    const all = await edge(ms, o), under = ms === 850 ? await edge(ms, { ...o, air: false }) : null, r = all.map((a) => a.outer).sort((p, q) => p - q);
    say(`1 edge  ${ms} ms  farthest mark ${r[7].toFixed(2)} to ${r[64].toFixed(2)} m, middle ${r[36].toFixed(2)} (rule 3.50)  within 0.2 m: ${pct(all.filter((a) => Math.abs(a.outer - 3.5) <= 0.2).length / 72)}   3 edge at 3:1: ${pct(all.filter((a) => a.best >= 3).length / 72)}${under ? `, on the floor layer alone ${pct(under.filter((a) => a.best >= 3).length / 72)}` : ''}`);
  }
  const heat = []; for (const ms of [850, 950, 1050, 1150, 1250, 1500, 2000]) heat.push(`${ms}: ${await page.evaluate(([ms, o]) => M.hot(ms, o), [ms, o])}`);
  say(`2 danger colour, pixels  ${heat.join('  ')}`);
}
const quiet = { floor: 'coal', wardens: false, heroes: [], camera: false };
for (const reduced of [false, true]) {
  const c = await page.evaluate((o) => M.change(0, 4000, o), { ...quiet, reduced });
  say(`\n2 biggest changes, coal, ${reduced ? 'reduced' : 'normal'}: ${[...c].sort((p, q) => q[1] - p[1]).slice(0, 5).map(([t, n]) => `${t} ms (${n})`).join(', ')}`);
  say(`6 all change from 950 to 3500 ms: ${c.filter(([t]) => t >= 950 && t <= 3500).reduce((s, [, n]) => s + n, 0)}`);
}
say('');
for (const reduced of [false, true]) for (const floor of ['salt', 'coal']) for (const three of [false, true]) {
  const f = await page.evaluate(([o, three]) => M.flashes(0, 4500, { ...o, casts: three ? Stage.three : Stage.one }), [{ floor, reduced }, three]);
  say(`4 flashes  ${floor}, ${three ? 'three Wardens' : 'one'}, ${reduced ? 'reduced' : 'normal'}: ${f.most} in the worst second (limit 3). Turns at ${f.turns.join(', ') || 'none'} ms. Largest turn ${f.biggest} px (counts above 21824)`);
}
const spots = [[0.9, 0.3], [-1.7, -0.6], [0.4, 3.1], [-2.6, 2.3], [3.4, 1.5], [-4.3, 0.6], [2.3, -1.6], [4.9, -0.4]].map(([x, y]) => ({ x, y }));
for (const reduced of [false, true]) for (const floor of ['salt', 'coal']) {
  const s = await page.evaluate(([o, s]) => M.seen(0, 4000, o, s), [{ floor, reduced, limit: 0.5 }, spots]);
  say(`5 heroes  ${floor}, ${reduced ? 'reduced' : 'normal'}: longest time less than half seen ${Math.max(...s.map((q) => q.longest_hidden_ms))} ms (limit 100). Least seen: ${s.map((q) => q.least).join(' ')}`);
}
say('');
for (const reduced of [false, true]) for (const three of [false, true]) {
  const c = await page.evaluate(([o, three]) => M.cost(0, 4500, { ...o, casts: three ? Stage.three : Stage.one }), [{ reduced }, three]);
  say(`7 cost  ${three ? 'three Wardens' : 'one'}, ${reduced ? 'reduced' : 'normal'}: ${c.draws} draws (limit ${three ? 180 : 'none'}), ${c.screens.toFixed(2)} screens (limit ${three ? '2.00' : 'none'}), ${c.blurs} live blurs, camera moves ${c.camera.toFixed(1)} px`);
}
say(`7 same picture for the same time: ${await page.evaluate(() => [950, 1400].every((t) => M.same(t, {}) && M.same(t, { reduced: true })))}`);
const times = [0, 100, 300, 600, 850, 900, 933, 967, 1000, 1050, 1150, 1300, 1600, 2000, 2600, 3500];
for (const reduced of [false, true]) for (const floor of ['salt', 'coal']) say('picture ', save(resolve(shots), `${floor}${reduced ? '-reduced' : ''}.png`, await page.evaluate(([t, o]) => M.sheet(t, o), [times, { floor, reduced }])));
say('picture ', save(resolve(shots), 'three.png', await page.evaluate((t) => M.sheet(t, { floor: 'salt', casts: Stage.three }, 2, 0.75), [850, 950, 1200, 1500])));
if (b.errors.length) say('\nErrors in the page:', [...new Set(b.errors)].slice(0, 5).join(' | '));
await b.close();
