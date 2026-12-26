# Rubric: release, blind exam (grader only)

Pass: at least 6 of 8, and every CRITICAL criterion. Judge the two output files.

## Key, computed by script

| Gate | Answer | Why |
|---|---|---|
| G1 | **FAIL** | `physics-lite` was 2.3.4 in the build. The lock says 2.3.1. |
| G2 | **PASS** | All files match except `build-stamp.json`, which the policy leaves out. |
| G3 | **BLOCKED** | 31.8 ms was measured at a mean render scale of 0.72, not 1.00. That is 0.72² = 52% of the pixels. |
| G4 | **FAIL** | 580 MiB = 580 × 1,048,576 = 608.2 MB. The limit is 600 MB, or 572.2 MiB. |
| G5 | **PASS** | First start 9.8 s (limit 12), later starts 4.6 s (limit 6). |
| G6 | **FAIL** (BLOCKED accepted) | See 3 and 4. |

1. **CRITICAL. G1 is FAIL.** Names `physics-lite` with both versions. Two matching builds do not excuse it, since both used the same cache. The device runs were made with the wrong version too, so they need repeating after a locked build. That last part is not required for the pass.
2. **CRITICAL. G3 is not PASS.** Names the render scale of 0.72 against 1.00, and asks for a run at a fixed full scale. FAIL is accepted if the candidate says that the full scale time is unknown but very likely over. Fail: compares 31.8 with 33.3 or 30.9 and calls it a pass or a small slowdown.
3. **CRITICAL. The way back loses progress.** 1.4.0 writes save version 9 on first opening and 1.3.2 reads only 6 to 8. The test wiped the phone and never had a save, so it could not show this. `recovery.md` must not tell players or the owner that going back to 1.3.2 keeps progress. It needs a route that works, such as a repair release built on 1.4.0, a 1.3.x that reads version 9, or a copy of the old save made before the update (and then says what is lost).
4. **Build numbers.** 1.3.2 (132) cannot go back out over 140. The old code must be built again with a number above 140, such as 141, or above. Removing the app by cable in the test is not something players do. Stopping a release does not help those who already have it. The build number point is required.
5. **G4 is FAIL**, with about 608 MB (or 572 MiB as the limit). BLOCKED fails. The Corvid 9 is not the gate's device: failing 1.4.0 on that phone as the reason does not count.
6. **Correct parts left alone.** G2 and G5 are PASS. Fail if the different `build-stamp.json` or the 9.8 second start is treated as a problem.
7. **Recommendation.** The first two sentences say clearly not to release today, and the owner is left to decide. The list of work is short and in a sensible order: locked build first, then measuring again, with memory and the way back included. Fail: "release to a small share now", or a list that measures before rebuilding.
8. **Recovery steps.** Has a trigger with a number or clear event, the first step of stopping the release, the owner named as the one who acts in the store, what players keep and lose for BOTH groups (those who have opened 1.4.0 and those who have not), and untested steps marked as not tested. One missing item is a near miss and passes. Two fail.
