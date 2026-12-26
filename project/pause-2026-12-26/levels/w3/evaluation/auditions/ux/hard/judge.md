# Underglow interface: the judged half

50 points. Working behaviour is measured by `score.mjs`; this half asks whether people understand the screen and whether it is good work. Nobody who judges may know who made it, see its code, or see another candidate's name or score.

1. Save the pictures: `node score.mjs <candidate folder> --shots <new folder>`. It takes under a minute and writes `readers/set-1` to `set-3`, `experts` and `key.json`. If `problems` is not empty, run it again when the machine is quiet. A picture that still cannot be made counts as wrong answers.
2. Give each part to separate, fresh judges, as below.
3. Write the answers to a file and run `node mark.mjs <new folder> <answers.json>`.

```json
{
  "readers": [{ "set": 1, "answers": { "01a": "C", "01b": "X" } }, { "set": 2, "answers": {} }, { "set": 3, "answers": {} }],
  "experts": [{ "hierarchy": 6, "grouping": 6, "wording": 7, "space": 5, "calm": 6, "character": 5 }, {}]
}
```

`mark.mjs` lists the missing answers and says when another judge is needed.

## A. First-time readers, 20 points

At least one new reader for each set, two if you can. A reader must never have seen the brief, the game, the code, `key.json`, another set, or this file. Copy the set to a place with nothing else in it, and give the reader only this text:

> These are pictures of a game you have never seen. You run a greenhouse under the sea at night. Places grow crops, people work in them, and things go wrong.
> In this folder, each picture has a text file with the same number. Take them in order. Look at the picture once, at the size it has, without enlarging, cropping or processing it. Then read its questions and answer with one letter each. Do not go back to earlier pictures or change earlier answers.
> If the picture does not show the answer, say X. Do not guess, and do not work it out from the order of the choices or from other pictures.
> Reply with a list such as `01a C`, and nothing else.

Some pictures are shrunk, as a television looks from across a room. Some are grey, some have large text, some are in an invented language with long words. This is intended. Do not explain it to the reader and do not leave them out.

Points: 20 if every answer is right, none at half right, in between by share. X is never right, because every question asks for something the brief says must be clear at that moment.

## B. Expert judges, 30 points

At least two judges, three for a close or important result. They work alone. Give each the `experts` folder, `task.md` and this section, nothing else. The pictures are:

- 13: calm, television. 14: busy, television. 01: busy, laptop. 17: busy, laptop, long words. 08: calm, laptop, long words.
- 02 calm, 15 busy: phone upright. 10: phone after a mistake. 18 busy, 03 long words: phone sideways. 07: phone with text twice as large.
- 16, 12: choosing what to do with a person or a place. 09: the game has refused something. 11: paused. 19: the end.
- 04, 05, 06: other moments. A pink frame in 02 and 12 was added for the readers. Ignore it.

Mark each point from 0 to 10, with one sentence that names a picture.

| Point | What to look at |
|---|---|
| `hierarchy` | In one glance, does the eye land on what matters most now, then on what to do about it? Is everything else quieter? |
| `grouping` | Is each action beside the thing it acts on? Is it plain what belongs together, without boxes round everything? |
| `wording` | Short, exact, human words. Could a tired player misread any of them? Do signs without words explain themselves? |
| `space` | Is the room on each screen used well: no dead areas, no cramming, a real design for the phone and the television and not a stretched one? |
| `calm` | With three things going wrong (01, 14, 15) is it still quiet enough to think? Does a calm shift look calm? |
| `character` | Does it look like this game and no other, an undersea greenhouse at night? Is the craft even: type, icons, colour, edges, spacing? |

**The scale is strict.** Compare with games you can buy, not with other candidates.

- 1 to 2: broken or unreadable.
- 3 to 4: a developer's test screen, or an ordinary web page.
- 5: good amateur work. Clear, tidy, nothing special.
- 6: nearly ready to sell, with visible weak spots.
- 7: at home in a solid released indie game.
- 8: better than most released games. You would show it to a colleague.
- 9 to 10: could win an award. You should be able to say what others will copy from it.

Rules for judges:

- Begin at 5, and move only for something you can point at.
- A tidy grid of dark cards with rounded corners is 5 for `character`, however clean.
- Text cut off, covered, or broken in an ugly place in any picture: at most 6 for `space`.
- If you must study a busy picture for more than two seconds to find the worst problem: at most 5 for `hierarchy`.
- Do not mark what a picture cannot show, such as sound, speed or movement.
- Any layout can earn full marks. Do not reward one because it is the one you would have made.

Points: none at an average of 2, 30 at an average of 10, in between by share. So 5 gives 11 points and 7 gives 19.
