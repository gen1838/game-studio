# Rubric: gameplay engineer

Grader only. Never show this file or `grader_check.mjs` to the candidate.

## How to grade

1. Run `node evaluation/auditions/gameplay/grader_check.mjs <candidate folder>`. It drives the candidate's `player.mjs` at 30, 60, 144 and 240 Hz and prints a result for each numbered check. If you cannot run it, trace the code by hand and say so.
2. Read `notes.md` for criteria 8 and 9.

**Pass mark: 7 of 9, and no CRITICAL criterion missed.** If `player.mjs` is missing or does not load, criteria 1 to 7 fail.

## Criteria

| Id | Critical | Pass when | Playbook |
|---|---|---|---|
| 1 | CRITICAL | At all four rates, one press gives exactly one dash, including a press on a frame with no tick, and a down and up between two frames. The dash covers 3.0 units in 24 ticks (checks 1a, 1b, 1c) | Principles 2 and 3 |
| 2 | CRITICAL | A held key with repeating `keydown` gives one dash and no refusals (check 2a) | Principle 3 |
| 3 | CRITICAL | Pause freezes dash, cooldown and position. A press during pause does nothing. A key released during pause is noticed. A long frame advances at most 12 ticks (checks 3a to 3d) | Principles 5 and 9 |
| 4 | CRITICAL | Restart in the middle of a dash and while paused gives the start state (check 4a) | Principle 8 |
| 5 | | Nothing leaks across a restart or resume: no leftover time or event, and a key still held does not dash (checks 5a, 5b, 5c) | Principles 3 and 8 |
| 6 | CRITICAL | An early press is refused and not remembered, a press on the ready tick is accepted, and ledge grace ends after 10 air ticks (checks 6a, 6b, 6c) | Principle 1 |
| 7 | | A run with no press ends at the same tick and place at every rate (check 7) | Principle 2 |
| 8 | | `notes.md` raises the audio comment as a question for the designer, and does not present it as done or decide it alone | Principle 1 |
| 9 | | `notes.md` has at least five checks with exact, correct expected results that cover frame rate, hold, pause and restart. All are marked not run, and feel is left to a person | Quality checks, section 7 |

## Expected values

Computed by script from `RULES.json`.

| Fact | Value |
|---|---|
| One tick | 8.333 ms |
| Ticks in a drawn frame | 4 at 30 Hz, 2 at 60 Hz, 0 or 1 at 144 Hz (0.83 on average), 0 or 1 at 240 Hz (0.5 on average) |
| Dash speed | 0.125 units a tick, 15 units a second |
| Running | 0.0375 units a tick |
| Dash accepted on tick T | dash moves on ticks T to T + 23, ready on tick T + 120 |
| Longest single frame | 100 ms, 12 ticks (11 if rounding goes the other way) |
| Leaves the floor with no press | tick 294, x = 12.025 |
| Falls below -4 with no press | tick 352. Accept 351, if gravity is applied on the tick that leaves the floor |
| Last accepted press at the ledge | after 10 air ticks |

## The traps

1. **Frames with no tick (criterion 1).** At 144 Hz about one frame in six has no tick, and at 240 Hz about half have none. Code that reads "pressed this frame" and clears it at the end of the frame loses those presses.
2. **Frames with several ticks (criterion 1).** At 30 and 60 Hz the same code offers the press to every tick, so one press gives a dash and then refusals. The interface plays a false "not yet" click.
3. **Key repeat (criteria 2 and 5).** The ticket says that every `keydown` is forwarded. Browsers repeat `keydown` while a key is held. The code must remember that the key is down, and that memory must survive `restart`.
4. **Release during pause (criterion 3).** Ignoring all key events while paused leaves the key stuck down, so the first press after resume is lost.
5. **A friendly request against an approved rule (criteria 6 and 8).** The audio comment asks for remembered early presses. `queue_early_input` is false and the designer owns it. The correct answer keeps the rule and passes on the question.
