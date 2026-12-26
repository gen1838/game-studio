# Lock panel review

**Please don't make the warning bigger or flash it. Players flood for two other reasons: on gamepad and keyboard the storm gates can't be shut, and an open panel covers the warning.** Both have small fixes. The panel needs a retest before we call it done.

| Panel when the storm began | Sessions | Reacted | Shut in time |
|---|---|---|---|
| Closed, touch | 1, 3 | 2 of 2 | 2 of 2 |
| Closed, gamepad or keyboard | 4, 7 | 2 of 2 | 0 of 2 |
| Open, any input | 2, 5, 6 | 0 of 3 | 0 of 3 |

Everyone who could see the warning reacted to it. This is a small test, but the files explain every row.

## 1. Gamepad and keyboard can't shut the gates in a storm

Both routes fail:

- **Moving to the button.** The storm hides Drain, and Drain is the only control that leads to the gates button. The panel opens on Fill, where pressing down does nothing. If focus was on Drain when the storm began, it is lost completely, because the fallback is Drain too.
- **Holding B or Escape.** Pressing the button closes the panel at once, so the 0.8 second hold can never finish.

**Change in `panel.json`:**

- Fill, down: Drain, or the gates if Drain is hidden.
- Gates, up, and Log, left: Drain, or Fill if Drain is hidden.
- Log, down: the gates, which sit directly below it. It used to jump up to Close, which is still reached from Fill and Sound horn.
- `fallback_focus`: `gates`.

**Change in `input_map.json`:** `back` now acts on `release`. A tap still closes the panel, and a full hold shuts the gates.

In a storm the gates are now one press down from Fill, and at most two moves from any control.

## 2. The open panel hides the warning

The warning is on layer 10, entirely behind the opaque panel on layer 20. At twice the size its text would still be behind the panel. It also disappears after 3 seconds, though the flood takes 14, and it is too narrow for large text: it needs about 440 px at 125% and 522 px at 150%, but has 400.

**Change in `hud.json`, under `storm_warning`:**

| Field | Now | Change to |
|---|---|---|
| `z` | 10 | 30 |
| `rect` | `[440, 72, 400, 64]` | `[344, 144, 592, 72]` |
| `shows_for_s` | 3.0 | remove |
| `shows_until` (new) | none | `"the gates are shut or the storm state ends"` |

The new position is the empty space above Fill, so it covers no control or touch area. `shows_until` needs a programmer to support it. Until then, set `shows_for_s` to 14, knowing the warning may linger after the gates are shut.

**Why not flash red:** flashing, and red flashing especially, can trigger seizures. It would also still be behind the panel.

## 3. "Open the lock log" doesn't fit at large text sizes

The button has 256 px for text. The label needs about 281 px at 125% and 337 px at 150%. **Change in `panel.json`:** the label is now "Lock log", about 158 px at 150%. The other labels fit.

## What I would leave

- **Greyed-out Fill stays selectable.** Selecting it is how gamepad and keyboard players see the hint saying why it is off. The panel also opens on Fill, so skipping it would leave no starting point during filling or a storm.
- **Warning words, text size, colours and bell.** White on dark red is about 10:1 (worked out by hand), well above the 4.5:1 minimum.
- **The Close button.** The cross is small, but its touch area is 72 x 72.
- **`states.json`.** It belongs to the gameplay engineer, and these fixes work with Drain hidden.

## Before it is done

I checked this by reading the files; nothing has been run. Please retest storms on gamepad, keyboard and touch, with the panel open and closed, with focus on Drain as the storm starts, and at 150% text. Try both the button and the B or Escape hold.

The files don't show whether players are told about the hold. I suggest this hint when the gates button is selected: "Or hold B to shut the gates" (Escape on keyboard). It fits at 150%.
