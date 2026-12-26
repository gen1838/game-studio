# Tin Knight: audio plan, build 0.4

A small browser game. One knight fights clockwork rats in a tower. The plan below is ready to be built.

- `events.json`: every event the simulation sends, with what the player sees.
- `cue_sheet.csv`: one sound for each event. `gain_db` is applied to the file. `priority` 1 is the most important. An empty `max_instances` or `cooldown_ms` means no limit.
- `mixer.json`: how the playing sounds are managed. A *voice* is one playing sound. When a sound starts and `max_voices` are already playing, `steal` decides which one is cut off.
- `trace.csv`: events recorded in a real fight on the third floor, in seconds.

Every file has its highest peak at -3 dBFS. Music is not planned for this milestone, so it is not in the count.

The guard's attack: `guard_windup` is sent when he raises his hammer. The hammer lands 0.90 s later. The player can parry in the last 0.20 s. The windup sound rises in pitch for the whole 0.90 s and stops when the hammer lands, so that players can time the parry by ear.
