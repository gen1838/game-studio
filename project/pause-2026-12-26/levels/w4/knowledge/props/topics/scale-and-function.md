# Scale and function

Open this when setting sizes, handles, heights and proportions, or when an object looks like a toy or a giant's. Numbers in brackets point to `../references.md`.

## Where sizes come from

Use this order. Stop at the first that applies.

1. **The game's own numbers.** Player height, reach, capsule, step height, camera distance, and the size list kept by environment. These win.
2. **A gameplay need.** An object the player hides behind, climbs or lifts gets its height from design, not from history. Ask for an information sheet: exact size, the height it sits at and how far away the player stands [14].
3. **A measured real object,** from a museum, a catalogue or a workshop book.
4. **The hand or body that uses it,** when nothing else is known.

Write the size and where it came from in the asset register. If the listed size is wrong for the object, ask the owner of the list to change it. Do not deliver another size.

## The person beside it

Place a figure of the player's height next to the object at every stage: silhouette, blockout, finished [35] [20]. Check the grip, whether anything clips, and whether the object is within arm's length [11]. Artists often get handles wrong in both directions, tiny or huge [21].

Useful real sizes. These are ordinary adult figures; where no source is given they are rules of thumb.

| Part | Size |
|---|---|
| Table top | 0.76 m, with about 0.64 m clear below the rails [69] |
| Seat | 0.45 m |
| Work surface used standing | 0.85 to 0.95 m |
| Forge hearth | about 0.76 m [63] |
| Round grip for one hand | 30 to 40 mm across |
| Room for fingers behind a handle | at least 40 mm |
| Door handle | about 1.0 m above the floor |
| Knob turned with fingertips | 15 to 30 mm across |
| Wheel turned with two hands | 0.3 m or more |
| Dial read by someone standing | 1.4 to 1.6 m high |

At a third person camera, true sizes for small things vanish. Enlarge the parts that carry meaning, such as handles, latches and dials, and leave the whole at its true size (rule of thumb: up to 1.3 times). State the factor. If characters have realistic proportions, objects should stay near real size too [26]. If characters are stylised, take the factor from the approved character, not from taste.

A real size can still feel wrong through the game camera. Real figures are a start; walk up to it and judge [27].

## What tells the eye how big it is

- **Parts of known size.** Bolts, planks, bricks, hinges, rungs and finger marks keep their real size when the object grows. Large things look large because they carry many small parts, not because the parts are scaled up [25]. A crane with giant bolts looks like a toy crane.
- **Edge width.** A bevel too wide makes the object look small, one too thin makes it look huge or unreal. A hand in the picture exposes both [22].
- **Marks.** Fingerprints of the wrong size make a whole object feel off [8]. So do scratches, brush strokes and wood grain.
- **Board width.** Few trees give boards wider than 0.3 m, so a wide top needs joints (rule of thumb).
- **Thickness.** Sheet metal has a rolled or folded edge; wood has visible thickness. A shape with no thickness reads as paper.

Never fix size by scaling the finished object. The bevels, the bolts and the texture density all go wrong together. Change the shape and keep the small parts as they were.

## Does it work?

Walk through one full use, as the user:

1. Approach. Is there room to stand? Which side is the front?
2. Hold. Does the hand fit, with knuckles clear of the frame?
3. Move. Does the lever swing without hitting anything? Is the lid's hinge on the axis it turns on?
4. Load. Where does the weight go? Follow it to the ground through legs, brackets and joints.
5. Finish. How is it emptied, locked, cleaned and repaired? A part that wears must be able to come off.

Move the parts in the blockout before you add detail. Moving parts, hand positions and feedback belong to the first rough stage [5] [6].

## Balance and strength

Rules of thumb, enough for a believable look:

- The centre of weight stays inside the feet. Lean only when something holds it.
- A longer arm needs a deeper bracket or a brace. Loads hanging sideways need a diagonal.
- Wood is thick, iron is thinner, brass and copper sheet is thin and stiffened by curves, rolled rims and ribs.
- A chair or stool top should not reach beyond its feet; a person standing on the edge would tip it [69].
- Pressure wants round shapes. Boilers and tanks are cylinders with domed or stayed ends, never thin flat boxes [66].

If the style exaggerates, exaggerate the same direction the force goes: heavy base thicker, light arm thinner. Do not stretch evenly.

## Different players' views

- **Third person:** the overall feel counts; detail smaller than a few pixels is lost [6].
- **First person or in the hand:** one view may fill the screen most of the time [6], so put the budget there.
- **Turned in the hand by the player:** every side must be finished, and lighting must suit all of them [23].

Compute the size on screen: `pixels = size in metres x screen height / (2 x distance x tan(vertical field of view / 2))`. At 1080 lines and 60 degrees, one metre at 3 m covers 312 pixels, at 6 m 156, at 10 m 94 (computed). Below about 2 pixels, a detail is only noise (rule of thumb).

## Checks

- Overall size within 2% of the listed one, or a change asked for in writing.
- A figure stands beside it in the picture.
- Handle, seat and reach compared with the table.
- Small parts are at real size after any change of overall size.
- One full use traced, with no collision between moving parts.
- Size on screen computed for the nearest and the usual distance.
