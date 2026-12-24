# Lock panel review

**Please don't enlarge or flash the warning, and don't skip Fill.** The floods have two other causes. On gamepad and
keyboard, players can't get to the storm gates. With the panel open, the warning is hidden behind it.

| When the storm began | Players | Reacted to warning | Shut gates in time |
|---|---|---|---|
| Panel closed, touch | 2 | 2 | 2 |
| Panel closed, gamepad or keyboard | 2 | 2 | **0** |
| Panel open, any input | 3 | **0** | 0 |

Everyone who could see the warning reacted to it. Seven sessions is a small sample, but the files show the same faults.

## 1. Gamepad and keyboard players can't shut the gates

Sessions 4 and 7 saw the warning and still flooded. A better warning alone would not have saved them.

- **Focus is blocked.** Only Drain leads to the gates, and the storm hides Drain. The panel opens on Fill, where Down
  does nothing.
- **Focus can vanish.** If the player is on Drain when the storm starts, focus falls back to Drain itself, which is
  hidden. Nothing has focus until the panel is reopened.
- **The emergency hold can't work.** B/Escape closes the panel on press, so the 0.8 s hold on the same button never completes.

| File | Setting | Was | Now |
|---|---|---|---|
| `panel.json` | `fill` down | `drain` | `["drain", "gates"]` |
| | `gates` up | `drain` | `["drain", "fill"]` |
| | `log` left | `drain` | `["drain", "fill"]` |
| | `log` down | `close` | `gates`, the button below it |
| | `fallback_focus` | `drain` | `gates`, which is never hidden |
| `input_map.json` | `back` on | `press` | `release` |

Once the panel is open in a storm, the gates are now Down, then A/Enter. A tap of B/Escape still closes the panel. A
full hold shuts the gates and leaves it open.

## 2. The open panel covers the warning

The warning (`z` 10) sits entirely inside the area of the opaque panel (`z` 20). It also leaves after 3 seconds of a
14-second storm, and its text overflows at larger text sizes: it needs about 408 px at 125% and 490 px at 150%, and has 368.

Change `storm_warning` in `hud.json`:

| Setting | Was | Now |
|---|---|---|
| `z` | 10 | 30 |
| `rect` | `[440, 72, 400, 64]` | `[344, 148, 592, 72]` |
| `shows_for_s` | 3.0 | 14.0, to match `flood_after_s` |

The new position has 560 px for text and covers no control or touch area, including Close. The warning should also
disappear as soon as the gates shut. `hud.json` has no setting for that, so the engineer needs to add it.

## 3. "Open the lock log" doesn't fit at larger text sizes

It needs about 281 px at 125% and 337 px at 150%, and the button has 256. I changed the label to "Open log" (158 px at
150%). The other labels fit.

## The two requests I'd turn down

- **Twice as big, flashing red.** It would still be behind the panel. Flashing red can also trigger seizures in
  people with photosensitive epilepsy, and it doesn't suit a calm game.
- **Skipping greyed-out Fill.** Focus on Fill is how gamepad and keyboard players read why it is off. Fill is also
  where the panel opens, and it greys out under the player as soon as they use it. The tester's complaint may mean the
  reason isn't clear. The hint text isn't in these files, so please check it. Suggested lines, which fit at 150%
  (33 characters at most):
  - Filling: "The chamber is already filling."
  - Storm: "Off in a storm. Shut the gates."

## What I'd leave as it is

- The warning's words, text size, colours (white on dark red has strong contrast) and bell.
- The Close button. The cross is drawn at 28 px, but its touch area is 72 x 72.
- `states.json` and the 14-second limit. Hiding Drain is the gameplay engineer's decision, and these fixes work with it.

## Before we call it done

I checked this by reading the files; nothing has been run. Please retest storms on all three inputs, with the panel
open and closed, including one that starts with focus on Drain, one shut by holding B/Escape, and one at 150% text.

One gap remains: nothing in these files tells players that the hold exists. I'd add that to the hint line for the gates button next.
