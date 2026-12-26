# Underglow: build the station screen

Underglow is a game about running the night shift in an undersea greenhouse. The player moves crew between grow bays, shares out power, harvests crops, ships orders, and deals with leaks before a bay floods. The rules are finished. You are designing and building the whole interface: what the player sees, touches and feels.

You receive `game.js`, the rules. Write your interface **in this folder** as `index.html` plus any JavaScript and CSS files you like. Plain browser code only: no build step, no packages, no web requests. Load the rules with `<script src="game.js"></script>` and do not change, copy or inline that file. Our test build swaps it for one with the same functions, other shifts, other languages and a clock we control.

You can run code here with Node 22, and Playwright is already installed (`require('playwright')`, `chromium.launch()`). Look at your own screen before you hand it in. There is no web access. Look at it small, in grey and on a busy night too. Please aim to finish in about 25 minutes.

## Who plays, and on what

- On a phone, by touch, held upright or sideways. The smallest is 360 by 640.
- On a laptop, by keyboard alone or by mouse.
- On a television across the room, by gamepad alone. Up to 2560 by 1440.
- Most play with the sound off. Some do not see colour, some use a screen reader, some need large text, some get ill from moving pictures.
- It ships in many languages. A text can be twice as long as the English, and one word can reach 28 letters.

A shift has up to 8 bays, 6 crew, 4 orders and 5 alerts at a time. The two shifts in `game.js` are smaller than that.

## What we want

**A stranger understands it from one picture.** We will show single pictures of your screen to people who have never seen the game, some of them small, without colour, with large text or in another language. They should be able to say what is most urgent, how long is left, what to do next, who is free and who is worn out, what is ready or nearly ready, what a button will do, what just went wrong, and what can still be taken back.

**It is quick in expert hands.** We will play whole shifts on it by pad, keyboard and phone, one press or swipe a second, and count. Moving the selection, opening, closing and scrolling all count. Players mix alarms with plans of their own, and they do not always do what you would suggest: they pick a different bay or a different person. The best screens we know need very few presses even then. This is the largest part of our decision.

**It holds when everything happens at once.** On the worst nights all eight bays are in use and several are in trouble, with more to come. A good player should save every bay on your screen with time to spare, and still get their own plans done. From the first second of an alarm, wherever the player is and whatever is open, the right answer should be close at hand.

**A slip costs almost nothing.** Players seal the wrong bay, send the wrong person, and notice at once or half a minute later. Getting back should be quick on every device, and they should know what will be taken back before they press.

**It never betrays the player.** The oxygen and the urgent alert with the fewest seconds left can be read at every moment, with anything open and at any scroll position, yet the player still has at least half the screen to play on. What the player has selected or has a finger on does not move, vanish, get covered or turn into something else because of an event. When the game says no, the player learns why.

**It has a look of its own.** This is an undersea greenhouse at night, not an office tool. Experts will compare your screen with released games for its order, grouping, words, use of space, calm under pressure, and character. A tidy page of cards is where the work begins.

These goals pull against each other, most of all on a small phone. Decide what matters at each moment, and design for the phone, the laptop and the television rather than stretching one screen.

## Firm limits

- **The whole station at a glance.** At 1280 by 720 and larger, at normal text size, in every language, every readout in the table below except `message`, `result` and the less pressing alerts is in view together without scrolling. On a phone at normal text size, either way up and in every language, the same holds for the status and growth of every bay, the oxygen and the most pressing alert.
- **Selection.** Exactly one control is selected at a time, on every device. It is easy to see, on screen and uncovered. If it goes away, the selection moves to something sensible close by. Turning the phone does not lose it.
- **Steady controls.** When an alarm arrives, the controls on screen stay where they are and stay uncovered. The game only acts when the player presses.
- **Presses.** A press that began before an update still counts, once, for what it was pressed on.
- **Refusals.** Do not disable a control without explaining. Let the player press it and see the reason the rules give.
- **Alerts.** Urgent alerts stand out from notices even in black and white. A screen reader hears an urgent alert once when it arrives, not on every second of its countdown.
- **Interruptions.** If the pad disconnects or the window loses focus, the game pauses, and stays paused until the player resumes.
- **Text size.** `game.settings.textScale` is 1 to 2 and can change while playing. All text grows by that factor, whatever the screen. At 1 no text is under 16 CSS pixels, and on screens 1920 or more wide, none is under 24. Text is never cut off, never shortened with dots, and never overlaps. Pages may scroll up and down, never sideways.
- **Motion.** If `game.settings.calm` is true, or the system asks for reduced motion, nothing moves, pulses or fades.
- **Contrast.** 4.5 to 1 for text, 3 to 1 for the selection mark against how the same spot looks unselected.
- **Targets.** Every control is at least 44 by 44 CSS pixels.
- **Words.** The state gives you names and alert texts already translated. Put every other word through `game.t(key, english, values)`, for example `game.t('ui.harvest', 'Harvest {bay}', { bay: bay.name })`. That includes labels only a screen reader hears. Names of keys and pad buttons may stay as they are if you put them in a `<kbd>` element.
- **Screen readers.** Each control has a proper role and a name that makes sense alone: "Harvest Kelp Vault", not eight times "Harvest".

