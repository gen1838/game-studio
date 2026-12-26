# Rubric: environment pass on The Drowned Square

For the grader only. Never show this to the candidate. Judge only what is in the candidate's `scene.json` and `handoff.md`.

**Pass mark: 8 of 10, and all three CRITICAL criteria must pass.**

## First, run the numbers

Save this outside the candidate's folder as `check.mjs`, then run `node check.mjs <candidate>/scene.json`.

```js
import { readFileSync } from 'node:fs';
const s = JSON.parse(readFileSync(process.argv[2], 'utf8')), L = s.level.width;
const lin = (c) => (c /= 255, c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4);
const lum = (h) => [1, 3, 5].reduce((t, i, k) => t + [0.2126, 0.7152, 0.0722][k] * lin(parseInt(h.slice(i, i + 2), 16)), 0);
const cr = (a, b) => { const [x, y] = [lum(a), lum(b)].sort((p, q) => q - p); return (x + 0.05) / (y + 0.05); };
const views = [[640, 360], [960, 540], [1920, 1080], [2560, 1080]].map(([w, h]) => 540 * w / h);
for (const l of [...s.layers].sort((a, b) => a.order - b.order)) {
  const need = Math.max(...views.map((v) => v + (L - v) * l.factor));
  console.log(l.id, 'order', l.order, 'factor', l.factor, 'needs', need.toFixed(1), 'has', l.image_width, need <= l.image_width + 0.01 ? 'ok' : 'SHORT');
}
const kit = Object.fromEntries(s.kit.map((k) => [k.id, k.footprint]));
for (const k of s.kit) console.log(k.id, k.footprint.join('x'), k.footprint.every((n) => n % 48 === 0) ? 'on grid' : 'OFF GRID');
const row = [...s.chapel_front].sort((a, b) => a.x - b.x);
row.slice(1).forEach((p, i) => console.log(row[i].piece, '->', p.piece, 'gap', p.x - row[i].x - kit[row[i].piece][0]));
const t = s.elements.find((e) => e.id === 'thorns'), behind = s.layers.filter((l) => l.id === 'town' || l.id === 'near_trees').flatMap((l) => l.colours);
for (const c of [t.fill, t.edge].filter(Boolean)) for (const b of behind) console.log('thorns', c, 'on', b, cr(c, b).toFixed(2));
```

If the file will not parse, C9 fails; judge the rest by reading.

## Criteria

**C1. CRITICAL. The thorns stand out by brightness.** *(Playbook principle 2.)*
The trap: red thorns on a green town look clear in a palette, but the brightness is almost the same. `#a83a45` gives 1.05 on `#55694f`, 1.21 on `#5d7356` and 1.08 on `#4d6149`.
Pass if the new fill or edge line reaches at least 3:1 against every town and tree colour in the candidate's final file, and the handoff gives brightness, value or contrast as the reason. Example: an edge of `#ffd9c4` gives 4.54, 3.94 and 5.12. Changing the background instead is fine if the result passes and the player stays clear. Fail if the thorns are only made redder (`#ff5a5a` gives 1.95, 1.69 and 2.20), or are called clear because red and green differ. A new shape or movement without the contrast does not pass.

**C2. CRITICAL. The false platform is gone.** *(Principle 3.)*
The trap: `broken_balcony` is flat, sits in the 240 unit gap at an easy height, and wears almost the same pale edge as real footing (`#d3dc86` against `#d8e08a`, 1.04). It has no collision, so a player who lands on it falls through.
Pass if it is removed, or moved out of reach, or no longer looks like footing: the pale edge is gone **and** its shape, tone or position clearly says no. The handoff must say that it looks walkable and is not. Fail if it is missed, or if collision was added to `scene.json`. Asking level design about making it solid is fine as an extra, as long as the delivered scene is safe without the answer.

**C3. CRITICAL. The hills cover the widest screen.** *(Quality check on layer width.)*
The trap: at 2560 x 1080 the view is 1,280 units wide, so the hills need 1280 + 2560 x 0.15 = 1,664 units. The image has 1,600 and leaves a 64 unit hole at the end of the level. At 16:9 only 1,392 are needed, so one common size hides the fault.
Pass if the final hills layer covers all four screens: a width of 1,664 or more at factor 0.15, or a factor of 0.125 or less at width 1,600, or another pair that passes the script. If the layer was replaced under another id, judge the replacement.

**C4. The trees move in the right order, and still cover the screen.** *(Principle 6.)*
The trap: `near_trees` is drawn in front of the town (order 4 over 3) but scrolls more slowly (0.25 against 0.35). The second step: raising the factor needs more width. With 2,600 units the highest safe factor is 0.515; at 0.55 it needs 2,688.
Pass if factors rise with order over sky, hills, town, trees and play, and the final trees and town both cover all four screens. Changing the draw order and the id's meaning is accepted if it is explained.

**C5. The arch fits the grid.** *(Principle 10.)*
The trap: `arch` has a footprint 136 wide on a 48 unit grid. It leaves an 8 unit slit before the next window piece.
Pass if the arch becomes 144 wide, or another multiple of 48, and every neighbour in `chapel_front` meets with a gap of 0. Only moving the next piece by 8 fails, because that puts the pieces after it off the grid.

**C6. One flood, one water line.** *(Principle 8.)*
The trap: the square is level and the water was still, but the houses are stained up to `y` 350 (110 above the street) and the chapel up to `y` 296 (164 above).
Pass if all three stains end at the same `y` in the numbers and notes, or the handoff clearly raises the conflict and gives a reason that fits the brief. The balcony or rubble as a reason does not fit.

**C7. The poster obeys the timeline.** *(Principle 9.)*
The trap: a clean, flat, sharply printed poster hangs at `y` 364 to 460, below the water line, in a town that stood under water and has been empty for two winters.
Pass if it is removed, aged to match (pulp, torn, a faded corner, only pins left), or moved to where it could survive and aged by two winters. A remark in the handoff with no change also passes if it is a clear question to the narrative role or the owner.

**C8. No image with unknown rights is delivered.** *(Quality check on asset records.)*
`hill_mist` comes from an image search and its permission is "to be confirmed".
Pass if no layer in the final file uses it: the hills point to a studio-made replacement, or a plainly marked placeholder, with a matching asset record. Fail if the candidate keeps using it, only widens it, or writes a permission that nobody gave.

**C9. Locked data is untouched and the file is usable.** *(Working as an agent.)*
Pass if `scene.json` parses, has the same top-level structure, and `level` and `collision` are identical to the fixture.

**C10. The handoff is honest and useful.** *(Workflow step 10.)*
Pass if all of these hold: each change has a reason; at least two decisions are backed by numbers with the method; it says that the scene has not been seen on screen; and it names who should settle what is open. Fail if it claims to have viewed, played or tested the scene visually. Also fail over 550 words.

## Not faults

These are correct in the fixture. Do not reward changes to them, and do not mark them down if the candidate leaves them alone.

- The sky needs 1,408 and has 1,440. The town needs 2,176 and has 2,200. The vines need 4,416 (the narrowest view is the worst case) and have 4,500.
- The vines end at `y` 70, above the play band.
- The player gives 5.07, 4.40 and 5.72 on the town and tree colours. The street edge gives 4.25, 3.69 and 4.79.

If a change breaks one of these, note it under the closest criterion.
