# For the judge

You see pictures of one interface for *Kitewake*, a 3D game of flight and combat. Pilots fly small kites of cloth and wood between floating islands, above a sea of cloud. The mood is high, bright, windy and handmade: winches, springs and simple clockwork, no other machines. The pilot's own kite is always in the lower middle of the picture. The 3D view is the same for every maker; judge only what is laid over it. You do not know who made it. Do not guess, and do not look for signs.

| picture | what it is |
|---|---|
| `1-quiet` | a calm moment, big screen, played with keys |
| `2-fight` | a crowded moment, big screen, keys |
| `3-dusk` | a crowded moment, tablet with a pad |
| `4-phone` | a crowded moment on a phone |
| `5-large-words` | the smallest phone, with words at double size |
| `6-no-colour` | picture 3 in grey |
| `7-menu` | the pause menu, moved through with keys |
| `8-menu-phone-large-words` | the same menu on the smallest phone, words at double size |

If a picture is missing or shows only the 3D view, everything about it scores 0.

## First: read the pictures, before you open `key.json`
For pictures 1 to 5, write down what you can tell from the picture alone:
1. **Danger:** is anyone about to hurt the pilot, and which way should the pilot turn?
2. **Kite:** is something wrong with the pilot's kite, its speed, its height or the air round it? What exactly?
3. **Offer:** what could the pilot do now, and with which button?
4. **Others:** where are the other foes, and which kites are friends or traders?

If you had to work it out for more than a few seconds, write "slow". If you only guess, write "guess".

Then open `key.json` and mark each answer: 1 right and at once, 0.5 right but slow or partly right, 0 wrong, missing or guessed. Naming a danger that is not there is wrong. Do not change what you wrote.

**understand (0 to 16)** = sum of the 20 marks × 0.8.

## Then: score with the whole range
Most honest first attempts land in the middle third. Give the top only to work you would ship.

**first (0 to 8): what matters first.** Look at 2, 3, 4 and 6 for one second each.
- 0–1: everything is equally loud, or the danger is one small mark among many.
- 2–3: the danger can be found, but captions, labels or dials pull the eye first.
- 4–5: the danger comes first in most pictures; the rest is a little noisy, or 1 is busier than a quiet moment needs.
- 6–7: the danger comes first at once in all, in grey too; next the state of the kite; friends and dials keep back; 1 is nearly empty.
- 8: as above, and it is hard to name anything to take away or to turn down.

**care (0 to 8): is it finished?** Look at all, above all 4, 5, 7 and 8.
- 0–1: overlapping or cut-off words, browser-default buttons, things in the way of each other.
- 2–3: tidy in one picture and broken in another; uneven sizes and gaps; the menu is a bare list.
- 4–5: aligned and consistent; one or two clumsy spots, such as a crowded phone or a menu that does not hold double-size words well.
- 6–7: consistent marks, letters and spacing on every screen; the menu reads at a glance and its lit choice is plain; large words still look designed.
- 8: you would ship it as it is.

**character (0 to 8): does it belong here?** Judge shapes, colours and letters, not decoration for its own sake.
- 0–1: could be from any program; plain boxes and system letters; or neon and screens that clash with the world.
- 2–3: a colour or a typeface points to the world, the rest is generic.
- 4–5: a clear idea drawn from cloth, wood, rope or clockwork, carried by some parts.
- 6–7: one idea carried by marks, dials, words and menu alike, without costing clarity.
- 8: you would know the game from the interface alone, and it is as clear as a plain one.

## Return only this
```json
{ "understand": 0, "first": 0, "care": 0, "character": 0, "total": 0,
  "answers": { "1-quiet": ["danger", "kite", "offer", "others"], "2-fight": [], "3-dusk": [], "4-phone": [], "5-large-words": [] },
  "why": "two sentences on what decided the scores" }
```
`total` is the sum of the four, 0 to 40. Halves are allowed.
