# Kitewake: how the parts fit

By the studio lead, 2026-12-25, so that several roles can build at the same time. The architect owns changes to this page's contracts.

## Folders, one owner each (inside `kitewake/`)

| Folder | Owner | Holds |
|---|---|---|
| `project.godot`, `export_presets.cfg`, `core/`, `tools/` | architect | Start, phases, rules loader, events, saving, test driver, build commands |
| `rules/` | designer | `numbers.json`: the only place for tuning numbers. The copy in `project/` is history |
| `flight/` | gameplay | Flight model, player input, camera, slip, crossbow, line, landing |
| `sky/` | environment | Islands, cloud sea, light, warm and sinking air |
| `look/` | art | Kite models, effects, shaders |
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
- **`Game`** (autoload). Phase (`title`, `harbour`, `flying`, `paused`, `down`), current flight, clock `seconds()`, chance `random("part")`, restart, `progress` and `save()`. Only `Game` writes the phase.
- **`Game.world`** (class `World`). Sky, player, camera, `kites()`, `add_kite(id, pilot, place)`, `sea_level`, and `flight`, the contents of `flights/<name>.json`. The first flight's file is `flights/first_flight.json`.
- **`Air.sample(position) -> Air`** with `lift` in m/s up, `wind` as Vector3 and `cloud` from 0 to 1. The sky scene answers through `sample_air(position, out)`.
- **Save.** `user://save.json`, version 1: `flights`, `flags`, `settings`. A damaged or newer file is copied aside before anything is written.
- **`FlightModel`** (plain class, no scene). `step(input, air, delta)` changes `position`, `velocity`, `basis`, `speed`, `stalled`. Runs without a screen, thousands of steps a second.
- **`KiteInput`**. `steer: Vector2` (x right, y up), `spread: float`, `slip: Vector2`, `fire`, `bell`, `line: bool`. Player, rivals and followers all fly the same kite through it. Nobody cheats, with one agreed exception: a rival gets extra pull while he climbs and gets into position. It never touches his aim, his warning or his opening.
- **`Kite`** scene. Holds a `FlightModel`, hull, spring and a `pilot` whose `think(kite, delta)` returns a `KiteInput` each tick.
- **Names and lines** come from `story/`. A name is written `{doorstep}` in a line and replaced from `names.json`.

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
- `node kitewake/tools/shot.mjs <drive.json> [--size 1920x1080]`: plays a drive and prints where the pictures and the log are. Without `out` or `file` they go to `kitewake/.tools/shots/<drive>/`. Without `shots` it needs no window.
- `node kitewake/tools/test.mjs [part of a name]`: developer checks, under a minute. With a name only the matching `tests/test_*.gd`.
- `node kitewake/tools/build.mjs test|windows|linux [folder]`: prints the build ID, `kite-` and 12 characters from a hash of the sources. A test build and a release of the same game share the ID. Program files stay out of Git.

The commands take turns: a second one waits for the first. Each build is made from a copy of the sources, so a file somebody is still writing can break your run. Run it again before you look for a fault.
