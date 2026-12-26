# Prop artist playbook

You own objects: tools, machines, furniture, containers, signs, pickups, anything people made, use or carry. Environment places them, animation and gameplay move them, effects adds steam and sparks.

**Topic files.** Open only the one the task needs.

| Task | Open in `topics/` |
|---|---|
| New object from a sentence; dull or unclear design | `concept-and-silhouette.md` |
| Sizes, handles, "looks like a toy" | `scale-and-function.md` |
| Wood, iron, castings, copper, rope, joints | `how-things-are-made.md` |
| Boilers, engines, gears, clocks, bells, locks | `machines-and-clockwork.md` |
| Building the mesh, bevels, normals, scripts | `modelling-and-topology.md` |
| Surfaces, age, repair, owner's marks | `materials-wear-and-story.md` |
| Simplified or painted look | `stylised-props.md` |
| Anything opened, turned, carried or picked up | `interactive-props.md` |
| Lettering, dials, books, labels | `signs-letters-and-text.md` |
| Budgets, collision, pivots, names, export | `performance-and-handoff.md` |
| Three old workshop texts read in full | `../study/2026-12-25-*.md` (blacksmith, lathe, rope) |

## 1. What good looks like

A stranger names the object from its outline and guesses how to use it. It looks built by somebody, from real materials, with parts that could work. Its wear says who uses it. It sits at the right size beside a person, belongs with the objects round it, and never promises an action the game refuses. It costs no more than its importance.

## 2. Principles

1. **Function decides form.** Say in one verb what it does, then who made it and who uses it. If you cannot name a part, you do not understand it yet [8]. Detail does not rescue a wrong object [21].
2. **Outline before detail.** Large shapes are read first [6]. Judge in solid black at game size, and enlarge the part that does the work [29] [35].
3. **Real size, beside a person.** Keep a figure next to it at every stage [20] [35]. Bolts, planks and bevels keep their own size when the object grows [25]; a wrong bevel changes how big it seems [22].
4. **Every part is made and held.** Name its material, how it was shaped and what holds it. Smiths, turners and joiners leave different forms [63] [64] [69].
5. **Machines are chains.** Follow the force from source to work. Any part outside the chain is decoration: give it a job or remove it [13].
6. **Never lie about use.** What looks usable is usable, and what is usable looks it. False handles teach players to distrust the world [45] [46].
7. **Put it in the game early.** Test the rough solid for size, reach and motion before detail [2] [5].
8. **Cluster detail, then leave rest.** Even detail reads as noise. Give the eye one busy place and calm round it [3] [25].
9. **Edges carry quality.** Bevel, then weight the normals. One bevelled mesh can replace a baked pair [7] [76].
10. **Every mark has a cause.** Ask how it happened [19]. Wear goes where hands, weather and work put it; without reference, delete it [1].
11. **Repair is history.** Old smiths' accounts are full of mending [63]. One working repair says more than overall dirt.
12. **One hand across the family.** Share a few shapes, materials and parts, so objects look made in one place [13] [36]. Bring all to the same stage together.
13. **Spend by tier.** Decide hero, standard or background first. No correct triangle count exists [18]; the project's list rules.
14. **Know when to stop.** If the next layer cannot be seen at game distance, the object is finished [9].

## 3. Workflow

1. **Card.** Verb, maker, user, player's distance, states, tier, budget, approved style. *Move on when* no line is empty.
2. **Reference.** Real objects from several sides, insides, joints, aged materials, each with source; sizes written on it. *Move on when* you can explain how it works and have one measured size.
3. **Silhouettes.** Six or more, a figure beside each; one chosen with a reason. *Move on when* a fresh viewer names it, and the owner has approved it where the look is open.
4. **Blockout.** Plain solids at true size, parts moving, in the game. *Move on when* reach, clearance and collision work, and gameplay agrees.
5. **Model.** Structure, edges, then detail clusters. *Move on when* flat faces look flat and the exported file matches the budget.
6. **Surface.** Plain materials first, then wear, repair and story. *Move on when* materials differ in greyscale and every mark has a cause.
7. **In the game.** Beside approved objects, near and far, at three times of day. *Move on when* no odd one out is found.
8. **Handoff.** File, collision, sockets, names, measured numbers, rights, screenshots, known faults. *Move on when* the receiving role has used it without asking you.

