# Wake lines

By `effects`, 2026-12-25. **Message:** ride here, close behind him, and his wake lifts you. Pale: it is there. Gold and broader: it lifts you now.

**Files:** `kitewake/look/effects/wake_lines.gd`, `wake_lines.gdshader`. All made in code for this project.

## Timing

| | Full motion | Less motion |
|---|---|---|
| Pale to gold and back | 0.14 s | same |
| Swells run back along the line | 7 m/s, one every 15 m | stand still |
| Wave, more the older the air | 0.35 m | none |
| Faded out | from 90 to 180 m from the eye | same |

## Hook for gameplay

`flight/kite.gd`, `_ready`: `add_child(WakeLines.new())` in place of the preload of `wake_marks.gd`; then that file can go. Places still come from `Wake.line`.

## Checks

| Check | Result |
|---|---|
| Wake tests with the hook | PASS, 7 of 7, private copy |
| In the game at dusk behind Barnaby, wakes switched on for the test | PASS by eye, `wake-lines.png`, top row. Taken before the pale line got broader with darker ink |
| White and dark wall, haze, less motion | PASS on a bench, bottom row, final version |
| Cost | One draw call for all kites. The mesh is built each frame, as before, with three times the pieces |
| Many kites at once, a flight that has wakes by itself, frame time, look in motion | NOT_RUN |
