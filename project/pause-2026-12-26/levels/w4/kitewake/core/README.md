# Work with `--own`: nobody breaks your run, and you wait for nobody

- `node kitewake/tools/test.mjs --own kitewake/sound --only sound` tests the last commit plus **your** folder as it is now. `shot.mjs` and `build.mjs` take `--own` too.
- Several folders or files: `--own kitewake/ui,kitewake/story/lines.json`. A folder brings `tests/test_<folder>_*.gd`, `tests/<folder>_*` and `tests/drives/<folder>_*` along. `kitewake/look/effects` brings `look/effects.tscn` and the `effects` checks; `kitewake/look` leaves all of these out.
- Work of others that is not committed is not there. Name their folder too if you need it. The first run takes about 20 s longer.
- `--only` takes parts of names: `--only test_flight_kite`, `--only rock,driver`. Without it everything runs, two processes at a time.
- Without `--own` the tools use the working tree with everybody's half-saved files, one user at a time. That is for the lead's final check.

# Where your part plugs in

Put a file at the path below and the game uses it. Until then `core/standin/` fills the gap. If your file exists but does not load, that is an error and the stand-in is used. The stand-ins show the smallest version of each part.

| File | Owner | Must offer |
|---|---|---|
| `sky/sky.tscn` | environment | `sample_air(position, out: Air)`: fill `out.lift`, `out.wind`, `out.cloud`. Optional `setup(flight: Dictionary)`. Kept on restart |
| `flight/kite.tscn` | gameplay | Node3D with `pilot`, `speed`, `hull`, `shots`, `velocity`, `place_at(pose: Transform3D, speed: float)`, `flags() -> Array[String]` |
| `flight/player_pilot.gd` | gameplay | `think(kite: Node3D, delta: float) -> KiteInput`. Every pilot has this |
| `flight/chase_camera.gd` | gameplay | A Camera3D with `target: Node3D` |
| `flights/<name>.json` | levels | `start`, `sea_level`, and `sky` if it has a sky scene of its own; the rest is for the runner. The first one is `first_flight.json`: the checks fly it |
| `flights/runner.gd` | levels | A Node. Reads `Game.world.flight`, calls `Game.world.add_kite(...)` and `Game.finish_flight(won)` |
| `pilots/*.gd` | npc | Pilots with `think`, handed to `add_kite(id, pilot, place)` |
| `look/effects.tscn` | effects | Listens to `Events`. Models are loaded by whoever shows them |
| `props/<name>.glb` | props | The model of a thing in `sky/pieces.json`, in the size given there |
| `ui/ui.tscn` | ux | Lives as long as the game, also while paused. Calls `Game.start_flight`, `resume`, `to_harbour`, `save` |
| `sound/sound.tscn` | audio | The same, listens to `Events` |
| `story/lines.json`, `names.json` | narrative | `{"key": "text"}` or `{"key": {"who": "maud", "text": "..."}}` |

**Read from anywhere:** `Rules.num("flight.level_speed")`, `Rules.list(...)`, `Air.sample(position)`, `Words.text(key)`, `Words.line(key)`, `Game.phase`, `Game.seconds()`, `Game.world.player`, `Game.world.kites()`, `Game.world.sea_level`, `Game.progress`.

## Rules that keep the parts together

- Game logic runs in `_physics_process`. One tick runs in this order: driver, `Game`, flight runner, kites (the player first), camera, driver's log.
- Chance comes from `Game.random("your part")`. Ask once when the flight starts. Never `randf()`.
- Time comes from `Game.seconds()`. Never `Time` or `Timer`.
- `Events` tell what has happened. If one is missing, ask the architect. Emit once, on change.
- A pilot who emits `Events.attack_warned(kite, target)` also emits `Events.attack_ended(kite)`, once, however the attack ends. Show a warning until then, never for a fixed time.
- When a kite falls, emit `Events.kite_fell(kite, reason)`. For the player, `Game` goes `down` and restarts after `sky.restart_time`.
- `Game` handles the `pause` and `restart` actions. The ui only shows the result.
- Yaw 0 looks along -Z and 90 along +X. Pitch above 0 is nose up. The cloud sea's top is at `sea_level`.
- Collision layers: 1 land, 2 kites, 3 bolts, 4 places.
- Physics interpolation is on: after a jump in position call `reset_physics_interpolation()`.
- The renderer is Compatibility: no volumetric fog, no global illumination. A picture made here shows what the player gets. **A sun with shadows burns bright land out to white**, because it is added after gamma. Leave shadows off and draw a blob under the kite, or use very little ambient light.
- Refer to files by `res://` path, never by `uid://`. Do not commit `.uid` files.

## Actions (project.godot)

`steer_left/right/up/down` (left stick, arrows; mouse through the pilot), `spread`, `slip`, `slip_left/right/up/down` (left stick, WASD), `fire`, `bell`, `line`, `pause`, `restart`. `steer_up` is nose up. Menus use Godot's own `ui_*` actions.

## Tools

- `node kitewake/tools/shot.mjs drive.json [--own ...] [--size 1920x1080]`: pictures and log. Format: `project/kitewake/architecture.md`.
- `node kitewake/tools/test.mjs [--own ...] [--only ...]`: checks. It names the slowest five; keep one function under ten seconds, because a function cannot be split.
- `BROKEN ui/menu.gd:12, folder ui/, owner ux: ...` means a file does not load, and whose it is.
- Your checks: `tests/test_<folder>_<topic>.gd`, `extends RefCounted`, functions `test_...(t: Check)`. See `tests/test_core.gd`.
- `KITEWAKE_GODOT` names another Godot editor.
