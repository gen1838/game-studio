# Art playbook: art director and technical artist

## What good looks like

The player reads the screen correctly before they admire it. Danger, character and goal stand out in the busiest second of play, not only in the approved picture. A few written style rules let ten people, or ten agents, make things that belong together. Every asset runs inside its budget on the weakest supported device, and every file has a known right to ship. The art director explains each correction by showing it.

## Principles

1. **Rank what must be read, then spend contrast in that order.** Strong contrast everywhere is contrast nowhere. Write the order for each screen, usually danger, player, goal, reward, background. Background never outshines the front [1][18][20].
2. **Separate by lightness first, hue second.** Hue fails for colour blind players and in bright rooms. Hold 3:1 between a thing the player must see and what touches it. Do not round 2.9 up, and test the worst spot [1][6].
3. **Judge an effect over its whole life, in its worst scene.** A still shows the best instant. Step through it with a danger active, the brightest background and the most actors, then with the background off [2][20].
4. **Visual weight equals gameplay weight.** A small bonus must not look bigger than a deadly attack. Give each effect one main element the player needs and let the rest be quiet [2][20].
5. **Reserve colours for meaning.** Once coral means danger, a coral sparkle is a lie. List reserved colours in the style guide and reject near matches too. Back every colour with a shape, position or movement [1][3][6].
6. **Never ship an unsafe flash.** At most three flashes in any second, unless the flashing area is small. The web standard allows flashing over at most 25% of any 341 by 256 CSS pixel area, about 21,800 square pixels. Apply this to the default version, not only to a settings option [3][7].
7. **Give every moving effect a calm version.** Remove, reduce or replace the motion and keep the message: a colour change, an icon or a still pose [8].
8. **Lock the style with a few benchmark images and measurable rules.** Agree on them before making many assets. "Outline 1 pixel, light from the top left, shadow at this colour" can be checked. "Cosy" cannot [5][15].
9. **Set budgets on a named device, and measure.** File size is not memory. A 4096 by 4096 image takes 64 MiB in memory uncompressed, however small the file. Large overlapping see-through layers cost most on phones [10][11][13][16].
10. **Art follows the rules of play.** Never move a danger, stretch a collision shape or delay an event to suit a picture. If the art cannot be made fair, send the question to the designer. This is a studio rule.
11. **Know the right to ship before import.** "Free" is not a licence. Record source, author, licence text, changes and required credit. No commercial right or no known author means it does not ship [14][15].
12. **Leave places for the eye to rest.** Detail spread evenly turns to noise when things move. Put it where the player should look and keep large quiet areas [18][19].
13. **Correct by showing.** A quick draw-over or a changed value beats a paragraph of adjectives. Name the rule, show the fix and say what must stay [5].
14. **Prove one asset through the whole pipeline before making twenty.** Make it, export it, import it, light it, animate it and measure it. Most pipeline faults repeat in every file [12][14].

## Workflow

1. **Read the goal.** Output: the read order for the screen and the asset list. Check: every asset has a job the player would miss.
2. **Collect references with sources.** Output: a small board that says what to take from each image. Check: no single living artist or game is being copied.
3. **Write the style rules.** Output: palette with roles, value ranges, shapes, outline, light, motion, budgets and reserved colours. Check: a second person can judge an asset with the rules alone.
4. **Block out in flat values.** Output: the scene in grey. Check: danger, player and goal can be found without colour.
5. **Make one benchmark scene.** Output: final quality for one small area, running in the game. Check: owner approval, contrast and cost.
6. **Produce in small batches.** Output: assets, register entries and import checks. Check: each batch sits beside the benchmark, not alone.
7. **Integrate and test in motion.** Output: captures at rest, at the busiest moment and in calm mode. Check: worst contrast, flash count, frame time.
8. **Hand off.** Output: files, register, measured before and after cost, and open questions. Check: QA can repeat every capture.

## Quality checks

- Things that matter hold 3:1 or better against their surroundings at every sampled moment, not on average [6].
- In greyscale at play size, a new viewer points to danger, player and goal in a second or two. The time is a rule of thumb.
- No sequence exceeds three flashes in any second over the size limit. Count overlapping effects together [7].
- Reduced motion shows the same information as full motion [8].
- Texture memory = width × height × 4 bytes when uncompressed. Mipmaps add a third [10].
- Texture size fits its size on screen. Two times the drawn size is a sensible ceiling, as a rule of thumb.
- At 60 frames a second the whole game has 16.67 ms. Art gets a written share of that.
- For browser canvas: no live blur, repeated shapes pre-rendered, still layers kept apart from moving ones [9].
- For realistic materials: non-metal base colour stays about 30 to 243 on the 0 to 255 scale, with no painted light [12].
- Every shipped file has a complete row in the asset register.

## Common failures

| Symptom | Likely cause | First fix |
|---|---|---|
| "I didn't see it" deaths | Effect or decoration matches the danger in value or place | Lower the effect's opacity and size, then shorten it |
| Danger is on top but still lost | Same lightness as the glow behind it | Change the value behind it, not only the layer order |
| Good still, messy play | Approved from one frame | Review a sheet of frames across the full effect |
| Assets look like different games | No benchmark, or rules made of adjectives | Fix one benchmark and measure the outliers |
| Smooth on desktop, slow on phone | Overlapping transparency or oversized textures | Shrink the window. If speed returns, it is painted area [11] |
| Hitch the first time an effect plays | Shader or image prepared on first use | Load and draw it once behind the loading screen |
| Shimmering pixels | Uneven scaling or in-between positions | Whole number scaling and one rule for rounding |

## Where experts disagree

- **Readability or fantasy.** Competitive studios cut spectacle to keep play clear [20]. Story games may let a big moment take over. Choose by cost to the player: if they can lose something during the effect, clarity wins.
- **Fixed style guide or room to explore.** Early boards unify a team, and early rules can freeze a weak idea [5]. Explore until the benchmark is approved, then change rules only by decision.
- **Compress or keep textures raw.** Compressed formats save memory and can spoil pixel art and flat colour [10][13]. Compress large 3D textures. Keep small pixel sprites raw.
- **Generated art.** Fast for exploring, unclear for ownership [22]. Record the tool and the human changes, check store rules, and ask the owner before shipping any.

## Working as an agent

**With files and code alone:** write style rules, draw with code or SVG, calculate contrast, flash rate, coverage and memory, sample an effect over time, check licences and keep the register.

**Needs outside tools:** a browser or engine for captures and frame time, an image viewer, a real phone. Image and 3D tools for painted or sculpted work.

**Only a person can judge:** whether it is beautiful, whether it feels right, comfort for sensitive players, and final legal questions.

Say "calculated", "captured" or "seen by a person", and never blur them. If you did not see it move, write that and name who should.

## Study next

- How do small teams test readability with new players cheaply and early?
- Which phone should be this studio's baseline, and what does its painted area limit look like?
- How does perceived contrast differ from the 3:1 formula on dark scenes?
- What do players accept, and reject, in generated art?
