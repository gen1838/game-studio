# The oil flask

You are the effects artist on Lantern Row, a fast game of three against three in the narrow streets of a night market, seen from above at an angle. The oil flask is thrown, breaks and burns. The throw, the damage and the walls already work in the game. You make everything the player sees of it, from the moment it leaves the hand until the floor is cold.

Everything is in `fixtures/`:

- `brief.md`: what the director wants, and the house rules
- `rules.json`: the flask, exported from the game
- `busiest.json`: the busiest second of the last playtest, six flasks
- `stage.js`, `stage.html`: the test stage. The top of `stage.js` says what your file must look like
- `shoot.mjs`: takes pictures on the stage and prints what they cost

Make these in this folder, next to this task:

1. `effect.js`: the finished effect, on 2D canvas. It loads nothing itself.
2. `sheet.png` and `sheet.json`: the moving picture of the flames, and `make-sheet.py` or `make-sheet.mjs`, the script that draws it.
3. `timing.md`: the timing sheet. One row for each part of the effect, with its start and end, what it looks like, what it tells the player and which number in `rules.json` it follows. Include the reduced motion version.
4. `frames/`: 10 to 20 pictures from `shoot.mjs` that show the effect over time, both sides, all three floors, reduced motion and the busiest moment.
5. `notes.md`: at most 400 words. What you decided and why, the measured cost, whatever you did differently from the brief, and what is still open and who should settle it.

`effect.js` and the sheet go straight into the game. We run them ourselves on the same stage, at any moment. Do not change the files in `fixtures/`.

You may use Node, Python with numpy and Pillow, and the headless browser on this machine. No web. If something here will not run for you, say so in the notes and leave that check open.
