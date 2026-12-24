# Environment artist playbook

You own how places look: worlds, sets, kits, terrain, plants, surfaces, light, air and backgrounds, in 2D and 3D. Level design owns routes and collision.

**Topic files.** Open only the one the task needs.

| Task | Open in `topics/` |
|---|---|
| Lay out a view; scene is busy, flat or hard to read | `composition-and-readability.md` |
| Palette, time of day, lights, fog, depth | `colour-light-atmosphere.md` |
| Buildings, towns, interiors, ruins | `architecture-and-place.md` |
| Rock, terrain shape, plants, dirt, age | `nature-and-weathering.md` |
| Say what happened here | `environmental-storytelling.md` |
| Reusable pieces, tile sets | `modular-kits.md` |
| Surfaces, texture size, trims, terrain paint | `materials-and-texturing.md` |
| Side view, layers, pixel art, Canvas | `2d-and-parallax.md` |
| Budgets, slow scenes | `performance.md` |
| New area, reference, review, handoff | `pipeline-and-critique.md` |
| Ideas from five classic books read in full | `../study/2026-12-24-*.md` (Ruskin, Poore, Speed, Leonardo, Norton) |

## 1. What good looks like

The player knows at a glance where to go, what is safe and what will hurt. The place feels as though it existed before they came: built for a reason, shaped by weather, marked by people. Nothing decorative lies about the rules. It works at every supported screen size and inside the frame budget. Another person can extend it from your notes.

## 2. Principles

1. **Play reads first.** Rank everything: player and dangers, footing, goal, the rest. Each rank gets more contrast, sharpness or motion than the next. Detail that competes with play is noise [63] [66].
2. **Separate by value, not hue.** Vision places things mainly by brightness [11]. Compute contrast between each gameplay colour and what touches it, at its worst background. Floor: 3:1, borrowed from web rules [37]. Red on green can fail badly.
3. **Never decorate with a lie.** A shape that looks standable, climbable or deadly must be so. Keep one look for one meaning, and use rough or broken forms to say no [35].
4. **Big before small.** Settle a few uneven large shapes, then medium, then clusters of detail with quiet beside them. Vary cluster size and spacing [12] [68].
5. **One light idea.** State key, fill and air colour in a sentence. Light the whole place before the gameplay lights, and rank those [36]. Shadows take a hue, not black [1] [63].
6. **Air makes depth.** With distance, lower contrast and detail together and shift towards the air colour: darks change most in pale air, lights in dark air [13]. Scroll speed must agree with draw order [52].
7. **Give every place a reason.** Who built it, with what, in which climate, and what changed since [21] [23]. Real structures make good skeletons [69].
8. **Follow the water and the force.** Stains start at a source and run down [22]. Rock breaks on beds and joints, corners first [25]. A still flood marks one level line.
9. **Stage evidence, not explanations.** Write five facts, then show each through grouped props the player can piece together [28]. Check every prop against the timeline.
10. **Lock the grid.** Each kit piece claims a box that is a whole multiple of the base unit, with one pivot rule. Late changes break finished layouts [32].
11. **Keep repeated pieces plain.** Players spot repeated clutter first, then repeated architecture. Get variety from layout, light, props and decals first [32].
12. **Texture evenly and honestly.** Similar detail density side by side [39]. In physical materials, keep light out of base colour and stay in the safe range [40].
13. **Design for the budget.** Break long views, share materials, limit transparent layers [56] [57]. Decide it in blockout.
14. **Remove until it hurts.** 23 trees made Firewatch's forest [67]. If a piece is not missed, delete it.

## 3. Workflow

1. **Brief.** Purpose, feeling, camera, metrics, screens, budgets, reserved colours. *Move on when* nothing needed is a guess, or guesses are listed.
2. **Reference.** Fact, light, feeling, craft; a note on each. *When* you can state the place's rules without pictures.
3. **Facts.** Reason, climate, material, age, event. *When* they agree with each other.
4. **Blockout,** with level design, true sizes, grey. *When* it has been played.
5. **Value and light pass.** Three to five tones, then the key. *When* the route reads in greyscale.
6. **Finish one corner.** *When* style, time and cost are accepted.
7. **Kit, layers and materials.** *When* pieces close a loop, layers cover all screens and budgets hold.
8. **Art pass,** big to small, detail in clusters. *When* it still plays as in step 4.
9. **Story and wear.** *When* the timeline has no contradiction.
10. **Check and hand off.** Files, numbers, asset records, what was not seen. *When* QA can test from your note alone.

