# Review: lantern swing, boar charge, hero walk

**Nobody has watched these clips.** I had files only, so every number here is arithmetic. I cannot say I watched them at full speed, and the ticket should stay open until someone does.

## Why players complained

**Swing, "late and floaty".** The rules hit from 200 to 300 ms. The contact pose showed from 333 to 417 ms, so it began 33 ms after the hit window had closed. During the real hit, the lantern was still behind the hero's head. The press also felt ignored: the first pose is close to idle under a 150 ms blend, so the first clearly new pose came at 125 ms (7.5 frames, target 3).

**Boar, "comes out of nowhere".** The tell lasts 400 ms, but dust at 95% opacity covers the whole body for the first 160 ms. That leaves 240 ms visible. Players need 300 ms: 250 to notice and decide, plus 50 for the dodge to start. It was 60 ms short.

**Walk, "looks like ice".** The feet cover 1.5 units in 0.5 s, or 3.0 units/s. The hero moves at 4.5, so the feet slide 1.5 units every second.

## Also found

- The trail reached 2.6 units and the hit reaches 1.8. It was 44% too long, so clear misses looked like hits.
- Control returns at 550 ms, but the hero was still stretched forward and only looked ready at 833 ms. The clip also outlasted the 700 ms move by 133 ms.

## What I changed

- **Swing:** removed the blend and the `lift` pose, so the coil shows at once. Contact and trail now match the hit window. Follow-through carries the weight, and the hero is ready at 550 ms. The new `ready` entry holds the last settle drawing.
- **Trail:** radius cut to 1.8.
- **Boar:** dust moved behind the body and limited to the scraping hoof. The full 400 ms tell is now visible, 100 ms more than needed.
- **Walk:** playback rate 1.5. The loop takes 333 ms, and the feet move at 4.5 units/s. Footstep markers stay on the same drawings.

## What I did not change

- **`combat_rules.json`.** The designer owns it. Moving the hit window to match the art would add 133 ms before every hit, making "late" worse. The boar's telegraph is already long enough once the dust is out of the way.
- **The walk's 1.5 units per loop.** That describes the drawings. Editing the number would hide the slide, not fix it.

## Needs a person or another owner

1. **Watch all three at full speed.** Does the coil held for 200 ms look strong or frozen? Does the jump to contact read?
2. **Walk pace.** The feet now match, but at 6 steps a second it may look frantic. If so, redraw the walk to cover 2.25 units per loop and return the rate to 1.0.
3. **Contact drawing.** Check that the lantern reaches 1.8 units, measured from the same point as the hit and the trail.
4. **Engine check.** Confirm that it accepts the `ready` pose, that footsteps follow the playback rate, and that the trail stops if the hero is hit or dies mid-swing.
5. **Question for the designer.** A swing locks the hero for 550 ms. If the boar's tell starts less than 200 ms after the press, the hero cannot dodge in time, however fast the player reacts (assuming the cancel rule covers dodges). Is that intended?
6. **Boar tell.** Test it with new players, including when the boar starts off screen. It has no sound cue.
