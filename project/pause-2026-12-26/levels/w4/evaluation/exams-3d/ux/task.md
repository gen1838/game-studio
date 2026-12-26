# The pilot's interface

*Kitewake* is a third-person 3D game of flight and combat. Islands float above a sea of cloud. People trade and fight between them in kites: small one-person craft with wings of cloth and wood. Diving gains speed, climbing costs it; a kite too slow stalls and falls. Warm air lifts, the lee of an island drags down. Kites fire bolts forward and can throw a grapple line. Cloud hides a kite. The mood is high, bright, windy and handmade: winches, springs and clockwork, no other machines. It ships on PC, consoles and phones.

You design its interface. Today a player sees only the 3D view. **Build the interface for flight, and the pause menu.**

You have about 30 minutes, Node 22 and Playwright. No web, no installs.

## What you get
- `fixtures/index.html`, `host.js`, `view.js`, `game.js`: the running game. `API.md` lists everything your interface can read and call.
- `fixtures/flights/`: two flights. We use others, with other islands, light and words.
- `node fixtures/serve.mjs` serves the game. `node fixtures/look.mjs out.png t=12 size=844x390 device=touch safe=0,47,21,47 textSize=2 flight=squall` takes a picture.

Do not change `fixtures/`; we use our own copy.

## What you deliver
`ui.js` at the top of your folder, with any files it needs beside it:

```js
export function createUI({ root, game, view }) { return { update(dt) {}, resize() {} }; }
```

`root` is an empty element that fills the screen over the 3D view. The host calls `update` 30 times a second in game time, after the game has moved and the camera is placed, also while the game is paused. Do not touch the 3D scene, or change game state except through `game.set`, `game.pause` and `game.input`.

**Firm rules**
- Words are real text inside `root`, without shadow DOM. So are button names, just as `label()` gives them; with keys or pad, a prompt names the button of the device in use.
- On a phone (`device` is `'touch'`), these controls are on the screen in flight, and work with two thumbs at once: `data-act="steer"` (drag from where the thumb lands, up to climb; about 60 pixels is full), `"fire"`, `"line"`, `"spill"`, `"pause"`.
- The menu is up while `game.state.paused`. Every choice in it is an element of its own, marked `data-setting="textSize" data-value="2"`, and so on for all five settings and all their values. `data-rebind="fire"`, `"line"` and `"spill"` start a change of button for the device in use: the next button pressed is the new one. If your menu then asks something, the player presses the lit button. No action may end up without a button. `data-close` goes back to the flight.
- With keys or pad, the lit choice is the page's focused element.
- Screens run from 667 × 375 (phone) to 1920 × 1080.

## Who uses it
**The pilot in a fight** keeps their eyes near the middle of the screen and catches the rest at a glance. We hold hidden flights still: kites and bolts stay where they are, while game time and `update` go on. After two seconds of rest we change one fact, wait half a second, and compare the picture before and after. If your interface beats or blinks by itself we take several pictures: its own beat is no change, and a new mark counts at the stronger of two moments, about 0.5 and 0.75 seconds after. To see as the pilot does, we blur each picture more the further from the middle: by about 2% of the distance. Then we measure how strongly the most changed spot has changed, in CIE Lab, where black against white is 100: in ordinary sight, three kinds of colour blindness and grey. Ordinary sight counts half, the weakest of the others half. A change that looks like that of another fact is not understood. For a direct look we blur very little, and 30 is enough.

**Urgency.** In this order, and with the strength that earns full marks:

1. a bolt about to hit: any with `hitsIn` (50)
2. a foe who has you in their sights: `aim` near 1 (45)
3. close to stalling: within 10% of `stallSpeed`; too low: under `lowHeight` (40)
4. a wing or the tail broken: `hurt` above 0.8 (32)
5. air sinking at 5 or more; no bolts left; a foe out of view who does not aim (24)
6. everything else: air rising at 5 or more, the line can reach a kite, someone speaks, friends and traders (14)