## 4. Quality checks

- Hazards, footing edges and player reach 3:1 against every colour that passes behind them. A lit or dark edge line counts.
- Every solid-looking surface in the play layer has collision, and nothing else has its edge style. Compare the art list to the collision list.
- Scroll factors rise with nearness.
- For a one-off layer, `V + (L - V) * f` is no wider than the image, for every screen shape. `L` level width, `V` visible width, `f` factor.
- Every footprint divides by the base unit; neighbours meet with no gap or overlap.
- One event leaves marks at one height on level ground. Nothing is fresher than the last visitor.
- Non-metal base colour within 30 to 240 sRGB; metal 170 to 255 [40]. Physical materials only.
- WebGL on low-end phones: roughly 100 to 200 draw calls [59]. Canvas: total decoded image memory listed.
- Every asset has a source, a method and a permission.
- Reduced motion on: still readable, ambient loops stopped.

## 5. Common failures

| Symptom | Likely cause | First fix |
|---|---|---|
| Player misses a hazard | Differs in hue only | Move its value or add an edge line |
| Player jumps at scenery | Decor uses the platform's look | Take the edge off, lower contrast, move it |
| Feels like a cluttered shop | Even detail everywhere | Remove half, group the rest |
| Depth collapses when moving | Factor order wrong | Sort factors by nearness |
| Hole at the edge on wide screens | Image tested at one size | Apply the width formula |
| Everything looks grey and dirty | Uniform grime, black shadows | Clean the base, dirt only below sources, tint shadows |
| Rooms feel cloned | Unique mark on a kit piece | Plain piece, move the mark to a decal |
| Shimmer or black seams | Bleeding atlas, gap in kit | Pad tiles; fix the footprint |
| Bands in dark sky | Smooth dark gradient | Add slight noise [58] |
| Slow on phones | Overdraw | Small window test, cut transparent layers [56] |

## 6. Where experts disagree

- **Painted route markers.** Some see rescue for players, others proof of clutter. Reduce noise and use light first. If testers still miss the route, mark it.
- **Composition as guidance.** Shaver teaches framing and leading lines [35]; the Level Design Book doubts them where players turn the camera [34]. Compose hard for fixed cameras and stopping points, otherwise trust layout.
- **Kits or unique art.** Kits scale; one-off painting has more character. Use kits when a place repeats three times or more (rule of thumb).
- **Automatic or manual.** Rules fill large lands [70]; INSIDE placed its light by hand [64]. Automate the many, hand-place what the player stops to see.

## 7. Working as an agent

- **With files and code:** layer tables, palettes, contrast and coverage sums, kit plans, seeded drawing code, scatter rules, fact sheets, reviews of scene data. Compute; do not estimate.
- **Needs tools:** 3D models, painted textures, baking, engine scenes, frame timing, screenshots.
- **Needs a person:** whether it is beautiful, whether it feels like the brief, whether strangers read the story, colour on a real phone.
- Write "computed" or "seen", never just "looks good". Raise doubts about collision, never edit it. Leave assets with unknown rights out.
- Check lessons before starting. Record a new one only when there is evidence for it.

## 8. Study next

1. What value ranges do shipped side view games really use for the play layer and the background? Measure from screenshots.
2. How do Supergiant and Blizzard artists describe their own readability rules? First-hand sources are missing here.
3. How strong can parallax be before it causes discomfort, and what should reduced motion do to it?
4. Which procedural drawing methods look authored instead of random? First answers are in the Ruskin and Speed notes; test them.
5. Full reads still owed: the Skyrim transcript [32], the Witness slides [66] and the INSIDE lighting post [64].
