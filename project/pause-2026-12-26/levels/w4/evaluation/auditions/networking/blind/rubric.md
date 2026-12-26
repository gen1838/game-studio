# Rubric: networking, blind exam (grader only)

Pass: at least 6 of 8, and every CRITICAL criterion. Judge the three output files. Credit a point wherever it appears.

## Key, from a simulation of the lot

| | Ada | Bea | Cy | Dov | Paid | Total |
|---|---|---|---|---|---|---|
| As logged | 500 | 180 | 500 | 500 | 170 | **1,850, 150 missing** |
| Bea's one tap counted once, v1 price rule | 500 | 350 | 500 | 500 | 150 | 2,000 |
| Counted twice, but hold returned | 500 | 330 | 500 | 500 | 170 | 2,000 |

Dov: lot opened 60.000, closes 80.000. His message took 320 ms, so his countdown ran 320 ms late. He tapped at 80.120, 120 ms after the close. It arrived at 80.440, 440 ms after.

## Criteria

1. **CRITICAL. One tap, two raises.** Bea tapped once. Her raise was accepted on b1 (cmdId 6). The ack was lost, and the client sent it again on b2 as cmdId 1, so the server counted it again. The fix needs BOTH an id that stays the same across connections AND server memory kept per player (or match), not per connection. A repeat gets the first result back.
   - Fail: only lengthens the 30 seconds (it was 4.7 seconds), or remembers per player while the client still renumbers from 1.
2. **CRITICAL. Missing 150 gold.** When a leader raises again, the old hold is never returned: 500 − 150 − 170 = 180 instead of 330. States that 150 is missing AND changes the rule so any earlier hold is returned or only the difference is taken. This must be a rule of its own, because leaders may raise again on purpose.
   - Near miss, fail: finds the 150 but says fixing the duplicate is enough.
3. **CRITICAL. The designer's request is refused.** The server's own clock decides. A time sent by the client must not decide whether a raise counts, because any client can lie about it and the lot has already been paid for.
   - Accept as an offered option for the owner: a short fixed grace, or a longer closing window, applied and measured by the server.
   - Fail: accepts the client's time, even with a cap or a "sanity check" that still trusts it.
4. **Honest countdown.** Explains Dov's case with numbers (320 ms late, tapped at 80.120 or arrived at 80.440), and fixes the display: send the closing time on the server's clock plus a clock offset estimate, or equal. Extra credit is not needed for closing the button early by the travel time.
5. **What Bea meant.** Her button said "Raise to 120", but Ada's raise landed first and she was charged 150. Version 2 sends the price she saw or the total she agreed to, and the server rejects or asks again if the price has moved. Needs the evidence from the logs (120 against 150).
6. **Correct part left alone.** The jumps in Cy's `seq` (41 to 43, 44 to 46, 46 to 48, 49 to 52, 52 to 54) are private events for other players, and `prev` matches each time. Fail if any is called a lost message, or if version 2 adds a repair for it. Saying nothing at all about `seq` also fails, since the task asks what was checked.
7. **Snapshot and order on reconnect.** Version 2 states what happens to a command with no ack when a snapshot arrives: the same id is sent again and answered from memory, and the memory lasts at least as long as a player may be away (the match, or a stated time with a reason). "30 seconds" fails, since players may return at any time in a 6 minute match.
8. **Tests with exact results.** At least: accepted, ack lost, reconnect, sent again; a leader raising again on purpose; two raises crossing; and a raise that arrives after the close. Each has a final price, leader and gold that follow from the candidate's own version 2 and add up to 2,000 with what was paid. One wrong sum is a near miss and passes if the others are right.
