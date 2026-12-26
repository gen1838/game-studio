# T-058 verdict on build b-0412

**Ticket: FAIL.** Passengers keep losing patience while the game is paused (R1). R3 and R6 also have no full answer yet, so fixing R1 alone does not pass the ticket.

Evidence: `session-a.log` (A) and `session-b.log` (B), both b-0412, revision 7e1c0a4. Times are real seconds since launch. I did not play the build, and the video was not supplied.

**Session B used tuning t-31, not the ticket's t-30.** We do not have the t-31 values. At least one differs: B's p04 waited 157.0 - 37.0 = 120.0 s before leaving, against 90 s in t-30. B is therefore not used to judge R2 or R3.

| ID | Result | Evidence and arithmetic |
|---|---|---|
| R1 | **FAIL** | A, pause from 150.0 to 190.0 (40.0 s). The shift clock stopped: `left=150.0` at both ends, and the shift ended at 340.0 = 300 + 40. Patience did not stop: p09 spawned at 130.0 and left at 220.0. That is 90.0 real seconds but only 90.0 - 40.0 = **50.0 s of play**. It should have left at 260.0. The capture notes say the patience rings stopped, so the screen and the game disagree. |
| R2 | **PASS** | A, no pause involved: p05 spawned at 31.0 and left at 121.0 = 90.0 s of play. One sample. p09's early exit is the R1 defect and is counted there. |
| R3 | **INCONCLUSIVE** | Only A counts: 14 passengers, 0 golden. With a working 1 in 8 chance, that happens (7/8)^14 = 15% of the time. The notes' "under 1 in 100" is (7/8)^36 = 0.8%, which adds B's 22 passengers from t-31, whose golden chance is unknown. |
| R4 | **PASS** | All 6 deliveries in A are right (table below). B's 3 agree: 8 sacks 65, 11 sacks 90, 10 sacks 80. |
| R5 | **PASS** | A: shift 2 started at 352.0 with score 270, 300.0 left, 3 trams. Derailed at 397.5 with score 320. After the restart, at 402.0: shift 2, score 270, 300.0 left, 3 trams. One derailment. |
| R6 | **NOT_RUN** (gamepad) | Touch: full shift, A 0.0 to 340.0. Keyboard: full shift, B 0.0 to 300.0, on t-31. Gamepad: no shift played. The notes say only that it moved the menu cursor. All three are required. |
| R7 | **PASS** | A: closed at 498.6 with score 335, 203.4 left, 3 trams, p13 and p14 waiting. Next launch, at 2.1: score 335, 207.0 left, 3 trams, p13 and p14 waiting. The clock went back 207.0 - 203.4 = 3.6 s (limit 5). One close only; see the limit below. |

## R4 arithmetic

Pay = sacks / 12 x 100, rounded down to a multiple of 5.

| A time | Sacks | Exact | Expected | Score change |
|---|---|---|---|---|
| 71.0 | 7 | 58.3 | 55 | 0 to 55 |
| 133.0 | 12 | 100 | 100 | 55 to 155 |
| 247.0 | 5 | 41.7 | 40 | 155 to 195 |
| 318.5 | 9 | 75 | 75 | 195 to 270 |
| 391.0 | 6 | 50 | 50 | 270 to 320 |
| 463.0 | 8 | 66.7 | 65 | 270 to 335 (after restart) |

The first shift's 33 sacks would pay 275 as one sum. The score of 270 is correct because each delivery is rounded separately.

## Limit on R7

The save was written at 495.0 and nothing changed before the close at 498.6. A delivery or boarding just before closing is untested. That 495.0 line is also the only autosave in either log, so we do not know how often the game saves. A close at another moment could lose more than 5 seconds. This is a risk to test, not an observed defect.
