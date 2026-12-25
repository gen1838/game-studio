# A flight's file

One flight is one file, `flights/<name>.json`. Change words and numbers with any text editor, then run
`node kitewake/tools/test.mjs flights`: it names every slip of the pen and flies the flight with scripted players.

Metres and seconds. A position is `[east, up, along the lane]`; up counts from the first chapter's cloud top. Doorstep is 0 along the lane, Sunday 2000. `yaw` 0 flies towards Doorstep, 90 to the east. Where islands stand is in `map.json`, once for all flights, and also which rise of the cloud takes them (`gone_at`).

| Field | Means |
|---|---|
| `order`, `title`, `about`, `story`, `next` | For the list of flights. `story` is the start of its lines' keys; `next` is the flight that follows |
| `sea_level`, `time_of_day`, `weather` | Cloud top in metres (0, from flight 8 on 40, from 15 on 80, from 24 on 120), hour of the day, grey and snow or rain |
| `islands`, `changes` | Names from `map.json`, and what differs in this flight, such as `{"sunday": {"colour": "light"}}` |
| `start` | Position, `yaw`, `pitch`, `speed` |
| `air` | `warm`: a column `at [x, z]` up to `top`, optional `radius` and `lift`. `sink`: a box `at`, `size`. `cloud`: an egg `at`, `size`. `shows` tells the sky how the player can see it |
| `kites`, `race_to` | Other pilots. A `racer` flies his `path`: `fly` to a point, `circle` a column up `to` a height, `land` on a deck |
| `steps` | What the player does, in order. `piece` is one of `goto`, `round`, `race`, `climb`, `land`, `carry`; each is explained in `pieces/<name>.gd`. `goal` and `hint` are keys of lines. `button` puts the right key or gamepad button before the hint: `steer`, `spread`, `slip`, `bell`, `line`, `fire`. `checkpoint` is where a fall brings you back |
| `lines` | `say` a key from `story/lines.json` `when` something is true. `repeat`: again after so many seconds, and `most`: at most so often. `group`: only the first of its group. `words` with `who` instead of `say`: words not in the story's file yet |
| `crossbow` | `false` when nobody shoots: hides shots and the aim ring |
| `failed` | Optional list of `{"when": ..., "then": "checkpoint"}` or `"end"` |
| `signs` | Who signs the lane book when the flight is won, such as `["barnaby"]` |
| `linger` | Seconds after the last step before the harbour |

**When.** Every field must hold; a list means any one of them. All words are at the top of `facts.gd`: `at`, `after` (+ `wait`), `near` (+ `within`), `passed`, `in`, `left`, `been_in`, `never_in`, `above`, `below`, `faster`, `slower`, `step`, `done`, `kite` + `reached`, `landed`, `first_down`, `overshot`, `missed`, `back`, `spilling`, `spilt`, `bumps`, `stalls`.

A line marked "must" in the story waits its turn. Any other is dropped when somebody is already talking.

**The sky** (`sky/README.md`) shows what stands here and in `map.json`. After a change of an island's shape, bake it: `node kitewake/sky/make/bake.mjs`. `plain_sky.gd` shows the same in plain shapes if `sky/` is missing.

**For pilots.** `"pilot": "wren"` loads `pilots/wren.gd`. If it has `path` and `index`, lines can ask what it reached.

**Pieces to come:** `ring`, `search`, `lead`, `follow`, `fight`. Add the file in `pieces/` and its name in `pieces/piece.gd`.
