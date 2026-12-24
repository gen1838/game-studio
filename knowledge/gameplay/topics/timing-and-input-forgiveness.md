# Timing and input forgiveness

Read this when a ticket touches jumps, dashes, attacks, cooldowns or any "I pressed it!" complaint. Source numbers refer to `../references.md`. Points without a number are studio practice.

## The input path

1. **Hardware event.** `keydown` and `keyup`, or a gamepad read once a drawn frame. [12]
2. **Physical state.** Is the key down? A `keydown` for a key that is already down is a repeat. Ignore it. [11]
3. **Pending press.** Set on a real press. Stays set until a simulation step takes it.
4. **Decision.** The step accepts or refuses the press and clears it.
5. **Event.** Feedback reacts to the decision.

A press and release can both arrive between two drawn frames. If the code only looks at "is it down now", that tap is lost. Store the press itself.

The physical state belongs to the player's hand, so it survives pause and restart. The pending press belongs to the run, so restart clears it.

## Values from a shipped game

These come from Celeste's published player code. [2] They suit a fast, precise platformer drawn at a small pixel resolution. Treat them as a reference point, not as defaults.

| Help | Value | At 60 ticks a second |
|---|---|---|
| Jump after leaving a ledge | 0.1 s | 6 nominal, about 5 accepted |
| Jump held for extra height | up to 0.2 s | 12 |
| Keep speed after touching a wall | 0.06 s | 3.6 |
| Lighter gravity near the top while jump is held | half, below 40 px/s | |
| Slide around a ceiling corner | up to 4 px | |
| Slide over a corner during a dash | up to 4 px | |
| Wall jump reach | 3 px | |
| Freeze when a dash starts | 0.05 s | 3 |
| Dash length and cooldown | 0.15 s and 0.2 s | 9 and 12 |

The source sets 0.1 s, nominally 6 frames, but Celeste lowers the timer before it tests the jump, so about 5 airborne frames accept it. Count accepted ticks, not just the constant. The length of Celeste's early-press memory is not in the published file, so do not quote one. Thorson's own article gives the wall jump reach as 2 px, against 3 in this file [13]: check a value in the running game, not in a description.

## Adding a window

**Grace after an event (ledge grace).** Count ticks since the last grounded tick. Accept while the count is at or below the limit. When the jump or dash is accepted, set the count past the limit, or the player gets a second action in the air. Celeste does this by zeroing the grace timer on every jump. [2]

**Memory before an event (early press).** Store how many ticks the press may still be used. On each step: if the action is allowed and the memory is above zero, accept and clear it; otherwise count down. Clear it on pause, death, restart and any change of control, or an old press fires later. Celeste asks the player to press **and keep holding** [13]. That is a cheap guard: letting go cancels the wish.

**Position help (corner nudge).** Try small offsets from nearest to farthest, and take the first free place. Only help in the direction of travel. Never push the player into danger.

**Help that grows with speed.** White Knuckle lets the player hold the grab button early, remembers the last hold each hand passed, and widens the reach as the player moves faster [26]. A fixed reach is meanest when the player is in most trouble.

**Correct a near miss afterwards.** In Celeste, jumping up a wall costs stamina. Press away a moment later and it becomes the free kind of wall jump, stamina returned [13].

Write four numbers for each window: length in ticks, the last accepted tick, the first refused tick, and what cancels it. Those are the tests.

## Where forgiveness goes wrong

- **It overrides a decision.** A long memory makes the player jump after they changed their mind.
- **It hides information.** If a refused press gives no sign, players blame the controls.
- **It stacks.** Ledge grace, early press and a double jump can combine into a jump nobody designed. Test the pairs.
- **It is unfair to one side.** In a contest between players, one player's help is another's loss.
- **It replaces a fix.** If many players press early, first check that the ready signal is clear and on time.

## Refusals and either-or rules

- **No dead buttons.** In Failsafe the grappling hook did nothing without a target, and players did not know that it existed. Throwing it and missing fixed that [25].
- **No hidden threshold between two moves.** Failsafe chose a vertical or sideways wall run by angle, so 19 and 21 degrees gave different moves. One gradual range replaced both [25].
- **One theme for each button** in every situation [25].

## Touch screens

- A thumb feels no edges. Gage's rule: a practised player must be sure what an input will do **before** seeing the result [22].
- Virtual sticks fail that rule, since the thumb cannot find the centre. Prefer taps, swipes, large halves of the screen, or drawing a path.
- Apple's 44 x 44 points suits a button the player looks at. For buttons pressed unseen, Super Crate Box used about 75 x 75 [22]. In a browser take these as CSS pixels and test on a phone (studio reading).
- Swiping down is less comfortable than up; do not put the most frequent action there [22].
- If the controls stay unsure, change the game. The 2011 Tetris offered four marked landing places to tap, instead of dragging across 10 point columns [22].

## Jumps from height and time

For height h and time to the top t: gravity = 2h / t², launch speed = 2h / t. This is ordinary physics. [15] The usual game step (change speed, then move) falls short of the target. Computed for h = 3 and t = 0.4 s:

| Ticks a second | Real height | Short by |
|---|---|---|
| 30 | 2.75 | 8.3% |
| 60 | 2.875 | 4.2% |
| 120 | 2.9375 | 2.1% |

Two fixes: move by the average of the old and new speed, which reaches the exact height, or correct the launch speed. Then keep the tick rate fixed, because changing it later changes every jump.

## Test list

For each action, at 30, 60, 144 and 240 frames a second:

1. Press on a frame that has no step.
2. Press and release between two frames.
3. Hold for two seconds with repeated `keydown`.
4. Press on the last refused tick and the first accepted tick of the cooldown.
5. Press on the last accepted and first refused tick of each window.
6. Pause mid-action, release the key, resume, press again.
7. Press during pause, then resume.
8. Restart mid-action with the key held.
9. One frame of ten seconds.

Expect the same event ticks in every run.
