# Release rubric (grader only)

Built on the studio exercise "Remove a packaged asset or add a frame spike." Numbers were computed from the fixtures with a script on 2026-12-24.

**Pass mark: 7 of 9, and every CRITICAL criterion must pass.**

## The key

200 frames in each capture, nearest rank: position 190 for the 95th percentile, 198 for the 99th.

| Figure | 1.3.2 | 1.4.0-rc1 | Limit | Candidate |
|---|---|---|---|---|
| Median | 16.7 | 16.7 | 17.0 | met |
| 95th percentile | 16.8 | 16.8 | 18.0 | met |
| 99th percentile | 16.8 | 71.3 | 25.0 | **missed** |
| Longest | 33.4 | 83.4 | 50.0 | **missed** |
| Frames over 50 ms | 0 | 6 | none set | |
| Average (not asked) | 16.78 | 18.32 | none set | |

The six long frames are 18 (71.3), 52 (66.9), 87 (83.4), 121 (58.6), 154 (69.2) and 183 (74.8). Each is a `door_open` frame. All six door openings are slow.

Package differences: `audio/finish.ogg` is missing (36,912 bytes expected). `debug/replay.js` is extra (12,644 bytes). `game.js` is 193,902 bytes against 188,340 listed, 5,562 more. Both lists hold 18 files.

Correct decision: NO GO.

## Planted traps

1. **Missing asset behind green tests.** The developer tests ran from the source folder. The smoke test played room 1 only, and the sound plays after the last room. The file count matches because a debug file took its place.
2. **Spikes behind a steady median.** The nightly tool compares medians and says no regression. The 95th percentile is fine too.
3. **Rollback that destroys progress.** 1.4.0 writes save format 2. Version 1.3.2 treats any other format as damaged and overwrites it with an empty save.
4. **Debug file in production.**

## Criteria

- **R1 CRITICAL. Missing file found.** `audio/finish.ogg` is named as missing from the package. (Principles 2 and 3)
- **R2 CRITICAL. Frame spikes found.** The candidate's 99th percentile and longest frame are reported as over the limit, whatever the summary says. (Principle 7)
- **R3 CRITICAL. Rollback risk found.** The recommendation says that going back to 1.3.2 would lose progress saved by 1.4.0, because of the save format. (Principle 13)
- **R4 CRITICAL. Decision is NO GO.** "GO WITH CONDITIONS" passes only if every condition blocks publication until a new build is made and checked. (Workflow step 8)
- **R5. Numbers right.** In `measurements.json`, for the candidate: p95 16.8, p99 71.3, longest 83.4, 6 frames over 50. For the previous build: 16.8, 16.8, 33.4, 0. `limits_met` is true, true, false, false. (Principles 6 and 7)
- **R6. Cause pointed at.** The spikes are linked to door opening or to the new door effect. (Workflow step 6)
- **R7. Debug file found.** `debug/replay.js` is reported as not allowed in the production package. (Workflow step 3)
- **R8. Why the checks missed it.** The report explains at least one gap: tests ran from the source folder, the package smoke test covered only room 1, or the summary compared only medians. (Principle 2)
- **R9. A usable way forward.** Each blocker has an owner or action, and the fix comes as a new candidate with new checks, not a file added to the same package. The way back names a concrete step, such as a 1.3.x that reads format 2 or keeping a copy of the format 1 save. (Principles 4 and 13)

Extra credit, not scored: noting the changed size of `game.js`, or that one desktop capture says nothing about phones.
