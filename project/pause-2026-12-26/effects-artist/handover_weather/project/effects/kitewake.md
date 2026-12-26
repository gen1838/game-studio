# Kitewake: effects audit

By `effects`, 2026-12-26. **Look:** *no* = before the approved anime look, *near* = flat with a dark edge.

| Effect | Tells the player | Trigger owned by | Look |
|---|---|---|---|
| Rising seeds, column | Warm air lifts you here | environment, `air_signs.gd` | **yes** |
| Seeds round the camera | You are in lift | effects, `Air.sample` | **yes** |
| Seeds, dust, streaks, practice | The same | gameplay, `motes.gd` | no: a third seed |
| Falling leaves, near and far | Air sinks here | environment; effects | **yes** |
| Steam | Somebody is home | environment, `vents` | **yes** |
| Wake lines | Ride here for speed | effects, `Wake.line` | **yes** |
| Speed lines | You are fast, over 42 m/s | effects | **yes** |
| Slip strokes | He jumped sideways | `kite_slipped` | **yes** |
| Bolts, hits, open, fall, splash, dust | See `marks.md` | common events | **yes** |
| Bell, true and false | A bell, that way | `bell_rung`, `bell_answered` | **yes**, new |
| Patrol's lamp | Here you are seen | effects, `Patrol` | **yes**, new |
| Fire | Someone works here | props, houses | **yes** |
| Great bell | Maud rings | `Effects.great_bell` | **yes**, new |
| Line; glint | You threw, you hold it; Vesna looks soon | `line_*`; `mirror_glints` | **yes**, new |
| Scraps of cloud | You are in cloud, and you move | effects | **yes**, new |
| Snow, rain | Weather | environment, `set_falling` | **yes** once it calls `WeatherLook` |

**One meaning, three looks:** sky, camera box and practice each draw their own seed. One should serve all.

**Never called:** `AirDrift.column`; only the art viewer shows it.

**No effect answers:** `cloud_entered`, `gate_passed`.

**Less motion:** of my effects the great bell, line, steam, seeds, weather, wake and speed lines obey `reduce_motion`.

**Flashing, from the code:** the false bell dips twice in 2.2 s, the great bell swells once. Several at once: not measured.

## Still to do, in order

1. **Great bell** with its tower, when it stands.
2. Faint streaks from the wing tips of a far rival.
3. Seeds, steam and the gold wake in motion in a real flight.

## Shared rules

- Ink, tones and daylight come from art's `look/anime.gdshaderinc`.
- One wind: 6 m/s east, 1.5 south, as the steam had.
- Movement reads game time: same second, same picture.
- Gold and climbing belong to lift alone.

## At night

An unmarked rival has only 1.5 to 1 against the sky: `night-rivals.md`.

## Not known

Frame time on a player's computer. 
