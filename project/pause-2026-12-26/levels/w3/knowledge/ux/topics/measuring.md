# Measuring an interface from its files

Read this when you must prove a cue, a color or a target works without seeing the screen.

## Contrast

For each color, divide each channel by 255, make it linear, then weight it:

- channel `c` up to 0.04045 becomes `c / 12.92`; above that, `((c + 0.055) / 1.055) ^ 2.4`
- luminance `L = 0.2126 R + 0.7152 G + 0.0722 B`
- ratio = `(lighter L + 0.05) / (darker L + 0.05)`

Run a script for this. Do not estimate. Results we computed as anchors:

| Pair | Ratio | Meaning |
|---|---|---|
| `#4CAF50` green and `#E57373` red | 1.07 | Same gray. Useless as two states |
| `#3FB950` green and `#D64545` red | 1.72 | Still not enough alone |
| `#8A8F98` and `#4A5058` grays | 2.51 | Visible, but under 3 |
| `#767676` on white | 4.54 | Passes for body text |
| `#777777` on white | 4.48 | Fails. Do not round |

What to compare:

1. Text against its real background, including the panel behind it and any opacity. Blend first: `result = top * a + bottom * (1 - a)` on the stored channel values, which is how browsers blend by default.
2. A state mark against what touches it.
3. **One state against the other.** The standard does not ask for this when a second cue exists. We ask, because it tells you whether grayscale still shows a change.
4. Text over the game scene against the *lightest and darkest* thing that can pass behind it. If you cannot name them, use a solid plate.

## Text size

Pixel sizes in console guidance assume a 1080p frame. They do not carry over by scaling. A 1920x1080 layout fitted to a phone held sideways, 375 px high, is multiplied by 0.35, so 26 px becomes about 9 px. Set phone text in CSS pixels, separately from the scene's scale.

Rule of thumb: body text at 16 CSS px, nothing below 12. Then check at 200% browser text size.

For speech and sound text, see `subtitles-and-captions.md`.

## Touch targets

- Take the hit area, not the drawing.
- If either side is under 24 px, draw a 24 px circle on its center. It must not touch another target, or another small target's circle.
- Two 20 px buttons with a 4 px gap have centers 24 px apart, so they just pass. With a 2 px gap the centers are 22 px apart, so they fail.
- Passing this is the floor. For anything pressed during play, use about 48 px, larger for a thumb that is not being watched.

## The channel table

Fill one row for each critical state. A row with one filled cell fails.

| State | Shape or text | Position or motion | Sound | Vibration | Smallest screen? |
|---|---|---|---|---|---|

Then strike out Sound, strike out anything that is only a color, strike out motion for players with reduced motion, and strike out anything a small screen rule hides. At least one cell must survive. This last step catches cues that exist in the stylesheet and vanish in use.

## The way back

Treat menus as a graph. From the first focus, follow every neighbor with only the four directions, confirm and back. For each input:

1. Is there a first focus?
2. Can every control be reached?
3. Can focus leave every control? A slider that uses left and right cannot have its exit on the left or right.
4. Does a back press work, or can the Back button be focused?
5. Repeat until play resumes.

Do it separately for keyboard, gamepad and touch. A screen that is fine by keyboard can still trap a gamepad.

## Truthful state

Search the interface code for `setTimeout`, `setInterval`, `Date.now`, `performance.now` and CSS animation lengths used as clocks. For each one ask: what happens if the game pauses, restarts or changes this number in the rules? If the answer is "it shows something false", read the game's value instead.

## What this cannot prove

Files show that a cue exists, is large enough and tells the truth. They do not show that anyone notices it while playing. Record that as open, and name the player test that would settle it: for example, five people, sound off, asked to act the moment the ability returns, with early and late presses counted.
