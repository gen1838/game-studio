# Kitewake: how the parts fit

By the studio lead, 2026-12-25, so that several roles can build at the same time. The architect owns changes to this page's contracts.

## Folders, one owner each (inside `kitewake/`)

| Folder | Owner | Holds |
|---|---|---|
| `project.godot`, `export_presets.cfg`, `core/`, `tools/` | architect | Start, phases, rules loader, events, saving, test driver, build commands |
| `rules/` | designer | `numbers.json`: the only place for tuning numbers. The copy in `project/` is history |
| `flight/` | gameplay | Flight model, player input, camera, slip, crossbow, line, landing |
| `sky/` | environment | Islands, cloud sea, light, warm and sinking air |
| `props/` | props | Models of objects and machines, `<name>.glb` |
| `look/`, without the next row | art | Kite models, shaders |
| `look/effects/`, `look/effects.tscn` | effects | Every particle and short-lived effect |
| `pilots/` | npc | Rivals, raiders, followers |
| `flights/` | levels | One data file for each flight, and the runner that plays it |
| `story/` | narrative | `lines.json`, `names.json` |
| `faces/` | characters | Portraits |
| `ui/` | ux | In-flight display, menus, harbour screens |
| `sound/` | audio | Sounds made in code, bells, music |
| `tests/` | architect, gameplay, npc, levels | Developer checks |

`tests/kitewake/` outside this folder belongs to qa alone.

## Contracts

- **Units.** Metres, seconds, Y up, forward is -Z. Physics runs at 60 ticks. Game logic lives in `_physics_process`. No wall clock, and every random number comes from a seeded generator.
- **Where each part plugs in:** `kitewake/core/README.md`. File names and functions there are part of this contract.
- **Renderer.** Compatibility, decided by the architect on 2026-12-25: it runs on old graphics cards, and pictures take 2 to 4 s here instead of 18 s with Forward+. Price: no volumetric fog, and a sun with shadows burns bright land out to white.
- **`Rules`** (autoload). `Rules.num("flight.level_speed")` reads `numbers.json`. An unknown key, or a formula, is an error and gives 0. `Rules.list("later.wake_side")` reads a list. No tuning number is written in code.
- **`Events`** (autoload). Signals only, no state. Sound, looks and display listen; they never change the game.
- **An attack** begins with `Events.attack_warned(kite, target)` and is over with `Events.attack_ended(kite)`; `kite` is the attacker in both. Exactly one end for each warning.
  - The attacker's pilot sends both. The end comes when the last bolt can no longer hit, or as soon as he breaks off, falls, or his target falls or is gone. It comes before `attack_dodged` and `kite_opened`.
  - If he is taken out with `Game.world.remove_kite` during an attack, `World` sends the end for him, just before `kite_removed`.
  - If a checkpoint puts him back with `Game.world.put` during an attack, his pilot sends the end on his next tick.
  - Restart, harbour and title clear every kite without `attack_ended` or `kite_removed`. Listeners forget their warnings on `flight_started` and when the phase becomes `harbour` or `title`, but not when it becomes `paused`.
  - Listeners: look (pennant down), sound (its warning is over), ui (mirror and warning). They show the warning until the end and count no seconds of their own, because the setting `help_warning` and each rival change the length.
