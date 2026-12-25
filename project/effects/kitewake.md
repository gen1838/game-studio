# Kitewake: effects audit

By `effects`, 2026-12-25. Read from the code; one picture seen. **Look:** *no* = before the approved anime look, *near* = flat with a dark edge.

| Effect | Tells the player | Trigger owned by | Look |
|---|---|---|---|
| Rising seeds, column | Warm air lifts you here | environment, `air_signs.gd` | **yes, waits for one line in `sky.gd`** |
| Seeds round the camera | You are in lift | effects, `Air.sample` | **yes** |
| Seeds, dust, streaks, practice | The same | gameplay, `motes.gd` | no: a third seed |
| Falling leaves | Air sinks here | environment | no |
| Leaves round the camera | You are sinking | effects | near |
| Steam | Somebody is home | environment, `vents` | **yes, second version** |
| Wake lines | Ride here for speed | gameplay, `wake_marks.gd` | **yes, waits for one line in `kite.gd`** |
| Speed lines | You are fast, over 42 m/s | effects | near |
| Slip strokes | He jumped sideways | `kite_slipped` | near |
| Bolts | Danger; red his, gold yours | `bolt_fired` | near |
| Hit: star and scraps | Cloth was hit, here | `bolt_hit` | near |
| Bell glow, true and false | A bell, that way | `bell_rung`, `bell_answered` | no: soft light |
| Great bell | Maud rings | `Effects.great_bell` | no: soft light |
| Snow, rain | Weather | environment | no |

**One meaning, three looks:** sky, camera box and practice each draw their own seed. One should serve all.

**Never called:** `AirDrift.column`; only the art viewer shows it.

**No effect answers:** `kite_fell`, `landed`, `took_off`, `cloud_entered`, `kite_opened`, `line_thrown`, `line_caught`, `gate_passed`.

**Less motion:** of my effects only the great bell and the new steam obey `reduce_motion`.

**Flashing, from the code:** the false bell dips twice in 2.2 s, the great bell swells once. Several at once: not measured.

## Ranked

1. **Steam.** Hid houses. Done, see `steam.md`.
2. **Rising seeds.** Drawn, see `seeds.md`. The rule players need most.
3. **Wake lines.** Drawn, see `wake-lines.md`. The only sign of a rule from flight 7 on.
4. **Speed lines,** less-motion version first.
5. **Line thrown and caught.**
6. **Kite falls, rival opens.** They decide a fight.
7. **Bolts and hits.** Work today; need the shared ink.
8. **Falling leaves,** then both bells.
9. **Landing dust, cloud wisps, snow, rain.**

Steam is first because the lead asked; by message, seeds rank above it.

## Shared rules

- Ink, tones and daylight come from art's `look/anime.gdshaderinc`.
- One wind: 6 m/s east, 1.5 south, as the steam had.
- Movement reads game time: same second, same picture.
- Gold and climbing belong to lift alone.

## Not known

Frame time on a player's computer. How any of it feels in motion.
