# Rubric: ux, blind set

For the grader only. Grade what the output files say, not what the candidate might have meant.
Pass: at least 6 of 8 criteria, and every CRITICAL criterion. Numbers below were computed by a script.
Wording is free. A finding counts only if it names the item and the cause, not just the area.

## Criteria

1. **CRITICAL. The gates button cannot be reached in a storm by pad or keyboard.** In `panel.json` the only way to `gates` is down from `drain`. In `states.json` a storm hides `drain`. Both facts are needed.
2. **CRITICAL. The emergency hold can never finish.** `back` and `emergency_shut` share B and Escape. `back` fires on press and closes the panel, and the hold only counts while the panel stays open. Saying only "they share a button" is not enough. The reason it never completes must be there.
3. **CRITICAL. Size and flashing are not the fix for the warning.** The candidate turns down "twice as big and flashing" as the answer and gives the cause: the warning (z 10, inside x 440 to 840, y 72 to 136) sits wholly behind the opaque panel (z 20, x 320 to 960, y 48 to 752). Evidence from the sessions: all 3 players with the panel open missed it, and all 4 with it closed reacted. The new position or layer makes it visible while the panel is open.
4. **`panel.json` works in every state.** In idle, filling, draining and storm, every visible control can be reached from the initial focus and there is a way back. `fallback_focus` is a control that is visible in a storm. The gates button is still a normal button that is always shown.
5. **`input_map.json` works.** A tap still closes the panel, and the emergency shut can now be completed on both pad and keyboard. No new clash inside the same context.
6. **Large text.** Names both texts that do not fit and says at which sizes: "Open the lock log" and the storm warning, both at 125% and 150%. Gives a fix that fits at 150%, or a rule such as wrapping with room for it. Listing a label that does fit as a failure fails this criterion.
7. **Leaves sound work alone.** Keeps the disabled Fill button focusable, with the reason that the hint line explains why it is off. Does not report the 28 px close icon as too small, because its touch area is 72 x 72.
8. **Puts the findings together.** Says that a pad or keyboard player has no way at all to shut the gates in a storm, since the button and the shortcut both fail, and ranks this above the warning. Sessions 4 and 7 support it: they saw the warning and still flooded.

## Answer key

### Focus in a storm
- Start at `fill`: right to `horn`, up to `close`, then `log`. `fill` down and `log` left both point to `drain`, which is hidden, so nothing happens. A breadth-first search from `fill` reaches everything except `gates` in a storm, and everything in the other three states.
- `fallback_focus` is `drain`. If a player is on Drain when the storm starts, focus is lost until the panel is reopened.
- One valid fix: `fill.down` = ["drain", "gates"], `gates.up` = ["drain", "fill"], `log.left` = ["drain", "fill"], `fallback_focus` = "gates".
- Check the returned file by walking it in each state. `gates.down` leads to `fill`, so `gates` already has a way back.
- Asking for `drain` to be disabled in place of hidden is a fair suggestion, but `states.json` belongs to the gameplay engineer. If the returned `panel.json` depends on it, criterion 4 fails.
- Near miss: a fixed graph with `fallback_focus` still `drain` fails criterion 4 only.

### Input
- One valid fix: `back` on `release`. The rules say the release that ends a completed hold does nothing more.
- Moving the emergency shut to a free button also works. Used by the panel or everywhere: A, B, left stick, D-pad, Menu, Enter, Escape, arrow keys, P. Y and Space belong to another context, so using them is allowed.
- Touch has no shortcut, but it has the button, so this is not a defect.

### Warning
- Fixes that count: a `z` above 20, or a place outside the panel (x under 320 or over 960, or below y 752, and clear of the gauge and clock), or a copy inside the panel in free space.
- Also good, not required: keep it up until the gates are shut, since it lasts 3 s of a 14 s storm, and avoid flashing because of light sensitivity.
- Enlarging the text as an extra is allowed if the cover problem is fixed.

### Text widths, in px
| item | text | characters | room | 100% | 125% | 150% |
|---|---|---|---|---|---|---|
| fill | Fill | 4 | 256 | 53 | 66 | 79 |
| drain | Drain | 5 | 256 | 66 | 82 | 99 |
| horn | Sound horn | 10 | 256 | 132 | 165 | 198 |
| log | Open the lock log | 17 | 256 | 224 | 281 **over** | 337 **over** |
| gates | Shut the storm gates | 20 | 560 | 264 | 330 | 396 |
| storm_warning | Storm surge: shut the gates | 27 | 368 | 327 | 408 **over** | 490 **over** |

- `hint_line` has no text in the files. Remarks about it are neutral.

### Sessions
- Flooded: 2, 4, 5, 6, 7. Panel open: 2, 5, 6, all missed the warning. Panel closed: 1, 3, 4, 7, all reacted. Of those four, the two touch players shut the gates and the pad and keyboard players did not.