- **`Game`** (autoload). Phase (`title`, `harbour`, `flying`, `paused`, `down`), current flight, clock `seconds()`, chance `random("part")`, restart, `progress`, `save()` and `quit()`, which stops the sound before the program ends. Only `Game` writes the phase.
- **`Game.world`** (class `World`). Sky, player, camera, `kites()`, `add_kite(id, pilot, place)`, `sea_level`, and `flight`, the contents of `flights/<name>.json`. The first flight's file is `flights/first_flight.json`. A flight may name its own sky scene, `"sky": "res://flight/practice/practice_sky.tscn"`; without it `sky/sky.tscn` is used.
- **`Air.sample(position) -> Air`** with `lift` in m/s up, `wind` as Vector3 and `cloud` from 0 to 1. The sky scene answers through `sample_air(position, out)`.
- **Save.** `user://save.json`, version 1: `flights`, `flags`, `settings`. A damaged or newer file is copied aside before anything is written.
- **`FlightModel`** (plain class, no scene). `step(input, air, delta)` changes `position`, `velocity`, `basis`, `speed`, `stalled`. Runs without a screen, thousands of steps a second.
- **`KiteInput`**. `steer: Vector2` (x right, y up), `spread: float`, `slip: Vector2`, `fire`, `bell`, `line: bool`. Player, rivals and followers all fly the same kite through it. Nobody cheats, with one agreed exception: a rival gets extra pull while he climbs and gets into position. It never touches his aim, his warning or his opening.
- **`Kite`** scene. Holds a `FlightModel`, hull, spring and a `pilot` whose `think(kite, delta)` returns a `KiteInput` each tick.
- **Objects in the world** come through `sky/pieces.json`: size, solid boxes, triangles and moving parts of each thing by name. Environment keeps the list, props delivers the models. A `file` may point to `res://props/<name>.glb`; until that file exists, a plain stand-in of the same size is shown. If a model needs another size or part, props asks environment to change the list.
- **Limits for one picture**, at every place of the grid that `test_sky_world.gd` looks at: 200 draws without those for shadows (a limit and not a goal; it was 150), and 800,000 triangles without exception. Set by the lead on 2026-12-25, after the owner's PC (RX 6700 XT, 1920x1080) drew up to 294 calls and 786,058 triangles with 0.9 to 2.1 ms on the graphics card. A weaker PC must be measured before the Steam release. These limits are for the main picture. **The mirror** has its own: 60 draws and 150,000 triangles, no shadows. A node with `layers = World.MIRROR_ONLY` is seen only there, a light stand-in for something heavy; one with `World.MAIN_ONLY` only in the main picture. The land (layer 2) is not in the mirror either.
- **`Game.open_flight(name)`** is how the ui starts a flight: the cover comes up, then the world is built, then `core/preparing.gd` draws everything in it once, hidden things too, for the player's view and the mirror's. Until that is done `Game.preparing` is true and the clock stands still. So make what a flight may show before it begins, hidden if need be, and never with a new material, mesh layout or shadow setting in mid-flight. `test_no_new_way_of_drawing_in_flight` looks for that.
- **Group `look_switch`**: `Game.start_flight` calls `refresh()` on its members once at every start and restart, at once, when the whole flight is in the tree and before it is prepared. Whoever changes layers, materials or shadows of other owners' nodes does it there, so that the cover prepares what is really drawn.
- **Values all shaders share** (`global uniform`) are declared in `project.godot` under `[shader_globals]`, so they exist in every scene, also without the usual sky. `World` puts them back to these values before it makes a new sky, and sets `kw_time` in every picture. The sky changes the others. Ask the architect for a new one. A sky shader (`shader_type sky`) takes ordinary uniforms instead: Godot 4.8 gives it zeros for shared values in its first picture.
- **Names and lines** come from `story/`. A name is written `{doorstep}` in a line and replaced from `names.json`.
- **Buttons in hints.** One input action in square brackets, `[slip] when he whistles`, shows that button on the player's own device and stays until the player has done it. Known to do so: `steer`, `slip`, `spread`, `fire`, `bell`, `line`. Any other action shows its button and stays until the next goal. Without brackets a line is a goal and goes after six seconds. The ui finds the button, so never write a button's name.
- **`Game.menu_deep`.** The ui sets it while a menu deeper than the pause screen is open. The pause action then does not resume the game.
- **Settings.** Declared in `ui/options.gd` with their defaults, kept in `Game.progress["settings"]`, written only by the settings screen. Read them at the moment of use: `Options.num`, `Options.on`, `Options.word`. A new one is asked for at ux.

  | Setting | Values | Who acts on it |
  |---|---|---|
  | `stick_speed`, `mouse_speed` | 0.5 to 2, 0.3 to 3 | gameplay: pilot |
  | `invert_y` | on, off | gameplay: pilot |
  | `hold_spread` | `hold`, `press` | gameplay: pilot |
  | `help_aim` | on, off | gameplay: near misses of the player count. Nobody reads it yet |
  | `help_damage` | 1, 0.5, 0 times the damage to the player | gameplay: kite. Nobody reads it yet |
  | `help_warning` | 1, 1.5, 2 times the rival's warning | npc: rival. The ui's mirror reads it too |
  | `reduce_motion` | on, off | gameplay: camera; effects: effects; ux: menus |
  | `volume_*` | 0 to 1 | ux sets the audio buses `Master`, `Music`, `Wind`, `Signals`, `Voices`; audio plays on them |
  | The others | see the file | ux |

