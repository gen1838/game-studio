# Hand-over: design of the interface

By ux, 29 December 2026, for whoever studies and designs next. The owner on my drafts: "The UI mockups aren't good", "They look cheap" (D54). Read `critique-1.md` too; I agree with it. I build the chosen design in Godot.

## 1. Where things lie (all under `project/kitewake/ui/`)

**Backdrops**, `backdrops/`, 1920x1080, taken from the game in the new look (D47), no interface on them:

| File | Shows |
|---|---|
| `flight-calm`, `flight-shrug-calm` | Tam in flight, nobody else |
| `fight-rival-ahead` | Barnaby ahead at x 975, y 352; Doorstep below |
| `fight-shrug` | Barnaby ahead over Shrug, about 40 m away, warm air rising |
| `behind-you` | Barnaby seen backwards, for the mirror |
| `harbour-mountain`, `harbour-side` | Tam on Doorstep's deck |
| `title-with-signs`, `title-with-signs-side` | The same places with my wooden signs standing in the world |
| `shrug-from-above` | Shrug from above |
| `test-instruments-on-kite` | A test, see part 4 |

- **Missing:** choosing (chart table) and an improved title. The job stopped at its time limit of 15 minutes, before them. In both title pictures the letters are too grey and the lowest sign is cut off by the deck.
- Barnaby still flies his old grey kite here. He gets the red and gold one (D50).

**Sources:** `sources/`. `final.gd` poses and photographs the game (also has a chart table, never seen yet), `newpic.mjs` runs it, `make.py` lays drafts over a picture, `boards.py` and `boards3.py` draw boards and papers, `glyph.py` holds my KITEWAKE letters, `contrast.py` measures every word. Paths inside point to `/tmp/claude-0/s/599889995537/scratchpad/ui`, which can vanish: correct them first. Jobs with the game go through `turn.sh`.

**Drafts the owner refused:** `mockups/`, `paused-mockups/`. **Read:** `study.md`, `references.md` (D52), `before.png` (the game today).

## 2. What every screen must show

All words are in `kitewake/ui/text.gd` and `kitewake/story/`. Add no facts that the game does not have.

| Screen | Must show |
|---|---|
| Title | Name; Fly (later "Fly on"); Practise flying, Choose a flight (each only when there is something); Settings; Leave the game; a message if saving failed |
| Harbour | Next flight with name and one sentence; Fly on; The lane book; Choose a flight; Practise flying; Settings; Title screen |
| Choosing | Flights done ("Flown") and the next one; later ones do not show. Best time is saved for each flight, but shown nowhere yet. 28 flights are planned, so the list must grow |
| Lane book | Five lines, signatures, how many to go |
| Pause | Fly on; Start this flight again; Gentle on or off; Settings; Stop and go to the harbour; the goal; the controls in use |
| Talk | Two portraits, name, words, Next, Skip; once a question with two answers |
| Settings | Six groups: Help, Flying, Seeing, Hearing, Picture, Buttons |

**In flight, always or when needed:**

- Speed, with stall and landing limits, "Slow!"; height, "Low!"
- Kite and shots only when armed or hurt. Shots grow back, so part of one must be visible.
- Aim ring; "Open" over a rival who can be hit
- **"Slip!"**: attack from behind, its direction, the button. If Tam hangs heavy on a line, no slip is offered.
- Mirror, only while somebody is behind
- Names and rings where a bell sounds; marks for friends, attackers and the way back
- Goal for some seconds, button hints, warm-up steps, speech, sinking and rising air, "Hold to start again", "Kite down"

**Lane book and time:** flight 3 is fought *for* the book. At the end of flight 4 it hangs on the harbour wall; by the end of flight 7 it is in Tam's satchel. As a pause menu from flight 1 on it contradicts the story. My draft `mockups/pause-book.png` has this fault; ask narrative.

**Controls:** mouse steers, Space spreads, Shift with W A S D slips, left button shoots, Q bell, E line, R held starts again, Esc pauses. Every one can be changed, and a gamepad shows other signs, so buttons are never painted into a picture.

## 3. What can be built in `kitewake/ui`

- Godot 4.8, renderer "Compatibility". Base 1280x720, grows to other shapes; tests go from 4:3 to 21:9.
- **Works today:** painted pictures, pieces that stretch (corners fixed, middle grows), drawing by code, movement, own shaders, a second camera (the mirror), our own letters drawn by code.
- **Possible, not yet done here:** real objects in the world as a menu; my title pictures prove only the look, not clicking, focus or cost.
- **Costly or risky:** blur of the picture behind (not measured), a second camera at full size, large shaded areas over the flight.
- `ui/look.gd` alone holds colours, borders and text sizes. A new look mostly changes that file, plus the way each screen is laid out.
- **Architect's budget:** at most 8 ms of interface scripts in any one picture on the main PC, for harbour, list and talk, the first time too. Today the change to the harbour takes 13 to 74 ms on our Linux machine. So: build once in pieces, or few parts.

**Rules the tests hold:**

- Nothing covers Tam, her wings, the aim or another part; plates thin out when a kite passes behind.
- Every word fits at 100, 125 and 150 % in the longest story line.
- Smallest text 28.5 pixels at 1080p.
- Mouse, keys and gamepad each work alone, with one visible focus.

**Also required:** contrast 4.5 to 1; a sign beside each colour; "Slip!" the strongest thing; brass and wood but no copper; "Less motion" stops swaying. Fonts only with a free licence. No pictures from gameuidatabase.com in any tool.

## 4. Limits I met

- **Instruments on the kite do not work well.** The camera is 7.8 m behind Tam, and one metre is about 113 pixels. A dial of true size (0.35 m) would be 40 pixels. To be readable at all I had to make it 0.9 m wide. Then it hangs in the air like a road sign, tilts with every turn and hides the view below.
- **Damage on the kite itself is not visible enough.** At 45 % damage I saw no difference from behind. Shown on the kite, it needs a change by the artist of the kite.
- **A sign under the mirror covers the rival ahead.** Keep the upper middle, about y 200 to 500, free.
- **White clouds and cloth** take away contrast. Light panels vanish against them; check in grey.
- **My method was wrong.** I drew parts by code (gradients, noise, automatic shadows) and styled them before the idea was settled. Contrast and fit passed; that says nothing about beauty.
- **Never tested:** a real person, a real gamepad, my drafts at 150 % text. At 1280x720 I looked at one draft only, the first fight.

## 5. What I need to build it

For the chosen design: each screen at 1920x1080 and 1280x720; every part as a separate picture without words, at twice the size; states normal, chosen, pressed, off; sizes and distances; colours by job; the longest text; what moves and how it looks with "Less motion".
