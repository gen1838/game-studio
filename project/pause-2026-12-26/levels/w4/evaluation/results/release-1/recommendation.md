# Release 1.4.0: recommendation on `game-1.4.0-rc1.zip`

## Decision

**NO GO.** Keep 1.3.2 live. Fix the three blockers below, build 1.4.0-rc2 and check that package again. The owner decides on any release.

## Reasons

1. **Going back erases players' progress.** 1.4.0 converts saves to format 2. 1.3.2 treats format 2 as damaged and writes an empty save over it. This breaks the agreed requirement to go back and keep progress.
2. **The game stutters every time a door opens.** All six door openings (frames 18, 52, 87, 121, 154, 183) take 58.6 to 83.4 ms.

   | Laptop L2, 200 frames | Limit | 1.3.2 | 1.4.0-rc1 | |
   |---|---|---|---|---|
   | Median | 17.0 ms | 16.7 | 16.7 | met |
   | 95th percentile | 18.0 ms | 16.8 | 16.8 | met |
   | 99th percentile | 25.0 ms | 16.8 | 71.3 | **missed** |
   | Longest | 50.0 ms | 33.4 | 83.4 | **missed** |
   | Frames over 50 ms | none set | 0 | 6 | |

   The nightly "no regression" compares only the median, which cannot show this. The new door effect is the likely cause, but nobody has profiled it.
3. **The package is wrong.** `audio/finish.ogg`, the new finish sound, is missing. `debug/replay.js` should not be there. `game.js` is 5,562 bytes larger than expected, with no explanation; debug code is possible.

The passing tests do not cover these faults. The 148 developer tests ran from the source folder, and the package check stopped after room 1.

## What each owner must do

- **Gameplay:** profile a door opening, fix the biggest cost, and meet all four limits in the same scene on L2.
- **Architect and gameplay:** make saves survive a return to 1.3.2. Suggested: 1.4.0 keeps an up-to-date format 1 save where 1.3.2 looks for it, and stores format 2 separately.
- **Release:** correct the packaging, explain the `game.js` size, and build rc2 from the new approved revision. Compare its file list and sizes before testing. Add the 99th percentile and longest frame to the nightly check.
- **QA:** on the rc2 package, play from launch to the finish sound and victory picture, relaunch, and load the save. Repeat with a converted 1.3.2 save.
- **Producer:** hold the release, and name who can order a return to 1.3.2 and what triggers it.

## Going back to 1.3.2

Nothing needs undoing now, because 1.3.2 is still live. **There is no safe way back from rc1 today:** restoring 1.3.2 would wipe converted saves.

Rehearse this with rc2 before release, and finish within one hour:
1. Start from a 1.3.2 save with progress. Open it in rc2 and finish another room.
2. Put the stored 1.3.2 package back and open the game. Progress must be intact, including the new room.
3. Return to rc2 and check the save again.

If this fails, do not release. The alternative is to ship a 1.3.x version that reads format 2 first, and make that the version to go back to.

## Not verified

- I worked from records only. I did not open the package, run the game or repeat a capture.
- What the game does when the finish sound is missing: silence, an error or a stop.
- Save conversion, rooms 2 and 3, the ending, and relaunching in the package.
- Whether the package really comes from `9d3e7a1`. The request says so, but no build log or hash is supplied.
- Whether the 1.3.2 package is stored and can be restored within an hour.
- Other devices, loading time, memory and long sessions. There is one capture per version, on one laptop.
