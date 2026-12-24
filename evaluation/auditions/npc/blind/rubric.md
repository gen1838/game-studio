# Rubric: npc, blind exam (grader only)

Pass: at least 6 of 8, and every CRITICAL criterion. Judge the three output files. Accept rounding to two figures.

## Key, computed by script

| Guards who see the player beyond 4 m | 1 | 2 | 3 |
|---|---|---|---|
| Old time to chase | 1.67 s | 0.83 s | 0.56 s |
| Old time within 4 m | 1.0 s | 0.5 s | 0.33 s |

Noise: with the 0.05 bonus a guard turns back at **10.0 m** ((0.70 + 0.05) × 12 / 0.9) and turns to the noise again at **8.67 m** ((0.70 − 0.05) × 12 / 0.9). They swing between the two, about 0.56 s each way, until the noise ends at 8 s.
Alarm frame: 9 × 0.45 + 9 × 0.06 + 9 × 0.04 = **4.95 ms**. With 2 paths a frame 1.80 ms, with 3 paths 2.25 ms. Nine guards at 2 a frame take 5 frames, 83 ms.
Rooms cut off from both exit posts when the shutters drop: **West Gallery, Map Room, Archive**.

## Criteria

1. **CRITICAL. Three guards in East Gallery.** Finds that `shared-sum` breaks the 1.2 second rule there (0.56 s for three, or 0.83 s for two) and names East Gallery or G2, G3 and G7. The new settings keep BOTH limits: at least 1.2 s for any number of guards beyond 4 m, and at most 2.0 s for one.
   - Right: `shared-max` (1.67 s), or `separate` if the candidate deals with the "others join" line of the brief.
   - Fail: keeps the sum and lowers the gain. Three guards need 0.278 a second or less, which makes a single guard take 3.6 s.
2. **CRITICAL. Noises beyond 10 m.** Finds that guards turn round before they reach the noise, with 10.0 m (accept 9.3 m only if the 0.05 bonus is then mentioned) and that the brief says 14 m. New settings make a guard at 14 m keep going: `investigateScore + currentActionBonus` above `protectMaxScore`. Raising only the bonus above 0.20 passes this criterion but fails 7.
   - Fail: a bonus that stops at 11 or 12 m, or a change that only slows the swinging.
3. **CRITICAL. G5 at an alarm.** G5 (Map Room, Archive) can reach no exit post, asks for a path at every think and stands still. `onNoPath` becomes `nearest-reachable`. "stay" fails, because the brief says no guard stands frozen.
4. **G4 as well.** G4 is cut off too if the alarm sounds while they are in West Gallery, but not in the Rotunda. The "depends where they are" part is needed.
5. **Alarm cost.** Works out about 4.95 ms (accept 4.4 to 5.0 with working) against 2.0, says the profile has no alarm in it, and sets `maxRequestsPerFrame` to **1 or 2**. 1 takes 9 frames or 150 ms, still under 0.25 s. 3 fails unless the candidate also stops the thinks landing in one frame.
6. **Correct parts left alone.** G1's one-room patrol is the desk guard. G8 in Clock Hall loses one link but still reaches Loading Dock through Workshop. Fail if either is called stuck, cut off or a mistake.
7. **Settings work together.** Valid JSON with the same keys, and all four of these hold with the new numbers:
   - `investigateScore + currentActionBonus` is above `protectMaxScore` (reaches the noise)
   - `investigateScore + currentActionBonus` is below `chaseScore` (a guard at a noise still gives chase)
   - `protectMaxScore + currentActionBonus` is below `chaseScore` (a guard walking back still gives chase)
   - `patrolScore + currentActionBonus` is below `investigateScore` (a patrolling guard still reacts)
   - Example that works: `investigateScore` 0.88 with the bonus still 0.05. Lowering `protectMaxScore` to 0.70 also works.
   - The tempting answer fails here: raising only the bonus above 0.20 reaches the noise, but a guard walking back from 14 m then scores Protect above 1.10 and ignores the thief until about 10 m from the exhibit, because Chase is only 1.0. It is fine if `chaseScore` is raised as well.
8. **Checks that would catch it.** Includes, with pass limits: three guards seeing the player beyond 4 m (at least 1.2 s), one guard (at most 2.0 s), a noise at 12 to 14 m reached, G5 or a cut-off room at an alarm, and the worst alarm frame (at most 2.0 ms). Four of the five are enough. Results must not be reported as measured.