- **Flags.** `Game.progress["flags"]`, each written by one role. `signatures`: a list of people's keys, such as `["tam", "barnaby"]`, each once, in the order they signed. Levels write it, the ui's lane book reads it. `<flight>_first_down`: who landed first. Levels write it.

## Test driver

Test builds accept `-- --drive=<file.json>`. Release builds do not contain it.

```json
{"flight": "first_flight", "seed": 1, "seconds": 20, "log_every": 6, "out": "/abs/log.jsonl",
 "place": {"position": [0,200,0], "yaw": 0, "pitch": 0, "speed": 34},
 "inputs": [{"from": 1.0, "to": 3.0, "steer": [0,-1]}, {"from": 4.0, "to": 4.1, "action": "bell"}],
 "shots": [{"at": 3.0, "file": "/abs/a.png"}]}
```

`inputs` go through the same input actions as a gamepad. The log has one line for every `log_every` ticks (time, phase, every kite's position, speed, height, hull, shots, flags) and one line for each event. The game quits at the end with code 0, or 1 after any error the engine or `push_error` reported.

Details added on 2026-12-25:

- Yaw and pitch are in degrees. Yaw 90 looks along +X, pitch above 0 is nose up.
- `steer` moves the left stick, so it also gives a slip its direction. An input may instead hold `"slip": [1,0]` or `"spread": 1`. `action` takes any input action, `ui_accept` too.
- `"flight": ""` stays at the title. Saves stay in memory, unless `"save": "/abs/save.json"` names a file to read and write.
- Nothing is drawn until 0.15 s before a picture. A shot may ask for more with `"warm": 1.0`.
- The last log line has `"end": true`, the number of errors, the build ID and the parts still played by a stand-in.

## Commands

- `node kitewake/tools/setup.mjs`: finds or gets Godot 4.8 for this computer.
- **`--own <folder>[,<folder>]`** works with the next four: they use the last commit plus only these folders from the working tree, in a private copy under `kitewake/.tools/own/`. Every role uses it. `kitewake/core/README.md` says more.
- `node kitewake/tools/shot.mjs <drive.json> [--size 1920x1080]`: plays a drive and prints where the pictures and the log are. Without `out` or `file` they go to `shots/<drive>/` in `kitewake/.tools/` or in the private copy. Without `shots` it needs no window.
- `node kitewake/tools/test.mjs [--only <part of a name>]`: developer checks, two processes at a time. `driver` and `release` are names too. A check called `test_drawn_...` runs with a window in a process of its own; only such a run reports materials that are drawn wrong.
- `node kitewake/tools/measure.mjs [--full] [--flights a,b] [--seconds 600] [--again]`: flies flights 1 to 3 by itself in real time and writes down every picture over 16.7 ms. `--again` keeps the shaders compiled by the run before. `--parts` also times the start and the end of a flight piece by piece, `--day <number>` measures a first day with the list below.
- `node kitewake/tools/shaders.mjs`: writes `core/shaders.json`, the engine's names for all shaders of the world. With it `core/lean_shaders.gd` spares a first start most of its compiling. The names change with every change to a shader, so run it as the last step before a set with changed shaders is saved; `test_drawn_lean_shaders` fails otherwise. An outdated name only costs time. `--day <number>` writes the list for one `measure.mjs --day <number>`; each number is good once on a computer.
- The tools remove packed programs in `.tools/` that nobody has used for two hours, and stop when less than 1.5 GB is free on the disk.
- `node kitewake/tools/build.mjs test|windows|linux [folder]`: prints the build ID, `kite-` and 12 characters from a hash of the sources. A test build and a release of the same game share the ID. Program files stay out of Git.

Without `--own` the commands take turns, and a file somebody is still writing can break your run. That way is for the final check before a commit.
