# Rubric: animation, blind set

For the grader only. Grade what the output files say, not what the candidate might have meant.
Pass: at least 6 of 8 criteria, and every CRITICAL criterion. Numbers below were computed by a script.
Wording is free. A finding counts only if it names the item and the cause, not just the area.

## Criteria

1. **CRITICAL. The jump is late because of the crouch, not the speed.** The candidate turns down 1.5x and gives the cause: the code lifts the horse at the press, while the clip crouches for 9 frames (0.30 s) first. The returned `locomotion.json` starts the jump at frame 7, 8 or 9 with a play rate of 1.0.
2. **CRITICAL. The gallop slides.** Its natural speed is 5.6 m in 14/30 s = 12.0 m/s, and the game moves at 10.5. The play rate must be 0.875 on the cob, and is 1.0.
3. **CRITICAL. The pony slides in every gait.** Its stride is 0.8 of the cob's while the speed is the same, so each rate must be 1.25 times the cob's. Both `riding.json` and the clip or locomotion data are needed. The report says all four gaits are affected, not only one.
4. **The trot fires twice at the loop.** Events at frames 0 and 20 are the same landing, so each loop gives 3 sounds and puffs for 2 beats. The fix removes one of them.
5. **The race dust deletes the finish marker.** 8 riders make about 1152 live dust particles (1008 at the corrected gallop rate), over the 400 limit. The oldest go first, and the marker is the oldest. The report says the marker vanishes, not only that the limit is passed.
6. **The dust fix fits without raising the limit.** In the returned `effects.json`, dust for 8 galloping riders plus the 20 marker particles is 400 or less, or the marker has its own pool and the two pools together are 400 or less. `max_live_particles` is still 400 in total.
7. **`locomotion.json` is right.** Rates for both mounts are within 3% of the table, for all four gaits.
8. **Leaves sound work alone.** Does not report as faults: the trot rate of 1.25 on the cob; three hoof events in the canter; the gallop's gap with no hoof events after frame 8. One wrong flag fails this criterion.

## Answer key

### Play rates
| gait | natural speed on the cob, m/s | game speed | cob | fell pony | today |
|---|---|---|---|---|---|
| walk | 1.50 | 1.5 | 1 | 1.25 | 1.0 |
| trot | 3.60 | 4.5 | 1.25 | 1.5625 | 1.25 |
| canter | 7.00 | 7.0 | 1 | 1.25 | 1.0 |
| gallop | 12.00 | 10.5 | 0.875 | 1.0938 | 1.0 |

- Today the pony travels 25% further than its hooves in walk, trot and canter, and 9.4% further in the gallop. The cob's gallop hooves run about 14% faster than the ground.
- Near miss, fails 3: "the pony may need its own rates" with no numbers and no cause.
- Offering a lower speed for the pony is a rules change. It is fine as a question, but the returned file must work with the rules as they are.

### Jump
| | takeoff pose | landing pose | game lands |
|---|---|---|---|
| today | 0.30 s | 1.10 s | 0.80 s |
| 1.5x | 0.20 s | 0.73 s | 0.80 s |
| start at frame 9, rate 1.0 | 0.00 s | 0.80 s | 0.80 s |

- The airborne part is 24 frames, 0.80 s, and already matches the time in the air. 1.5x shrinks it to 0.53 s and still leaves takeoff 0.20 s late.
- Starting at 7 or 8 with the short blend is a fair choice. Starting at 0 with a faster crouch and normal speed afterwards needs a tool the file does not have, so it fails.
- Delaying the lift in code for the crouch makes the button feel later. It fails criterion 1 if it is the main fix.
- The approach has no warning, because the player may jump at any time. A crouch before the press is not possible.

### Trot events
- Remove frame 20 or frame 0 in `clips.json`. The other looping clips have no event on their last frame.

### Dust
- Hoof events per rider: 4 in 14/30 s = 8.57 a second at rate 1.0, or 7.50 at 0.875.
- Live dust: 8 x events x 14 x 1.2 = 1152 or 1008.
- The pool is full about 0.4 s after the riders reach a gallop, and the marker starts to go then.
- For criterion 6, particles x life must be at most 6.33 at the corrected rate, for all 8 riders. Example: 8 particles x 0.6 s gives 288, plus 20 is 308. If the gallop rate was left at 1.0, use 5.54.
- Limits by rider or distance also count if the sum is shown. A change that only protects the marker, with dust still refilling its own part of 400, also passes.
- Raising 400 fails criterion 6. It is the limit of the slowest phone.

### Things that look wrong and are not
- Trot at 1.25: 3.6 m/s x 1.25 = 4.5 m/s. No slide on the cob.
- A canter has three beats, because one diagonal pair lands together. A trot has two, a walk and a gallop four.
- A gallop has a moment with all hooves off the ground, so no events after frame 8 is right.
