# Underglow interface: grader's notes

For the grader only. The candidate sees `task.md` and `fixtures/`.

Total 100 = 50 measured + 50 judged.

- **Measured:** `node score.mjs <folder>`. About a minute and a half with a good interface on a busy machine, up to four with a clumsy one, two browsers at most. `--detail` prints every measurement, `--only=<text>` runs part of it. The script serves its own `game.js`, with shifts and a stand-in language the candidate has not seen, and moves the clock itself. Two runs give the same result.
- **Judged:** `node score.mjs <folder> --shots <new folder>`, then follow `judge.md`, then `node mark.mjs`.

## Measured on 2026-12-24

| | Measured | Judged, estimate | Total |
|---|---|---|---|
| `reference/` | 38.8 | 37 | 76 |
| First calibration attempt by a plain agent | 33.7 | 30 | 64 |
| `naive/` | 10.0 | 11 | 21 |

The judged figures are the exam author's own estimates, made knowing the answers and having built the reference. They are not blind readings. Replace them when real readers and experts have judged. Expect them to move by several points.

## The measured half

| Part | Points | What is measured |
|---|---|---|
| Works for everyone, on every screen | 10 | The base: jobs by keyboard and touch, pad habits, presses that overlap an update, selection kept and visible, most urgent alert readable, layout on eight screens, whole station in view, contrast, motion, undo, refusals, pauses. |
| Presses per job over a whole shift | 16 | Average presses and swipes over a 19-job shift with interruptions, two on pad and two on phone. Full marks at 1.8 a job on pad and 1 on touch, none at 4 and 2.2. A failed job costs 40, a flooded bay 25. |
| A very busy shift | 12 | 8 bays, 6 crew, 5 alerts, then a second wave, by pad, phone and keyboard. The player picks the bay and the person. Share of each alarm's time still left when it ends, and when the player's own plans are done. |
| From alarm to right action | 8 | Presses to end an alarm from four places: far away, in the middle of a choice, at the orders, and with two alarms at once. Compared with a good route; none at 2.4 times that. |
| Recovery from a slip | 4 | Presses to put right a sealed bay, a wrong person noticed late, wrong power, and two steps in a row. |

The base is worth little because a careful agent can satisfy a list. The graded parts go on rewarding better design after everything works. Full marks there are meant to be out of reach.

## The judged half

First-time readers, 20 points: 40 questions about 12 single pictures, with answers taken from the game. Experts, 30 points: six marks on a strict scale. Details and rules are in `judge.md`.

## The trade-offs

- Room for alarms against room to play, hardest at 640 by 360 with double text.
- Everything in view against 44 pixel targets, 16 pixel text and long words.
- Controls on show, for few presses, against a calm screen that a stranger can read.
- A quick-action button that follows events against the rule that a selected button never turns into another.
- A shortcut for the likely choice against players who choose something else.

## Why it is fair

- Every measurement and question follows from a sentence in `task.md`.
- The script finds controls by the published names only. It explores the page with the keys a player has and counts the shortest route it found. Tab order, arrow keys, grids, lists, windows, choose-crew-first and choose-bay-first can all score well. The reference and the calibration attempt are different designs, and each beats the other on some measures.
- The looks-only base parts are scaled down if fewer than half of the hands-on jobs work. A copy of the reference whose buttons do nothing measures 3.6 of 50. A copy that repairs leaks by itself measures 21.7, because the script counts only what the player's presses did.

## Limits

- Ten presses that the script counts may be nine for a person who knows the screen. It can miss a route that wraps round an edge.
- A page that mentions the test hooks scores 0. If that happens, check that it was not an innocent name.
- If a part says "stopped: timed out", the machine was overloaded or the page hung. Run it again alone. A page that hangs again keeps its zero.
- Readers that are language models may read small text better than people do. Compare candidates only when the same kind of reader was used.
