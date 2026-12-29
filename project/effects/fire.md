# The fire of Ladle's furnace

By `effects`, 2026-12-25. **Message:** Ilka works here. In flight 22 she puts it out herself, and you see that it is over.

Picture `fire.png`. Row 1: it burns, half a second apart. Row 2: dying, sinking, embers, out. Row 3: from the side, from 143 m, less motion twice.

**Files:** `kitewake/look/effects/fire.gd`, `fire.gdshader`. Made in code. It replaces `furnace_fire.glb`, coals included, and fits `furnace.glb`.

## Use

`var fire := FireLook.new()`, added where the furnace stands and turned the same way.

| Call | What you see | Time |
|---|---|---|
| `be(&"burning")` | High flames, glowing cracks in the coals | 3 s |
| `be(&"dying")` | Two low tongues, coals still glow | 7 s |
| `be(&"out")` | Flames go first, coals cool from orange to grey | 9 s |

A second value sets another time; 0 is at once. All fires: `get_tree().call_group(&"fires", &"be", &"dying")`.

- It breathes twice in 5 seconds, like the two lungs of the bellows. When the bellows stop, call `dying` too.
- Flames are drawn 12 times a second, as in film. With less motion they move at about a fifth of the speed.
- Orange and straw, never red.

## In a house

`FireLook.hearth()` is a small flame without coals, .5 m wide, .45 m high, one draw, not drawn beyond 70 m. It stands at the mark "fire", its +Z looks out of the hearth. It is not in the group "fires", so it burns on when the furnace goes out. Seen on a bench: PASS by eye. In the house: NOT_RUN.

## Cost

One draw, 152 triangles, nothing beyond 900 m. Frame time on a player's computer: NOT_RUN.

## Checks

| Check | Result |
|---|---|
| All states, side view, 143 m, less motion, in the furnace on a bench | PASS by eye |
| New look, without ink (29 December), picture `fire-line-painted.png`: burning at 9 and 45 m, dying; 8:00 and 21:00 | PASS by eye, private copy; embers and the furnace NOT_RUN |
| In the game, on Ladle, at evening light | NOT_RUN: the furnace is not on the island yet |
| Breath in step with the finished bellows | NOT_RUN |

## Falls short

- The stones round the mouth do not catch any of the light. In flight 22's evening they should. Needs `props` or `environment`.