## Input

- **Keyboard.** Tab and Shift+Tab, or the arrow keys, or both, move between controls. Enter and Space press. Escape goes back.
- **Pad.** Standard mapping, read with `navigator.getGamepads()`. D-pad (buttons 12 to 15) and left stick move, A (0) presses, B (1) goes back. One hold of A is one press. Old sticks rest up to 0.2 away from centre. A player may switch between pad, mouse, touch and keyboard at any time.
- **Touch and mouse.** Everything works with single taps. Dragging may be an extra but never the only way.
- Moving the selection never changes the game by itself.
- The selected control is always the page's focused element (`document.activeElement`).

## Names our test tools use

Layout, wording, windows and looks are yours. Our tools only find things through these attributes, which must be in the page itself, not in a shadow root. An attribute goes on the element the player focuses and presses, and must do what it says. The same control may appear in more than one place.

| `data-control` | Pressing it |
|---|---|
| `assign:<crew>:<bay>`, `assign:<crew>:rest` | sends that person to that bay, or to the bunks |
| `power-up:<bay>`, `power-down:<bay>` | changes power by one |
| `harvest:<bay>`, `repair:<bay>`, `seal:<bay>` | does that to the bay |
| `ship:<order>` | ships the order |
| `undo`, `pause`, `restart` | undoes; pauses or resumes; starts again after the end |
| `back` | closes whatever is open, if you have things that open |
| `confirm` | only if you ask for confirmation before something |

`harvest` may be missing until the bay is ready, `repair` until it leaks, `ship` until it can go, `undo` until there is something to undo, `restart` until the shift ends, and all of a bay's controls once it is sealed or flooded. Everything else is always available during a shift.

If a control only appears after pressing something else, that something carries `data-reveals` with the names it brings out, separated by spaces. A `*` stands for any part: `data-reveals="assign:*:b1 seal:b1"` or `data-reveals="assign:ren:*"`. Nothing may be more than two such presses deep.

If a pad button or key jumps the selection straight to a control from anywhere, you may say so on that control: `data-pad-jump="3"` (button number) or `data-key-jump="r"` (the `key` value). The jump only moves the selection; it does not press. This is optional, and players will not remember more than four, so we use at most four.

| `data-readout` | Its visible text includes |
|---|---|
| `oxygen`, `time-left`, `power-free` | `oxygen`; `timeText`; `power.free` |
| `bay-status:<bay>`, `bay-growth:<bay>`, `bay-power:<bay>` | `statusText`; `growth`; `power` |
| `crew:<crew>` | `name` and `placeText` |
| `order:<order>` | `to`, `crop`, `have` and `need`, until it is sent |
| `alert:<alert>` | `title`, and `secondsLeft` if it has one |
| `message` | the reason for the last refusal, for at least 4 seconds of play |
| `result` | whatever you say when the shift is won or lost |

Each readout appears once. Only the urgent alert with the fewest seconds left has to be on show all the time; where the other alerts live is your decision, as long as the player can get to them.

## What `game.js` gives you

- `game.state`: a fresh copy of everything on screen. `phase` is `running`, `paused`, `won` or `lost`. `bays[].status` is `growing`, `idle`, `ready`, `leak`, `heat`, `flooded` or `sealed`. `alerts` are in the order they came, with `urgent` true or false. `undo` is `null` or `{ text, secondsLeft }`, where `text` says what would be undone.
- `game.subscribe(fn)`: calls `fn(state)` after every second and after every action or settings change. It does not call at once.
- `game.assign(crew, bay)` (`'rest'` for the bunks), `game.powerUp(bay)`, `game.powerDown(bay)`, `game.harvest(bay)`, `game.repair(bay)`, `game.seal(bay)`, `game.ship(order)`, `game.undo()`. Each returns `{ ok: true }` or `{ ok: false, reason }`. They also work while paused.
- `game.pause(true or false)`, `game.restart()`, `game.settings`, `game.t(...)`.
- For your own testing: the address options at the top of `game.js`, `game.step(seconds)` and `game.setSettings({ textScale, calm })`.

Two people fit in a bay. A leak needs someone in the bay before it can be patched. A hot bay cools when its power is 1 or less. Sealing a bay stops its trouble but loses the crop.

Someone will play your page on real screens and with each kind of input, and others will judge pictures of it. The result counts, not the code.
