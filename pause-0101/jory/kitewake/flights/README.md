# A flight's file

One flight is one file, `flights/<name>.json`. Change words and numbers with any text editor, then run
`node kitewake/tools/test.mjs flights`: it names every slip of the pen and flies the flight with scripted players.

Metres and seconds. A position is `[east, up, along the lane]`; up counts from the first chapter's cloud top. Doorstep is 0 along the lane, Sunday 2000. `yaw` 0 flies towards Doorstep, 90 to the east. Where islands stand is in `map.json`, once for all flights, and also which rise of the cloud takes them (`gone_at`).

| Field | Means |
|---|---|
| `order`, `title`, `about`, `story`, `next` | For the list of flights. `story` is the start of its lines' keys; `next` is the flight that follows |
| `sea_level`, `time_of_day`, `weather` | Cloud top in metres (0, from flight 8 on 40, from 15 on 80, from 24 on 120), hour of the day, grey and snow or rain |
| `islands`, `changes` | Names from `map.json`, and what differs in this flight, such as `{"sunday": {"colour": "light"}}` |
| `changes_if` | The same, but only after an answer from an earlier flight: `[{"island": "sunday", "flag": {"bell_at": "sunday"}, "change": {"state": "alive"}}]` |
| `start` | Position, `yaw`, `pitch`, `speed` |
| `air` | `warm`: a column `at [x, z]` up to `top`, optional `radius` and `lift`. `sink`: a box `at`, `size`. `cloud`: an egg `at`, `size`, with an optional `hole` of the same form, clear inside. `puff`: a warm column that blows every few seconds, optional `first` and `every`. `shows` says how the player can see it. `after` and `until` name the step with which it begins or ends |
| `kites`, `race_to` | Other pilots. A `racer` flies his `path`: `fly` to a point, `circle` a column up `to` a height, `land` on a deck. `from` names the step with which he joins; that step needs a checkpoint. `target` names the kite he shoots at, else the player. `"introduces_himself": false`: his first volley does not go wide |
| `race_from` | `{"within": 2700, "below": 300, "step": "dive"}`: whoever comes so near to `race_to`, not higher than that, has left the lesson, and the race begins. No flight may wait for a lesson that somebody skips |
| `steps` | What the player does, in order. `piece` is one of `goto`, `round`, `race`, `climb`, `land`, `carry`, `fight`, `until`, `ring`, `search`, `lead`, `hook`, `post`; each is explained in `pieces/<name>.gd`. `goal` and `hint` are keys of lines. `button` puts the right key or gamepad button before the hint: `steer`, `spread`, `slip`, `bell`, `line`, `fire`. `hint_when`: a condition for the hint, else it follows the goal. `time_of_day`: the sun moves to this hour. `checkpoint` is where a fall brings you back; its `kites` say where the others begin again. `others`: what other kites do from this step on, a new `path`, another `pilot`, or `{"leaves": true}`. `music`: a piece from `sound/mix.json`, `""` for silence, `"auto"` to give the choice back. `rings`: a bell that rings once by itself. `beat`: `{"kettle": 8}`, from this step on that `puff` blows every 8 seconds |
| `lines` | `say` a key from `story/lines.json` `when` something is true. `button`: shows this key or gamepad button beside it. `repeat`: again after so many seconds, and `most`: at most so often. `group`: only the first of its group. `words` with `who` instead of `say`: words not in the story's file yet |
| `load` | What hangs on the line from the start, `{"id": "bell", "weight": "heavy"}`: shown from `props/<id>.glb`, `scale`d, at `hang` metres right, up and back of the kite. The weight waits for the kite |
| `crossbow` | `false` when nobody shoots: hides shots and the aim ring |
| `failed` | Optional list of `{"when": ..., "then": "checkpoint"}` or `"end"` |
| `signs` | Who signs the lane book when the flight is won, such as `["barnaby"]` |
| `harbour` | The island whose harbour follows, if the last step does not land on one |
| `bells` | Bells that answer the player: `id`, `place`, and `false` for one that lies. Explained in `bells.gd` |
| `linger` | Seconds after the last step before the harbour |

**Fights.** A rival's fields are in `pilots/README.md`. A fight in two halves is two `fight` steps, the first `until` 0.5 of his hull.

**When.** Every field must hold; a list means any one of them. All words are explained at the top of `facts.gd`.

A line marked "must" in the story waits its turn. Any other is dropped when somebody is already talking. One with `"cuts": true` in the story takes the word at once, and whoever talked or waited is silent.

**The sky** (`sky/README.md`) shows what stands here and in `map.json`. After a change of an island's shape, bake it: `node kitewake/sky/make/bake.mjs`. `plain_sky.gd` shows the same in plain shapes if `sky/` is missing.

**For pilots.** `"pilot": "wren"` loads `pilots/wren.gd`. If it has `path` and `index`, lines can ask what it reached.

**Unfinished flights** stand in `unfinished/`: the checks of finished flights and the list of flights do not see them. `Game.start_flight("unfinished/name", 1)` starts one. The folder exists only while there is one.

**How long it took:** each finished flight adds `{"flight", "seconds", "falls"}` to `flags.flown` in the save file, the last ten. Seconds in the air, falls and repeats included, pauses not.

**Pieces to come:** `follow`. Add the file in `pieces/` and its name in `pieces/piece.gd`.

**To try one step:** `Game.world.runner.skip_to("name")` begins at a step with a checkpoint. The checks do this with `from_step`.

**Climbs.** A `climb` with a `place` is done inside that column at the line or higher, however he got there. `"seeds": 160` hangs golden seeds from the line to the column's top while the step lasts. Whoever is high enough elsewhere sees the arrow, but nobody says "wrong way".
