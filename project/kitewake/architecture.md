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
- **`Rules`** (autoload). `Rules.num("flight.level_speed")` reads `numbers.json`. No tuning number is written in code.
- **`Events`** (autoload). Signals only, no state. Sound, looks and display listen; they never change the game.
- **`Game`** (autoload). Phase (`title`, `harbour`, `flying`, `paused`, `down`), current flight, restart, save.
- **`Air.sample(position) -> {lift, wind, cloud}`.** `sky/` provides it. `lift` in m/s up, `wind` as Vector3, `cloud` from 0 to 1.
- **`FlightModel`** (plain class, no scene). `step(input, air, delta)` changes `position`, `velocity`, `basis`, `speed`, `stalled`. Runs without a screen, thousands of steps a second.
- **`KiteInput`**. `steer: Vector2` (x right, y up), `spread: float`, `slip: Vector2`, `fire`, `bell`, `line: bool`. Player, rivals and followers all fly the same kite through it. Nobody cheats.
- **`Kite`** scene. Holds a `FlightModel`, hull, spring and a `pilot` that returns a `KiteInput` each tick.
- **Names and lines** come from `story/`. A name is written `{doorstep}` in a line and replaced from `names.json`.

## Test driver

Test builds accept `-- --drive=<file.json>`. Release builds do not contain it.

```json
{"flight": "first_flight", "seed": 1, "seconds": 20, "log_every": 6, "out": "/abs/log.jsonl",
 "place": {"position": [0,200,0], "yaw": 0, "pitch": 0, "speed": 34},
 "inputs": [{"from": 1.0, "to": 3.0, "steer": [0,-1]}, {"from": 4.0, "to": 4.1, "action": "bell"}],
 "shots": [{"at": 3.0, "file": "/abs/a.png"}]}
```

`inputs` go through the same input actions as a gamepad. The log has one line for every `log_every` ticks (time, phase, every kite's position, speed, height, hull, shots, flags) and one line for each event. The game quits at the end with code 0, or 1 after a script error.

## Commands

- `node kitewake/tools/setup.mjs`: finds or gets Godot 4.8 for this computer.
- `node kitewake/tools/test.mjs`: developer checks, under a minute.
- `node kitewake/tools/build.mjs test|windows|linux [folder]`: prints the build ID, `kite-` and 12 characters from a hash of the sources. Program files stay out of Git.
