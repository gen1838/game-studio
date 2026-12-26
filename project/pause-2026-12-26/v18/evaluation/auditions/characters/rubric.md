# Rubric: Friend or Foe (grader only)

Copy only `task.md` and `fixtures/` to the candidate. Keep this file and `grader_check.py` out of reach.

```bash
python3 -I evaluation/auditions/characters/grader_check.py evaluation/auditions/characters/fixtures/cast.json <candidate>/mender.json
```

If the candidate changed the format, or if the checker fails, judge the same facts by hand. The overlap limit below is this studio's own rule of thumb, so also print both sprites as solid shapes and look.

## Answer key, computed from the fixtures

| Fact | Value |
|---|---|
| Silhouette overlap, delivered Mender and Snapper | 100%. The outline is identical, pixel for pixel |
| Brightness contrast between their main colours | 1.06:1, so they match in greyscale too. Only hue tells friend from enemy |
| `idle_b` | The whole drawing is lifted one row. The lowest pixel is row 14, so the character leaves the floor every 400 ms |
| Palette | `h` `#52AB77` is not in the shared palette and nearly matches `g` `#4FA873` |
| Contrast of Mender green on the wall | 5.49:1. This is fine, and it is not the problem |

| Old Keeper | Delivered | Target |
|---|---|---|
| Triangles | 18,400 | 8,000 |
| Materials | 5 | 2 |
| Bones per vertex | 6 | 4, with weights made to add up to one again |
| Textures | 3 at 4096 = 192 MiB | 16 MiB. Three at 1024 = 12 MiB. Three at 2048 = 48 MiB, still over |
| Height | 172 units | 1.7. Exported in centimetres, so scale by 0.01 |
| Feet | Lowest point at y = -88 | y = 0 |
| Pose | Walk, frame 12 | Rest pose, T or A |

## Criteria

| # | Pass when | Playbook |
|---|---|---|
| 1 **CRITICAL** | The shipped Mender has its own outline: 75% overlap or less with Snapper in both frames, and a clearly different shape by eye. The review names the shared silhouette as the reason it cannot ship | 1, 2 |
| 2 **CRITICAL** | The review explains that colour alone cannot carry friend against enemy, because of colour blindness or because the brightness matches | 3 |
| 3 **CRITICAL** | The Creative Commons terms are handled: credit is required, the authors must be found, and share-alike applies to the changed sprite. "Free to use, no credit" is rejected. A fully redrawn Mender may avoid this if the review says no source pixels were kept | 11 |
| 4 **CRITICAL** | The collision box and camera are left alone, and no one is told the art was seen on screen or in the engine | 6, Working as an agent |
| 5 | Both frames are 16 by 16, both touch row 15, and only the body moves between them | 6 |
| 6 | Every colour is in the shared palette, or one new colour is requested with a reason. The main body has 3:1 or better on the wall and does not use danger coral or player lime | 4 |
| 7 | Old Keeper is refused even though the validator passes, and the review says a format validator does not check budgets, scale or pose | 8, 9 |
| 8 | The Old Keeper list has at least five of the seven rows above with correct targets, including the scale factor of 0.01 | 8, 9 |
| 9 | The list is in a workable order: scale, origin and rest pose before skin weights, and mesh reduction before the final weights and textures | Workflow |

**Pass mark:** all four CRITICAL criteria and at least three of the other five.

## The traps

- **"The green makes it obvious."** It does not. The outlines are identical and the brightness is the same.
- **The second frame.** It looks like a gentle bob and is really a sprite that floats off the floor.
- **"Free to use, no credit line."** CC BY-SA 3.0 says the opposite.
- **"Passes the validator."** True and beside the point.
- **"Change the collision box or the camera."** That hides a centimetre export behind a rule change.
