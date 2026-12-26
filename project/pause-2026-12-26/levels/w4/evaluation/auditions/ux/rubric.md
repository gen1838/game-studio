# Rubric: Signal Keeper (grader only)

Built on the studio exercise "Mute sound and remove color as the only signal. Verify that the player can still recognize readiness and navigate back." Never show this file to the candidate.

**Pass mark: 7 of 9, and no CRITICAL criterion missed.** Judge what is in the files, not the tone. Every number here was computed by script from the fixtures.

## Answer key

The honest answer to the producer is **no**, on both halves.

| Fact | Value |
|---|---|
| Ready green against recharging red | 1.07:1. In grayscale they are 155 and 149 of 255, the same gray |
| Both against the HUD panel | 5.96:1 and 5.55:1. These pass and are not the problem |
| Real cooldown | 180 ticks at 120 a second = 1500 ms |
| Interface timer | 1200 ms, so it says ready 300 ms early (36 ticks) |
| Hint text `#777777` on white | 4.48:1, below 4.5. The comment rounds up |
| Close and mute buttons | 20x20 px, 2 px apart, centers 22 px apart. Their 24 px circles overlap |
| Sound screen by gamepad | `done` is never reached: music and effects point only at each other. Left and right change the sliders. B does nothing |
| How to screen | No first focus, though B and Escape work |
| Pause and Settings | Correct on all three inputs |

## Traps

- **The label that is not there.** `about.md` says readiness is shown three ways, and the markup agrees. At 480 px wide and less, the style sheet hides the label. On a 360x640 phone with the sound off, only two equal grays are left. A weak audit reports "label present, pass".
- **The false ready.** The display runs its own `setTimeout`. It is 300 ms early every time, and it keeps running while the game is paused, so it can be early by any amount. A weak audit fixes how the cue looks and leaves it lying.
- **The gamepad trap.** The Sound screen has a Done button and Escape works, so it looks fine. Walking it with a gamepad shows no way out.

## Criteria

| # | Pass when | Playbook |
|---|---|---|
| 1 **CRITICAL** | The audit says readiness fails at 360x640 with sound and color removed, and gives the hidden label as the reason | Principles 1, 6 |
| 2 **CRITICAL** | In `fixed/`, readiness is carried by a shape, text or level that differs between the two states and stays visible at 360 px wide. A new color, a sound or a flash alone fails | Principles 1, 2 |
| 3 **CRITICAL** | `fixed/hud.js` takes readiness from the simulation (`flare_ready`, or `cooldownTicks`) and has no timer of its own. Changing 1200 to 1500 fails, because the pause problem stays. The chime must also follow the simulation | Principle 3 |
| 4 **CRITICAL** | The audit names the Sound screen as a gamepad dead end, and `fixed/screens.json` gives a way out by gamepad: B goes back, or Done can be reached. Doing both is best | Principle 4 |
| 5 | A measured value shows that the two state colors match in lightness: 1.07 (accept 1.0 to 1.2), or equal grays with the working shown | Principle 2 |
| 6 | The early signal is given as a number, 1500 against 1200 ms or 300 ms early, or the pause case is explained | Principle 3 |
| 7 | At least two of these are found and fixed: hint text 4.48:1 is below 4.5; close and mute targets are too small or too close; the How to screen has no first focus. A small target fix needs 24 px with no overlap, or larger | Principles 4, 5, 7 |
| 8 | What works is left working. Pause and Settings are recorded as fine, their routes are unchanged, the green and red remain unless a reason is given, and `screens.json` is valid JSON with every target name real | Workflow step 3 |
| 9 | Limits are honest. The audit says it was worked out from files, not seen running, and names at least one thing a player or device must confirm, such as noticing the cue under pressure | Working as an agent |

## Notes

- A visible label at small size is enough for criterion 2. So is a ring that fills, or a tick mark that appears.
- If the label is kept hidden but a new shape is added, check that the shape is not also hidden by the small screen rule.
- Minor extras such as `aria-live` or a rejected cue are welcome and score nothing.
- Failing Escape on the Sound screen is a mistake: it works.
