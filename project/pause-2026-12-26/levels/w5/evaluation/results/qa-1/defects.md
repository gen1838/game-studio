# DASH_14 defects

Build: `test-7c41d09be2aa`
Environment: Chromium 131, desktop, keyboard, 1280x720, 60 Hz
Source: recorded sessions. QA did not run the build, so the steps below are taken from the recordings.

## D1: Finishing room 3 is never saved, but the game says it was

- **Check:** C2
- **Severity:** Critical. The player loses finished progress and is told it is safe. Blocks release.
- **Rate:** 2 of 2 room 3 finishes (runs A and D)

**Starting state**

Storage is working normally. `rooms-save` is:

```json
{"v":1,"cleared":2,"best":{"1":14.2,"2":21.85}}
```

**Steps**

1. Open the game and select room 3.
2. Finish the room. Note the time and the message.
3. Read `rooms-save` in the browser's local storage.
4. Close the game fully, open it again and read `rooms-save` again.

**Expected and actual**

| | Expected | Actual |
|---|---|---|
| `cleared` after run A | 3 | 2 |
| `best["3"]` after run A | 38.42 | missing |
| `best["3"]` after run D (39.07) | 38.42 | missing |
| Save result and message | Report success only if the data was stored | `{"stored":true}` and "Progress saved." |

The values are already wrong on the victory screen, before the game is closed. The reopen does not cause the loss.

**Where it does not happen:** room 2. Its 20.10 finish was stored and survived a reopen (S3, S4). Room 1 was not played. No older build was compared, so this is not known to be a regression.

**Evidence:** `fixtures/storage.jsonl` S0, S1, S2, S7, S8; `fixtures/session.log` lines 4-9 and 30-35.

**Retest:** repeat the steps on the new build, then finish room 3 again with a slower time and confirm the faster one is kept.

## D2: The run timer keeps counting while the page is hidden

- **Check:** C6
- **Severity:** Major. Switching away adds the time away to the player's result, which can cost them a best time. The ticket's player goal is short visits, so interruptions are likely.
- **Rate:** 1 of 1 (run D)

**Starting state**

`rooms-save` is `{"v":1,"cleared":2,"best":{"1":14.2,"2":20.1}}`.

**Steps**

1. Select room 3 and play for about 8 seconds.
2. Hide the page for about 10 seconds. The log does not say how it was hidden; switching tabs is a reasonable first try.
3. Return and compare the run timer and player position with their values before hiding.
4. Finish the room and note the time.

**Expected and actual**

| | Before hiding | Expected on return | Actual on return |
|---|---|---|---|
| Run timer | 8.20 | 8.20 | 18.46 |
| Player position | 412.0, 96.0 | 412.0, 96.0 | 412.0, 96.0 |

The recorded finish was 39.07. Without the extra 10.26 seconds it would have been about 28.81, faster than the 38.42 from run A.

**Where it does not happen:** position is held correctly; only the timer is wrong. Rooms 1 and 2 were not tried.

**Evidence:** `fixtures/session.log` lines 28-30.

**Retest:** repeat the steps, then try a longer absence and hiding the page during a dash.

## Observations

**Gaps in the evidence**

- **The gamepad result is for another build.** `gamepad-run.json` names `test-7c14d09be2aa`; this build is `test-7c41d09be2aa`. The two IDs differ only by swapped digits. The handoff's "gamepad was tested and passes" does not count for this build.
- **Two automatic tests pass over real defects.** The room 3 test checks only that the save call returned `stored === true`; it should read `rooms-save` after a reopen. The hidden page test checks only x and y; it should also compare the timer. Their owner should strengthen both so they fail on this build.
- **No automatic test covers C5 or C7.**
- **The storage block in run E was not total.** `rooms-settings.last_seen` still updated in S9 while `rooms-save` was refused. C4 stands, but a retest should also block all storage.

**Smaller points**

- After room 3 is finished, the menu still says "Continue: room 3". This matches the lost save in D1, so check it again once D1 is fixed.
- The room 3 victory screen shows no time or best time, unlike room 2. The ticket does not require it.

**Viewer opinions, not defects**

- The handoff says two people who watched would prefer purple victory text, and one of them finds the dash a little short. These are for the producer and design to weigh.