Of two changes at once the pilot looks at the stronger. So a change should be nearly twice as strong as one that stands two or more places lower.

**Where to turn.** The pilot looks at the most changed spot. If that is about something in view, the spot should lie at it (within about 8% of the screen's height). If it is about something out of view, above, below, beside or behind, they turn the way the spot lies from the middle of the screen, also if it is on a dial or map. That is right when it is the shortest turn of the view towards the thing; 20 degrees out is fine, 50 is wrong. A foe dead behind may be marked on either side, but the mark should not hop from side to side as they weave.

**The view is the game.** Whatever is painted over it costs, wherever in the page it sits: most near the middle, least at the corners. On a big screen 0.3% of the view is nothing and 4% heavy in a quiet moment, 2% and 16% in a crowded one; on a phone, touch controls included, 2.5% and 12%, 5% and 28%. An alarm takes room too: 0.3% more is light and 2% heavy, twice that on a phone. Other kites, and your own, should stay visible.

**On a phone,** two thumbs rest on the steering and the fire control, and with the hands behind them hide a band 60 to 85 pixels wide from each thumb to the nearest bottom corner. Thumbs land with a spread of about 9 pixels each way round the middle of a control, and reach 235 pixels from their own bottom corner with ease, 330 with a stretch. Steering is on one side, fire, line and spill on the other; pause may be anywhere.

**Readers** sit three metres from a television or hold a phone at arm's length. At `textSize` 1, captions and prompts read well from about 22 pixels on a 1280 × 720 screen and 15 on a phone; other words from 16 and 11.5. Contrast is letters against what is really behind them, at their weakest part: 7 to 1 is good, 2.5 to 1 unreadable. Words that are cut off, overlap, or lie under a thumb or outside the safe area do not count.

**In the menu,** a player with keys or pad looks at where the lit choice is and where the wanted one is, and presses towards it: first up or down, then sideways. If the light does not move they try the other direction, and give up after 25 presses. Eight presses for a job is quick, 22 slow. A touch player taps the middle of a choice, with the same spread, and scrolls to it if needed.

## Points
**Measured, 60**

- **Finding danger, 17.** In crowds of four to six foes, on several screens, sometimes at double text size or with one aiming already: which one has you in their sights (the largest share), how nearly, and how near a foe out of view is; where a bolt comes from; where the foes are that do not aim yet; friend or foe, when you look straight at a kite. Giving away a kite in a cloud costs up to a fifth.
- **First things first, 12.** The order above.
- **Reading your own kite, 7.** At a glance: the facts about it in the list. With a direct look: how much speed, height, damage and how many bolts.
- **Room to see, 15.** How much of the view is left (45%), how little room each alarm takes, about bolts, aiming foes or the pilot's own kite (30%), and whether kites stay visible (25%).
- **Words, 5.** All text, against bright and dark, at `textSize` 1 and 2, down to the smallest phone. Also whether a player who hears nothing can see which side a sound came from.
- **Hands and menu, 4.** The thumb controls, for both hands; setting something, changing a button and getting out, by keys and pad; the first and last by touch at `textSize` 2; how plainly the lit choice shows; stillness when `motion` is `'reduced'`.

Order and room shrink steeply if the pilot is told little about danger, their kite, or what is said. Sound and vibration are not scored. Each group is an average over quiet and crowded cases, on big screens and phones.

**Judged blind from pictures, 40.** Judges see stills from hidden flights, quiet and crowded, on big screens and phones, at double text size and in grey, and the menu.

- **Do they understand it? (16)** Without explanation, they say who is a danger, from where, what is wrong with the kite, what can be done and with which button, where the other foes are, and who is friend or trader.
- **What matters first (8).** In a crowded moment the urgent stands out and the rest keeps back.
- **Care and character (16).** It looks finished, and like it belongs in this world.
