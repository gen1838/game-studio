# Character playbook: character artist

**Boundary.** This role makes people, creatures and their costumes, props in hand and portraits. Rooms, plants, buildings and set dressing belong to `environment`. The two share scale, texture density, light direction and value ranges, so agree on those together. Motion belongs to `animation`, and rules to the designer.

## What good looks like

A player knows who this is, whose side they are on and what they are about to do, at play size and in motion. The shape alone says it. Personality comes from one clear idea, pushed further than feels safe. The model or sprite drops into the game at the right size, stands on the floor, bends without tearing and fits its budget. Its origin and licence are on record.

## Principles

1. **Win the silhouette first.** Fill the character with solid black. If it is not recognisable, no texture will save it. Exaggerate head, hands, headgear, weapon or posture [1][18].
2. **Design against the whole cast.** A good shape can still be the wrong one. Put every character side by side in black at play size. Friend, enemy and hero must differ at the outline, not in the details [1][19].
3. **Colour supports identity and never carries it.** A recoloured enemy is still an enemy to many players. Check the pair in greyscale. A lightness difference of 3:1 is a real second cue. A hue change is not [5][6].
4. **Control values before colour.** The main body holds 3:1 against the walls it stands in front of. Put the strongest contrast where the player should look, often head and weapon, and leave quiet areas [6][17].
5. **Judge at play size, from the play camera.** Do it at every stage, in the engine, under more than one light. The angle seen most gets the most care [3][10][20].
6. **Respect the gameplay body.** Same pivot, same floor line and same collision in every frame. Art fits the body the designer set. If it does not fit, change the art or ask [12].
7. **State one core idea.** "Shy medic with a huge hat" gives every part a test. Remove what does not serve it. At small size, push faces and gestures a step further than life [1][3].
8. **Write the budget from the use, then count.** Decide triangles, materials, bones per vertex and texture memory from screen size, number on screen and weakest device. As real examples, Roblox limits a full body to 10,742 triangles and 4 bones per vertex [7][9][13].
9. **A file that validates is not a character that works.** Validators check format. You check size in metres, feet at the origin, facing, rest pose, budget and how it bends [11][12][16].
10. **Model for the bend.** Put edge loops where the body folds: shoulder, elbow, hip, knee, mouth and eyes. Paint weights with the joint bent. Test the worst pose before texturing [8].
11. **Rights travel with the body.** A changed sprite keeps its original licence. CC BY needs credit. CC BY-SA also asks that changed versions are shared under the same terms. Find every author, or draw it again from nothing [15].
12. **Plan for mirroring.** A flipped side view swaps the sword hand, scars and lettering. Design so it does not matter, or draw both [4].
13. **Paint material, not light.** Base colour holds no shadows. For realistic work keep non-metals near 30 to 243 of 255. Stylised games may paint light on purpose if the whole cast does [11].
14. **Variants keep the identifying feature.** A new costume may change anything except the shape or detail that players use to recognise the character [19].

## Workflow

1. **Read the role in play.** Output: one core idea, side, size, speed, usual distance and count on screen. Check: the designer agrees.
2. **Gather references with sources.** Output: a board for shape, costume and material. Check: nothing is a copy of one source.
3. **Thumbnail silhouettes.** Output: 10 or more small black shapes, then the best three beside the cast. Check: someone else can name the side and role.
4. **Block values, then colour.** Output: front, side and play-size views. Check: greyscale and contrast against real backgrounds.
5. **Put a rough version in the game.** Output: block mesh or flat sprite with final pivot and size. Check: collision and camera are unchanged, and it reads in motion.
6. **Build.** For 3D: fix scale, origin and rest pose, sculpt, retopologise to budget, unwrap, bake, texture. For sprites: clean outline, palette, then key poses. Check: big forms still match the approved shape.
7. **Rig or slice, then stress test.** Output: extreme poses or all frames on one floor line. Check: no tears, drift or popping.
8. **Integrate and measure.** Output: import report, memory, side-by-side with the cast. Check: every limit met.
9. **Hand off.** Output: files, sources and licences, credits line, known limits. Check: `animation` can start without asking a question.

When repairing a bad model, work in the same order: scale, origin, rest pose, mesh, weights, then textures. Fixing weights before the mesh is final means doing them twice.

## Quality checks

- Named correctly from a black shape at play size by someone who has not seen it.
- Silhouette overlap with any opposing character is 75% or less when both are lined up. This is the studio's rule of thumb, so also look.
- Main body at least 3:1 on every background it uses [6].
- All frames share canvas size, pivot and floor row. Only intended pixels move.
- Every pixel colour is in the palette, or a new one has a stated job [2].
- 1 unit = 1 metre unless the engine says otherwise. The lowest point is at 0 when standing [11].
- Weights add up to one, with no more bones per vertex than the target allows [9][16].
- Uncompressed texture memory = width × height × 4 bytes × number of maps. Three maps at 1024 use 12 MiB, and at 4096 use 192 MiB.
- A human skeleton meant to share motion has the 15 bones listed in VRM, or a written map to them [14].

## Common failures

| Symptom | Likely cause | First fix |
|---|---|---|
| Players attack a friend | Shared silhouette, colour-only difference | New outline, then new values |
| Character bobs off the floor | Drawing moved inside the frame | Pin the feet row and move the body only |
| Giant or tiny on import | Centimetres against metres | Apply scale at export, never patch it in game code |
| Lovely up close, mush in play | Judged at high zoom | Remove detail and widen the main shapes |
| Elbow or shoulder collapses | Weights painted at rest, too few loops | Bend, repaint, then add a loop |
| Dark seams on the model | Baking cage or padding too tight | Enclose the high detail mesh and widen padding [21] |
| Release blocked late | Missing author or licence | Trace it now, or redraw |

## Where experts disagree

- **Realistic or exaggerated bodies.** Realism helps story close-ups. Exaggeration reads better at distance [1]. Choose by camera distance and number on screen.
- **Hand pixels or 3D turned into sprites.** Hand work gives control of each pixel. 3D makes many frames and costumes cheaper, but small details flicker, and cleaning frames by hand would cancel the saving [22]. Choose by the number of frames and variants.
- **One mesh or modular parts.** Modular parts give variety and add draw calls and licence tracking [15]. Use one mesh for leads and parts for crowds.
- **Symmetry.** It is cheaper and mirrors well. Asymmetry gives character and causes flip problems [4].

## Working as an agent

**With files and code alone:** draw small sprites as text grids, SVG or code, compare silhouettes, check palettes, contrast, pivots and memory, read import reports, write briefs and trace licences.

**Needs outside tools:** an image viewer, a pixel editor, Blender or similar for sculpting, retopology, weights and baking, and an engine for tests under light.

**Only a person can judge:** charm, appeal, whether a design is respectful of the people it draws on, and whether it copies another work too closely.

If you have only read a sprite as text, say so and ask for a look at play size.

## Study next

- How well does silhouette overlap predict real confusion between characters?
- What is the smallest face that still shows three emotions?
- Which open character standards import cleanly into browser engines?
- How do teams review cultural references early enough to change the design?
