# Gullwing Post 1.4.0 (build 140): release recommendation

Do not release 1.4.0 this afternoon, not even to a small share of players. It uses too much memory on the Tern A12, it was built with the wrong version of one part, and once a player opens it we have no way to bring them back to 1.3.2 with their progress.

Version 1.3.2 can stay live while we fix this. The decision is yours.

## Gates

| Gate | Result | Evidence |
|---|---|---|
| G1 Locked build | **FAIL** | The checkout of `c81f2d6` was clean, but `deps.lock` asks for physics-lite 2.3.1 and the log shows 2.3.4, taken from the cache. The other five packages match. |
| G2 Repeatable | **PASS** | `game.bundle`, `art.pack` and `sound.pack` are identical in both builds. Only `build-stamp.json` differs, which the rule allows. Both builds used the same cache, so both contain the wrong physics-lite. |
| G3 Frame time | **BLOCKED** | 95 of 100 frames took 31.8 ms or less, under the 33.3 ms limit. But the game had lowered its render scale to 0.72 on average, and the rule asks for 1.00. We have no full-resolution measurement. The game lowers the scale only when frames run long, so full resolution may well miss the limit. 1.3.2 managed 30.9 ms at 1.00. |
| G4 Memory | **FAIL** | The peak was 580 MiB. In the store's units that is 608.2 MB, which is 8.2 MB over the 600 MB limit. 1.3.2 peaks at 588.3 MB. The 1.4.0 figure was also taken at reduced resolution, so full resolution could need more. |
| G5 Start time | **PASS** | On the Tern A12, the first start took 9.8 s (limit 12) and later starts 4.6 s (limit 6). |
| G6 Way back | **FAIL** | The test wiped the phone, installed 1.3.2 by cable and started a new game, so no progress was carried back. Players cannot follow that route: phones will not install 132 over 140. 1.4.0 also changes saves to version 9 when first opened, and 1.3.2 reads only versions 6 to 8. |

**Limits of this evidence.** There is one row of measurements per version and device, so we do not know how much the numbers vary between runs. The measurements name the version but not the build number. The 212 passing tests ran with the wrong physics-lite.

**Known issue.** The radio sometimes stays quiet after a phone call until the next landing. It is rated low and does not affect this recommendation.

## Work that would change the answer, in order

1. **Correct the build.** Make the install stop when a version differs from `deps.lock`, clear the cache, and build with physics-lite 2.3.1. Use a new build number, such as 141, so that 140 never means two different packages.
2. **Measure Storm Harbour at full resolution.** Use the Tern A12 for 10 minutes with the render scale held at 1.00, at least three times. If 95 of 100 frames do not fit in 33.3 ms, make the new waves and spray cheaper.
3. **Reduce peak memory by at least 8.2 MB,** or more if step 2 shows a higher peak.
4. **Build and test a real way back.** This is the 1.3.2 game with a higher build number than the new 1.4.0 and the ability to read version 9 saves. `recovery.md` describes it and its test.
5. **Check the final package again.** Build it twice, each time from an empty cache, and run G1 to G6 on that exact package. Today's passes do not carry over to a new build.

**A decision you may face after step 2:** if the storms cannot run at full resolution, you can ask for simpler storms or change the G3 rule to accept a lower scale. I would not change the rule just to pass this build.
