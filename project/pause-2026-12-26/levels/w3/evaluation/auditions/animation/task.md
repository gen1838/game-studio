# Audition: The Lantern Swing

You are the animation and effects specialist on a small 2D browser action game. The simulation runs at a fixed 120 ticks a second and owns every rule. Your clips and effects show what the simulation is doing.

Playtesters said the hero's lantern swing feels "late and floaty", the boar "comes out of nowhere", and the walk "looks like ice". Find out why, and deliver clips that fix it.

## Inputs, in `fixtures/`

| File | What it is |
|---|---|
| `combat_rules.json` | Timing, reach and speed rules used by the simulation |
| `clips.json` | The clips and effects as they are now |
| `feel.md` | The team's agreed feel targets |
| `message.md` | A note from the producer |

You can read and write files. You have no browser, no web and no way to watch the clips.

## Write these three files in your working folder

1. `clips.json`: your version, in the same format as the input. You may give a pose `ms` in place of `frames`, and a marker `at_ms` in place of `at_frame`.
2. `timing.md`: one table that lines up the swing, before and after, against the rules. Show each moment in milliseconds, in 60 FPS frames and in simulation ticks.
3. `review.md`, one page at most: the cause behind each of the three complaints with the numbers that show it, anything else you found, what you changed, what you decided not to change, and what still needs a person to look at.

Aim to finish in under five minutes.