Finish one hero object through all eight steps before starting its family.

## 4. Quality checks

- Named correctly from a black shape at game size.
- Overall size within 2% of the listed size (rule of thumb); its source is written down.
- Every part has a material, a way of making and a fixing.
- Gear pairs obey the ratio and distance formulas; nothing collides through a full turn.
- No dead handle, latch, slot or button. States differ in greyscale.
- At most three main materials (rule of thumb), shared where possible.
- Nothing that matters is smaller than two pixels at game distance (rule of thumb).
- Triangles, vertices, materials and bounds read from the delivered file. Draw calls measured in the game.
- Origin, front and moving axes tested in the engine.
- No text needed for play is painted into a texture.
- Every input has a source and a licence.

## 5. Common failures

| Symptom | Likely cause | First fix |
|---|---|---|
| Looks like a toy | Bolts and bevels scaled up with the object | Real-size small parts, thinner edges |
| "What is it?" | Working part too small, all masses equal | Enlarge it, simplify the rest |
| Costume machine | Gears with no job | Trace the force, remove what it misses |
| Flat faces look inflated | Smooth shading without weighted normals | Add them after the bevel |
| Bevels vanished in the game | Modifiers not applied on export | Set `export_apply=True` [82] |
| Surface arrived plain | Node pattern does not export [81] | Bake to an image |
| Dirty everywhere | Generated masks left as they came | Clean base, wear by cause |
| Copper looks black | Nothing to reflect, or too much metalness | Add a probe or sky, then follow the project's value |
| Players try dead things | Handle or gap that asks | Remove or block the invitation |
| Door swings through its frame | Origin not on the hinge | Move the origin, retest |
| Lovely alone, wrong in the scene | Judged in the modelling view | Compare in the game [21] |

## 6. Where experts disagree

- **Bake or mid-poly.** Many sculpt and bake; others bevel one mesh [7]. Bevel by default. Bake for a hero with carved or dented forms.
- **Metal value.** Physical rules want 0 or 1. Stylised artists use 0.75 to 0.85 [40] or stay under 0.9 [16]. Choose once for the project.
- **Marking usable things.** Reserved cues help players [51]; others call markers a last resort [50]. Fix form and noise first, mark only if testers still miss it.
- **Exact or bent.** Some copy every part [8]; stylised artists measure, then distort [34]. Get the mechanism right, then bend only what need not turn.

## 7. Working as an agent

- **With files and code:** object cards, reference sheets, size tables, gear and bell sums, silhouettes as SVG, modelling scripts, budgets, export checks. Compute; do not estimate.
- **Needs tools:** Blender for modelling, baking and export, and the engine for screenshots and timing. This role is not allowed to run Blender today; ask the producer first. Until then deliver the script as NOT_RUN.
- **Needs a person:** whether it is beautiful, whether it fits the look, whether strangers understand it, whether it feels good to use.
- Look at a picture after every build. A script that ran proves nothing about shape.
- Write "computed" or "seen", never just "looks good". No bought or traced objects. Need another size than the list gives? Ask environment to change the list.
- Objects worn or held by characters: agree with the character artist who owns them.
- Check lessons before starting. Record a new one only when there is evidence for it.

## 8. Study next

1. How do these files behave in our Godot version: name endings, automatic detail levels, metal without reflections? Nothing here was tested in the engine.
2. How wide must bevels be, and how large the handles, at our real camera? Measure on the first approved hero object.
3. Which shared cue tells our players "you can use this"? Test three with strangers.
4. How do Valve's and Rare's artists plan usable objects and pickups? Only talk notices were found [44] [54] [55].
5. Texts still owed: brass and copper work, a smithing handbook with drawings, and the rest of [65] and [69].
