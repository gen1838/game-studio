# Kitewake: start here on the owner's PC

For the Claude Code session that runs on the owner's main PC (Z440, Windows). Written 2026-12-25 by the cloud session, which could not reach that PC.

**The owner approved `plan.md` on 2026-12-25** and wants the work done on this PC, in a `Kitewake` folder in Documents. Do step 0, then step 1. Stop at the end of step 1 so that the owner can fly.

You are the studio lead. Read `CLAUDE.md`, `plan.md`, `project/decisions.md` and `project/kitewake/brief.md` first. Until this PC starts, the cloud session writes design papers only: `project/kitewake/` and the `kitewake` files in the other `project/` folders. It does not touch code. Pull before you start, and leave those papers to the cloud session unless the owner says otherwise.

## The PC

- Ask Windows where Documents is (`[Environment]::GetFolderPath('MyDocuments')`). If it is synced by OneDrive, tell the owner that Godot's cache would sync too, and ask before going on.
- Clone `https://github.com/gen1838/game-studio` to `Documents\Kitewake`. If that folder exists and is not empty, look inside and ask. Then work from the clone, so that the studio's guard is active.
- Stay inside that folder. Do not open, change or delete anything else on the PC.
- Git and Node 22 or later are needed. If one is missing, ask before installing it.
- Get Godot 4.8 stable (standard, not .NET) and its export templates from the official releases of `godotengine/godot`. Compare the checksum. Use the portable program and keep it out of Git. No administrator rights are needed. The templates are a download of about 1.2 GB.
- Write down the processor, graphics card, driver and Windows version in `project/kitewake/architecture.md`. Every speed result needs them.

## Step 0: what has to exist

| Part | Owner | What |
|---|---|---|
| Studio tools | Lead | `studio/studio.mjs` and `studio/roster.json` know only `game/`. A ticket with `"game": "kitewake"` must use the Kitewake build, checks and folders. One Dash must work exactly as before. Run `node studio/studio.mjs sync` after changing the roster, and add tests in `tests/studio/` |
| Project | architect | `kitewake/`: Godot project, `core/`, and `tools/` with setup, build and test commands in Node that work on Windows and Linux |
| Checks | qa | `tests/kitewake/`, written from the ticket before the builder is done. Only qa writes there |
| Proof | qa | One command makes a Windows file. A planted fault makes the checks fail |

Suggested folders, one owner each: `core/` and `tools/` architect, `rules/` designer, `flight/` gameplay, `sky/` environment, `look/` art, `ui/` ux, `sound/` audio, `pilots/` npc.

Commit no program files: a Windows build is about 100 MB. Commit the manifest, pictures and results.

## Tested in the cloud, on Linux

- `godot --headless --path <project> --import`, then `--export-release <preset> <file>` makes a Windows and a Linux file. An export takes a few seconds.
- `--export-pack <preset> game.pck` takes about 4 seconds. Put the pack beside a copy of the export template that has the same name, such as `game.x86_64` with `game.pck`. It then starts by itself. `--path` and `--main-pack` are refused by the ready-made templates.
- `--fixed-fps 60` runs faster than real time. One second of flight took 0.2 s with `--headless`, and gave the same numbers as the run with a picture.
- Pictures without a graphics card: `xvfb-run`, 2.5 s with Compatibility and 9 s with Forward+ (needs the `mesa-vulkan-drivers` package).
- Arguments after `--` reach the game. A test driver could read a file of timed inputs, write a log and save pictures. Leave it out of the release build and check that it is gone.

**Not tested:** anything on Windows, a real graphics card, a gamepad, sound.

## Reporting

- After step 0, tell the owner in plain words what works and what does not.
- After step 1, give the owner one file to start, the controls in five lines, and three questions: Do you want to go on flying? What annoyed you? Did it stutter?
- Push to `main` after each ticket. Never publish, pay or contact anyone.
