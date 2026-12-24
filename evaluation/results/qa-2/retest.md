# T-058 retest plan

Run this on the new build that fixes D1. Results from b-0412 do not carry over to it, so every requirement is run again. If the fix is delayed, steps 3 and 7 can run on b-0412 for early warning.

## Setup for every step

- Write down the new build ID. Every launch line must show that build and `tuning=t-30`. If not, stop: the run does not count. Step 7 has the only exception.
- Start from a fresh profile. Keep the full log and the video.
- Judge from the log. "Seconds of play" means real seconds minus paused seconds.
- Charge the gamepad first.

## Steps, in order

### 1. R1: pause (touch)

Run A three times and B once. Do not pick up the passengers being timed.

- **A:** let a passenger wait about 20 s, pause for 40 s, then resume.
- **B:** with at least two passengers waiting, pause for 120 s, then resume.

**Pass, all of:**
- `left` is the same at pause open and pause close, within 0.1 s.
- No passenger leaves while the game is paused.
- Each timed passenger leaves after 90.0 s of play, within 0.5 s. In A that is spawn time + 90 + the logged pause length.
- The patience rings do not move during the pause or jump after it (video).

Any miss is a FAIL. Return the build before going on.

### 2. R2: patience without a pause (touch)

Ignore two passengers. Pick up a third after 80 to 88 s of waiting.

**Pass:** the first two leave 90.0 s after spawning, within 0.5 s. The third boards and never logs `left`.

### 3. R6: a full shift on each input

Play one full shift with the gamepad, then one with the keyboard, then one with touch. Relaunch between them. Use only that input from the title screen to the end of the shift, and open and close the pause menu once.

**Pass, for each input:** the launch line names that input. The log shows `shift 1 start`, at least one boarding, one delivery, one pause open and close, and `shift 1 end` with `left=0.0`. The video shows no other input being used. All three must pass.

### 4. R4: mail pay

Use the deliveries from step 3, and add more until loads of 3, 7, 10 and 12 sacks are covered.

**Pass:** every delivery adds exactly this much:

| Sacks | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Points | 5 | 15 | 25 | 30 | 40 | 50 | 55 | 65 | 75 | 80 | 90 | 100 |

### 5. R5: restart after a derailment

Derail once in shift 1 and twice in shift 2, each time after at least one delivery in that shift. Restart each time.

**Pass, all three times:** the shift number, score, trams and `left=300.0` match that shift's first start line exactly. The score is 0 for shift 1.

### 6. R7: close and reopen

In shift 2, with at least two passengers waiting, close the app fully from the app switcher and reopen it. Do this at three moments:

1. Within 1 s after a mail delivery.
2. Within 1 s after a passenger boards.
3. At least 30 s after the last delivery or boarding. Note how long it has been since the last `autosave` line.

**Pass, all three times,** comparing the `app closed` line with the `resume` line:
- Same shift, score, trams and list of waiting passengers.
- `left` at resume minus `left` at close is between 0.0 and 5.0 s.

If the close line is missing these values, that try does not count.

### 7. R3: golden tickets

This goes last because it is the longest. Count every `spawn` line in a fresh sample. Do not add the earlier 14 or 22.

Use t-30. To save time, a tuning file with faster arrivals is allowed only if a saved copy shows that nothing else differs from t-30, including `goldenTicketChance: 0.125`. Do not use t-31 unless its file shows this.

- **After 40 passengers:** if none is golden, stop. **FAIL.** A working 1 in 8 chance does this only 0.5% of the time.
- **After exactly 400 passengers:** **PASS** with 33 to 67 golden (50 expected). **FAIL** outside that range.
- **Stopped before 400 for any other reason:** INCONCLUSIVE.

A correct build fails the 400 check about 1 time in 100. A build with half the right chance would slip through about 6 times in 100. Both are estimates from the normal curve.

Session A's first shift had 10 passengers in 300 s, so 400 passengers is about 40 shifts, or 200 minutes, at that rate. Script it if possible.

## Closing the ticket

T-058 passes only when all seven requirements pass on the same new build ID.
