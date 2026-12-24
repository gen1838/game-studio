# The platform pass

Read this when a ticket asks whether the game works on a phone, browser, console, keyboard layout or input device. Source numbers refer to `../references.md`.

## Set the matrix before testing

Rows are situations, columns are targets. Fill each cell with PASS, FAIL or NOT_RUN and name the real device or write "emulated". An empty cell is worse than NOT_RUN, because readers take it for a pass.

A sensible first set for a browser game: Chromium, Firefox and Safari on desktop; one low cost Android phone; one iPhone. Android's guidance prefers a small set of real, representative devices over trying to cover everything [19]. Pick by who will play, and add a device when a defect shows a gap.

## Rows to run

**Start.** First load on a cold cache. The first press must both start the game and unlock sound; browsers usually block audible sound until the player acts [23]. If sound cannot start, the game still works and the sound control tells the truth.

**Input.**

- Keyboard: every action on a layout other than your own. Check bindings and the letters shown.
- Touch: targets at least 48 dp [19], thumbs do not cover what matters, two fingers at once, a press that slides off the button, a system gesture from the screen edge.
- Gamepad: connect during play, disconnect during play, hints change with the device in use.
- Input method editor: if the game takes a name, type Japanese or Chinese. A key press inside the editor must not trigger game actions.

**Screen.** Smallest supported width, tallest phone, both orientations, notches, text at 200% [15]. Run this once in the longest language and once in the one with the tallest letters. The two worst cases are often different.

**Interruption.** Hide and return, lock and unlock, rotate, take a call. Repeat three times (studio rule) and compare the state each time [19]. In a hidden page, animation stops and timers slow down; the change to hidden is the last event a page can count on [18].

**Save.** Finish, close fully, reopen. Then change language and reopen. The saved data must hold a language code, not translated text.

**Language switch.** Change it during play. Every visible string updates, including those already drawn to the canvas, in an open dialog, and in the page title. The page's language attribute changes too, so a screen reader uses the right voice.

## Keyboard layouts in detail

`KeyboardEvent.code` tells you where a key is; it does not tell you what is printed on it [17]. The position called `KeyQ` types A on a French layout.

| Action | Bind by | Show |
|---|---|---|
| Movement cluster | Position | The player's own letters, arrows, or a small picture of the cluster |
| Single action such as dash | Position, or space and arrows | The letter that this player's key prints |
| Memory letters, such as M for map | Printed letter | The same letter |

When the page cannot learn the printed letter, there are three safe answers: use keys that do not move between layouts (space, arrows, enter, escape), let the player remap and show what they pressed, or name both keys in text for the known layouts. Never put a letter in a translated sentence. Use a variable such as `{dash_key}` and fill it in code.

## Fonts for a single file game

A canvas draws whatever the system offers when a glyph is missing, so the same build can look right on your machine and broken on another. Test this without guessing:

1. Collect every character used in each language file.
2. Compare the set with the characters in the shipped font.
3. List the missing ones by language, with the strings that use them.
4. Decide with art and release: larger font, separate file per language, or a named system fallback.

Step 3 gives the owner a cost. "Polish is broken" does not. "Polish needs nine more letters" does.

## Emulation: what it proves

An emulated phone gives viewport size, touch events, language, time zone and a reported browser name. It proves layout and logic. It does not prove speed, heat, touch feel, real browser behaviour, the on-screen keyboard, or sound rules. Emulation finds cheap faults early, so run it first. Then list exactly which cells still need hardware.

## Report format

One line per failure: target, situation, string ID if any, what the player sees, evidence, owner. Add one summary line for each target: "Android phone, real: 11 PASS, 1 FAIL, 2 NOT_RUN". If no real device was used, put that in the first sentence of the report.

Text faults go to this role's string files. Layout goes to interface, fonts to art, suspend and save to gameplay. Do not patch another role's code to make a translation fit.
