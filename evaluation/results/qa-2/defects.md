# T-058 defects on build b-0412

## Product defects

One found.

### D1. Passengers keep losing patience while the game is paused

- **Requirement:** R1
- **Build:** b-0412, revision 7e1c0a4, tuning t-30
- **Environment:** phone, touch (session A). Phone model not recorded.
- **Severity: major.** Pausing costs the player passengers, and the screen hides it because the patience rings appear to stop. By the same timing, a pause of 90 seconds or more would lose everyone waiting. No crash or lost save.
- **Rate:** 1 of 1. There was one pause, with one passenger waiting (p09).

**Steps**

1. Start a shift on tuning t-30.
2. Wait for a passenger to appear. Do not pick them up.
3. After 20 seconds, open the pause menu.
4. Wait 40 seconds, then close the menu.
5. Keep playing without picking them up. Note when they leave.

These steps are taken from the log. I have not run them.

**Expected:** the passenger leaves after 90 s of play, which is 130 s after appearing. For p09 that is 260.0.

**Actual:** p09 left at 220.0, after 50 s of play. The 40 s pause was counted as waiting.

**Evidence:** `session-a.log`

```
130.0  spawn p09 kind=plain
150.0  pause open left=150.0
190.0  pause close left=150.0
220.0  p09 left
```

20 s before the pause + 40 s paused + 30 s after = 90 s.

**Where it does not happen:** the shift clock stops correctly (150.0 left at both ends of the pause). With no pause, p05 left after the right time (31.0 to 121.0 = 90.0 s).

**Not known:** whether earlier builds do this, so it is not marked as a regression.

## Not product defects

- **No golden tickets seen.** Not shown to be broken. The 14 valid passengers are too few (15% chance of seeing none).
- **A passenger waited 120 s in session B** (p04, 37.0 to 157.0). That session ran on tuning t-31, so it does not break the 90 s rule for t-30.
- **270 points for 33 sacks.** Correct, because each delivery is rounded down separately.

## Problems with the testing

1. **Session B ran on the wrong tuning.** Its launch line says t-31; the ticket's build uses t-30. The t-31 file was not supplied. B cannot answer R2 or R3, and the keyboard shift should be repeated on t-30.
2. **The golden ticket claim mixes two tunings.** The 36 passengers are 14 on t-30 and 22 on t-31.
3. **"Pause looks good" was judged from the screen.** The log shows patience still running.
4. **The gamepad was not tested in play.** It was charging. Moving a menu cursor does not show that a shift can be played.
5. **Closing the app was tested once, at an easy moment.** Nothing had changed since the save 3.6 s earlier. The second close (second launch, 40.0) logged no score or clock, and no launch followed it.
6. **The video was not supplied,** so the notes about the rings and the gamepad could not be checked.
