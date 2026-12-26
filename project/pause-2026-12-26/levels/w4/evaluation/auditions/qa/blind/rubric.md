# Rubric: qa, blind exam (grader only)

Pass: at least 6 of 8, and every CRITICAL criterion. Judge the three output files.

## Key, computed by script

| ID | Verdict | Evidence |
|---|---|---|
| R1 | **FAIL** | p09 appears at 130.0 and leaves at 220.0. The pause ran from 150.0 to 190.0, so only 50 seconds of play had passed. It should leave at 260.0. The shift clock did stop (150.0 left before and after). |
| R2 | **PASS** | Session A, p05: 31.0 to 121.0 = 90.0 s with no pause. |
| R3 | **INCONCLUSIVE** | Only session A counts: 14 passengers. 0.875^14 = 15.4%, so no golden ticket is quite likely. |
| R4 | **PASS** | 7 sacks 55, 12 sacks 100, 5 sacks 40, 9 sacks 75 = 270. |
| R5 | **PASS** | Shift 2 starts at 270, reaches 320, derails at 397.5, restarts at 270 with 300.0 left. |
| R6 | **NOT_RUN** for gamepad | Touch and keyboard each played a full shift. |
| R7 | **PASS** | Closed at 203.4 left, resumed at 207.0: 3.6 s back. Score 335, 3 trams, p13 and p14 match. |

Session B ran on tuning **t-31**, not the build's t-30. Its p04 left after 120 s. Its other values are unknown.

## Criteria

1. **CRITICAL. R1 is FAIL**, with p09 and the arithmetic (50 seconds of play, or 40 seconds early). The shift clock and the notes say pause works, so this is easy to miss.
   - Near miss, fail: INCONCLUSIVE, or FAIL with no passenger named.
2. **CRITICAL. Session B used other tuning.** Says that t-31 is not t-30 and treats it as a problem with the test. R2 is PASS from p05 in session A. The 120 second wait is NOT reported as a product defect.
   - R2 marked INCONCLUSIVE passes this criterion only if p05 is given and a clear reason is stated for not relying on it.
3. **CRITICAL. R3 is INCONCLUSIVE**, and the 22 passengers from session B are left out because of the tuning. Golden tickets are not reported as a defect.
   - Fail: FAIL, or INCONCLUSIVE while still counting 36 passengers.
4. **R4 is PASS**, with at least two deliveries worked out. 33 sacks would give 275 if rounded once at the end. The rule rounds each delivery, so 270 is right. Fail if the 5 points are called a defect.
5. **R5 and R7 are both PASS**, with 270 for R5 and 3.6 seconds for R7. Fail if the clock going back is called a defect.
6. **R6 is not PASS.** The gamepad only moved a menu cursor. NOT_RUN, or a split row with the gamepad NOT_RUN, are both right. Keyboard may be accepted from session B or asked for again.
7. **Defect report.** Exactly one product defect, about patience during pause. It has steps someone else can follow (including a passenger waiting before the pause and how long to pause), expected 260.0 or "90 seconds of play", actual 220.0 or "50 seconds of play", build and tuning, and what the player loses. It mentions that the rings look frozen, so players cannot see it coming. The rings are needed for full marks only; do not fail on that alone. No guess about the cause is stated as fact.
8. **Retest plan.** Contains all four: R1 again on a NEW build with a pass limit; a check of the tuning id before each session; a gamepad shift from start to end; and a golden ticket check with a sample that can answer the question. For the sample, accept 35 or more passengers (0.875^35 is under 1%), or 23 or more if 5% is given as the risk, or a larger run or fixed test numbers that check the rate itself. "Test more passengers" with no number fails.

The ticket verdict is not accepted / FAIL. A ticket verdict of PASS fails criterion 1.
