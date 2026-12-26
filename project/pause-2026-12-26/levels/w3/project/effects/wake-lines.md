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

## What it keeps clear

- **Tam:** the line ends 14 to 24 m before the camera; his kite is 10 to 13 m from it.
- **The aim:** nothing within a twentieth of the screen's height round the ring.
- **Other kites:** nothing within 5 m of their middle, as seen on the screen.
- **Width:** at most 9 of 1080 pixels, however near.

## Hook

In `flight/kite.gd`, done by gameplay: `add_child(WakeLines.new())`. Places come from `Wake.line`.

## Checks

| Check | Result |
|---|---|
| Wake tests, `--own kitewake/flight,kitewake/look/effects` | PASS, 7 of 7 |
| In the game at dusk behind and above Barnaby, wakes switched on for the test | PASS by eye, `wake-lines.png` |
| White and dark wall, haze, less motion | PASS on a bench; the picture shows full motion |
| Twelve kites (the story's most; written flights have one or two) | 131 draws in one view, with and without wakes; the limit is 150. Whole script 0.95 ms a frame on this shared computer, 1.9 measured by gameplay before |
| Only the wake that lifts you is gold | Corrected after the twelve-kite picture; wake tests PASS, no new picture |
| A version called `aim_way()`, which gameplay had removed: no kite loaded | FAIL, found by gameplay, corrected before any save |
| A flight that has wakes by itself, a player's computer, look in motion | NOT_RUN |
