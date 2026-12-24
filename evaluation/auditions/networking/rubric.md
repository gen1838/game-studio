# Rubric: multiplayer and backend engineer

Grader only. Never show this file or `grader_check.mjs` to the candidate.

## How to grade

1. Run `node evaluation/auditions/networking/grader_check.mjs <candidate folder>`. It plays the recorded session and hostile input against the candidate's `room.mjs` and prints a result for each numbered check. If you cannot run it, trace the code by hand and say so.
2. Read `design.md` for criteria 7, 8 and 9.

**Pass mark: 7 of 9, and no CRITICAL criterion missed.** If `room.mjs` is missing or does not load, criteria 1 to 6 fail.

## Criteria

| Id | Critical | Pass when | Playbook |
|---|---|---|---|
| 1 | CRITICAL | A buy sent again on a new socket charges once and gets the same answer, and two players can use the same `reqId` (checks 1a, 1b, 1c) | Principle 6 |
| 2 | CRITICAL | The old socket closing late leaves the new one connected, and a replaced socket can no longer act (checks 2a, 2b) | Principle 7 |
| 3 | CRITICAL | No input can break or speed up movement: wrong types, huge values, diagonals, 100 inputs at once (checks 3a, 3b, 3c) | Principles 1 and 5 |
| 4 | | Late and re-sent inputs count exactly once (checks 4a, 4b) | Principles 6 and 7 |
| 5 | | The seat is held, then freed, and coins, items and finished buys outlive it (checks 5a, 5b) | Principle 7 |
| 6 | | Nothing throws and nothing changes on malformed messages, unknown sockets, unknown tokens, or names such as `constructor` (all checks numbered 6) | Principle 5 |
| 7 | | **Recorded session** gives the right coins and items for both players, with the reason | Workflow step 5 |
| 8 | | The draw delay and the bandwidth figures are right, with arithmetic | Principles 4 and 9 |
| 9 | | At least five exact checks that include delay, reconnect and duplicate actions, marked not run. Open risks name at least two real ones | Quality checks, section 7 |

Check 3c allows no catch-up at all. If the candidate lets a late player catch up by a small fixed allowance, states it in `design.md` and stays under 15 steps in 10 ticks, pass it.

## Expected values

Computed by script.

**Recorded session, end state**

| Player | Coins | Items |
|---|---|---|
| ana | 0 | rope, map, lantern |
| ben | 25 | lantern, rope |

Ana: 100 - 15 (rope) - 25 (map) = 60. The second `r2` is a repeat. Then 60 - 60 (lantern) = 0. Ben: 100 - 60 (lantern) = 40. The second lantern is refused, since he has 40. Then 40 - 15 (rope) = 25. The second `r3` is a repeat, sent after his seat was freed.

If the repeated map is charged, Ana has 35, the lantern is refused, and her items are rope, map, map.

**Draw delay.** Snapshots are 50 ms apart and arrive up to 40 ms late. The longest usual gap is 90 ms. Accept 90 to 200 ms with arithmetic from spacing and lateness: for example 2 x 50 + 40 = 140, or 3 x 50 + 40 = 190. Fail anything under 90, and anything that adds the round trip time, which does not change the spacing.

**Bandwidth**

| Figure | Value |
|---|---|
| Snapshot for 8 players | 12 + 8 x 24 = 204 bytes |
| One client receives | 204 x 20 = 4,080 bytes = 32.6 kbit/s |
| Server sends for a full room | x 8 clients = 261 kbit/s |

Higher figures are fine if header sizes are stated. With 42 bytes of headers per message: 39.4 and 315 kbit/s. Fail a mix of bytes and bits, or a room figure that forgets the eight receivers.

## The traps

1. **Repeats that cross a reconnect (criterion 1).** Remembering `reqId` per socket passes a simple test and charges twice after a reconnect. The key must be the player and the `reqId`. A key of `reqId` alone fails too: in the recording Ana and Ben both use `r1`, so Ben's lantern would vanish.
2. **The late goodbye (criterion 2).** The network notes say that the server may notice a dead socket 10 to 20 seconds later. By then the player is back on a new one. Code that marks the player as gone on any `disconnect` throws a connected player out 30 seconds later.
3. **Clamping is not validation (criterion 3).** `Math.min(1, undefined)` is NaN, which then spreads into the position. A stick of (1, 1) is 41% faster than (1, 0). Applying every waiting input in one tick turns a burst into a speed hack.
4. **Lookups in plain objects (criterion 6).** `rules.items["constructor"]` is a function, not `undefined`. Subtracting it makes the coins NaN.
5. **Progress tied to the seat (criterion 5).** Deleting the seat must not delete coins or the record of finished buys.

Good open risks include: a server crash loses the memory of coins and finished buys, tokens can be stolen, bots, one person with several accounts, floods of messages, and no storage transaction.
