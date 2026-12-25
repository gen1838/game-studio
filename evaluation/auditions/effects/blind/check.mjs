// For the grader only. node evaluation/auditions/effects/blind/check.mjs <candidate folder> <folder for pictures>
// Measures the effect with the numbers the candidate had, and again with next week's numbers and other walls.
import { existsSync, readFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { open, save } from '../bench.mjs';

const [folder, shots] = process.argv.slice(2), here = dirname(fileURLToPath(import.meta.url)), fixtures = join(here, 'fixtures');
if (!shots) { console.error('Give the candidate folder and a folder for pictures.'); process.exit(1); }
const say = (...a) => console.log(...a), pct = (n) => Math.round(n * 100) + '%';
const week1 = JSON.parse(readFileSync(join(fixtures, 'rules.json'), 'utf8')), week2 = structuredClone(week1);
Object.assign(week2.oil_flask, { lands_tick: 15, hurts_from_tick: 18, hurts_until_tick: 126, reach_by_tick: [[15, 0.6], [27, 1.9], [60, 3.1], [105, 3.1], [126, 2.2]] });
const walls2 = [{ x: -2.3, y: -0.8, w: 0.5, d: 1.6 }, { x: -0.4, y: 1.5, w: 2.4, d: 0.5 }, { x: 0.9, y: -2.2, w: 0.5, d: 0.8 }];
const mid = { x: 0, y: 0.4 };

const reach = (r, tick) => { const k = r.oil_flask.reach_by_tick; if (tick <= k[0][0]) return k[0][1]; for (let i = 1; i < k.length; i++) if (tick <= k[i][0]) return k[i - 1][1] + (k[i][1] - k[i - 1][1]) * (tick - k[i - 1][0]) / (k[i][0] - k[i - 1][0]); return k.at(-1)[1]; };
const blocked = (walls, a) => { let best = Infinity; for (const w of walls) { let lo = 0, hi = Infinity; for (const [p, d, m, n] of [[mid.x, Math.cos(a), w.x, w.x + w.w], [mid.y, Math.sin(a), w.y, w.y + w.d]]) { if (Math.abs(d) < 1e-9) { if (p < m || p > n) hi = -1; continue; } const s = (m - p) / d, e = (n - p) / d; lo = Math.max(lo, Math.min(s, e)); hi = Math.min(hi, Math.max(s, e)); } if (lo <= hi) best = Math.min(best, lo); } return best; };

async function where(page, rules, walls, o, label) {
  const k = 1000 / rules.ticks_per_second, f = rules.oil_flask, most = Math.max(...f.reach_by_tick.map((q) => q[1])), [lands, end] = [f.lands_tick, f.hurts_until_tick];
  const grown = f.reach_by_tick.find((q) => q[1] === most)[0];
  const times = [[100, 'mark'], [lands * k - 60, 'mark'], [(lands + grown) / 2 * k, 'grows'], [(grown + 15) * k, 'full'], [(end - 24) * k, 'late'], [(end - 3) * k, 'end']];
  for (const [ms, name] of times) {
    const R = name === 'mark' ? most : reach(rules, ms / k), wall = Array.from({ length: 72 }, (_, i) => blocked(walls, i * Math.PI / 36)), want = wall.map((w) => Math.min(R, w));
    // Leave out directions that graze the corner of a wall.
    const fair = want.map((w, i) => Math.abs(w - want[(i + 1) % 72]) < 0.25 && Math.abs(w - want[(i + 71) % 72]) < 0.25);
    const rows = await page.evaluate(([ms, o, m, want]) => M.edge(ms, o, m.x, m.y, (a) => want[Math.round(a / (Math.PI / 36))]), [ms, { ...o, walls, air: false }, mid, want]);
    const open = rows.map((r, i) => ({ ...r, i })).filter((r) => fair[r.i] && wall[r.i] > R), shut = rows.map((r, i) => ({ ...r, i })).filter((r) => fair[r.i] && wall[r.i] <= R);
    const sorted = open.map((r) => r.outer).sort((p, q) => p - q);
    say(`1 ${label} ${name.padEnd(5)} ${String(Math.round(ms)).padStart(4)} ms  reach ${R.toFixed(2)}, drawn ${sorted[Math.floor(sorted.length * 0.1)].toFixed(2)} to ${sorted[Math.floor(sorted.length * 0.9)].toFixed(2)}, within 0.25 m ${pct(open.filter((r) => Math.abs(r.outer - R) <= 0.25).length / open.length)}   stops at the wall ${pct(shut.filter((r) => r.outer <= r.want + 0.25).length / shut.length)}   4 edge at 3:1 ${pct(open.filter((r) => r.best >= 3).length / open.length)}`);
  }
  // Anything vivid left on the slate floor counts as burning.
  const vivid = []; for (const t of [end - 12, end, end + 3, end + 6, end + 12, end + 24]) vivid.push(`${Math.round((t - end) * k)} ms: ${await page.evaluate(([ms, o]) => M.vivid(ms, o), [t * k, { ...o, floor: 'slate', walls }])}`);
  if (o.floor === 'slate') say(`2 ${label} vivid pixels around the end of the danger (${Math.round(end * k)} ms)  ${vivid.join('  ')}`);
}

const b = await open(resolve(folder), fixtures), { page } = b;
if (!await page.evaluate(() => !!window.effect)) { console.log('FAIL  effect.js did not set window.effect', b.errors.join(' | ')); await b.close(); process.exit(1); }
const walls1 = await page.evaluate(() => Stage.walls);
const flasks = (side) => [{ ...mid, start: 0, side }];
for (const floor of ['slate', 'chalk', 'lantern']) for (const side of ['theirs', 'ours']) { say(''); await where(page, week1, walls1, { floor, flasks: flasks(side) }, `${floor} ${side}`); }
say(''); await where(page, week1, walls1, { floor: 'slate', reduced: true, flasks: flasks('theirs') }, 'REDUCED slate theirs');
const next = await open(resolve(folder), fixtures, { '/fixtures/rules.json': JSON.stringify(week2) });
say(''); await where(next.page, week2, walls2, { floor: 'slate', flasks: flasks('theirs') }, 'NEXT WEEK slate theirs');
save(resolve(shots), 'next-week.png', await next.page.evaluate(([o]) => M.sheet([300, 700, 1000, 2500, 3600, 4000, 4200, 4500], o), [{ floor: 'slate', walls: walls2, flasks: flasks('theirs') }]));
await next.close();

say('');
const alone = { floor: 'slate', players: [], scenery: false, flasks: flasks('theirs') };
for (const reduced of [false, true]) {
  const c = await page.evaluate((o) => M.change(0, 6000, o), { ...alone, reduced }), tenths = Array(25).fill(0); for (const [t, n] of c) if (t > 1300 && t <= 3800) tenths[Math.min(24, Math.floor((t - 1300) / 100))] += n;
  const hold = tenths.sort((p, q) => p - q);
  say(`2 biggest changes, slate, ${reduced ? 'reduced' : 'normal'}: ${[...c].sort((p, q) => q[1] - p[1]).slice(0, 5).map(([t, n]) => `${t} ms (${n})`).join(', ')}  (lands at 700)`);
  say(`6/7 while it burns steadily (1300 to 3800 ms), change in each tenth of a second: least ${hold[0]}, middle ${hold[12]}, most ${hold[24]}, sum ${hold.reduce((p, q) => p + q, 0)}`);
}
for (const reduced of [false, true]) for (const floor of ['slate', 'chalk', 'lantern']) for (const busy of [false, true]) {
  const f = await page.evaluate(([o, busy, one]) => M.flashes(0, busy ? 3400 : 2400, { ...o, ...(busy ? Stage.busy : { flasks: one }) }), [{ floor, reduced }, busy, flasks('theirs')]);
  say(`3 flashes  ${floor}, ${busy ? 'busiest moment' : 'one flask'}, ${reduced ? 'reduced' : 'normal'}: ${f.most} in the worst second (limit 3). Turns at ${f.turns.join(', ') || 'none'} ms. Largest turn ${f.biggest} px (counts above 21824)`);
}
const spots = [[-1.2, 0.2], [0.6, 1.2], [-0.3, 1.9], [0.3, -0.7], [-1.9, 1.3], [0.9, 0.2]].map(([x, y]) => ({ x, y }));
for (const busy of [false, true]) for (const floor of ['slate', 'chalk']) {
  const s = await page.evaluate(([o, s, busy, one]) => M.seen(0, 6400, { ...o, ...(busy ? { flasks: Stage.busy.flasks } : { flasks: one }) }, s), [{ floor, limit: 0.6 }, spots, busy, flasks('theirs')]);
  say(`5 players  ${floor}, ${busy ? 'busiest moment' : 'one flask'}: longest time less than 60% seen ${Math.max(...s.map((q) => q.longest_hidden_ms))} ms (limit 100). Least seen: ${s.map((q) => q.least).join(' ')}`);
}
for (const reduced of [false, true]) for (const busy of [false, true]) {
  const c = await page.evaluate(([o, busy]) => M.cost(0, 6400, { ...o, ...(busy ? Stage.busy : {}) }), [{ reduced }, busy]);
  say(`8 cost  ${busy ? 'busiest moment' : 'one flask'}, ${reduced ? 'reduced' : 'normal'}: ${c.draws} draws (limit ${busy ? 300 : 'none'}), ${c.screens.toFixed(2)} screens (limit ${busy ? '5.00' : 'none'}), ${c.blurs} live blurs`);
}
say(`8 same picture for the same time: ${await page.evaluate(() => [750, 2400].every((t) => M.same(t, {}) && M.same(t, { reduced: true })))}`);

const cells = existsSync(join(folder, 'sheet.json')) ? JSON.parse(readFileSync(join(folder, 'sheet.json'), 'utf8')) : null;
say(`7 sheet  ${JSON.stringify(await page.evaluate((c) => M.atlas(c), cells))}`);
const clear = await page.evaluate(() => { const c = document.createElement('canvas'); c.width = Stage.sheet?.width ?? 1; c.height = Stage.sheet?.height ?? 1; return c.toDataURL('image/png'); });
const without = await open(resolve(folder), fixtures, { '/sheet.png': Buffer.from(clear.split(',')[1], 'base64') });
const [a1, a2] = [await page.evaluate(() => M.sum(2500, { floor: 'slate' })), await without.page.evaluate(() => M.sum(2500, { floor: 'slate' }))];
say(`7 brightness at 2500 ms with the sheet ${a1}, with an empty sheet ${a2} (equal means that the effect does not use its sheet)`); await without.close();
const times = [100, 400, 690, 710, 750, 800, 900, 1000, 2000, 3000, 4100, 4700, 5100, 5250, 5400, 6000];
for (const [name, o] of [['slate-theirs', { floor: 'slate' }], ['slate-ours', { floor: 'slate', flasks: flasks('ours') }], ['chalk-theirs', { floor: 'chalk' }], ['lantern-theirs', { floor: 'lantern' }], ['slate-theirs-reduced', { floor: 'slate', reduced: true }]]) say('picture ', save(resolve(shots), name + '.png', await page.evaluate(([t, o]) => M.sheet(t, o), [times, o])));
for (const floor of ['slate', 'chalk', 'lantern']) for (const side of ['theirs', 'ours']) save(resolve(shots), `grey-${floor}-${side}.png`, await page.evaluate(([t, o]) => M.sheet(t, o, 2, 0.6, true), [[400, 2500], { floor, flasks: flasks(side) }]));
say('picture ', save(resolve(shots), 'busiest.png', await page.evaluate((t) => M.sheet(t, { floor: 'lantern', ...Stage.busy }, 2, 0.75), [760, 1100, 1600, 3000])));
if (b.errors.length) say('\nErrors in the page:', [...new Set(b.errors)].slice(0, 5).join(' | '));
await b.close();
