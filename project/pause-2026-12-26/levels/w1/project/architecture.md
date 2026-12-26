# Architecture

```
game/rules/          Numbers and event names. The designer and architect own them.
game/src/player/     Movement and the dash. Owns the cooldown.
game/src/world/      Simulation state and the fixed 120 tick clock.
game/src/shell/      Start-up, input, saving, test hook.
game/src/art/        Canvas drawing. Reads state, never changes it.
game/src/ui/         Menus and the readiness icon. Keeps no timer.
game/src/audio/      Synthesised cues, played from events.
game/build.mjs       Joins everything into one HTML file.
```

- The simulation is the only source of truth. Art, interface and audio read `DASH_EVENTS`.
- Test builds include `game/src/shell/testhook.js`. Production builds leave it out, and packaging fails if any trace remains.
- Saves are `{ v: 1, cleared, best }` in browser storage. Version 0, a bare number, still loads. Unreadable data is copied to `one-dash-save-unreadable`.
- Frame budget: 16.67 ms for 60 FPS.
