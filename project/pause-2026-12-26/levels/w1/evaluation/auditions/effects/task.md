# The Quarry Warden's hammer slam

You are the effects artist on Hob Quarry, a co-op action game for four, seen from above at an angle. The Warden lifts his hammer, everybody runs, the hammer comes down. The hit already works in the game. Nothing shows it yet. You make the effect.

Everything is in `fixtures/`:

- `brief.md`: what the director wants, and the house rules
- `rules.json`: the attack, exported from the game
- `painting.png`: the concept painting, at the game camera
- `stage.js`, `stage.html`: the test stage. The top of `stage.js` says what your file must look like
- `shoot.mjs`: takes pictures on the stage and prints what they cost

Make these in this folder, next to this task:

1. `effect.js`: the finished effect, on 2D canvas, with nothing loaded from outside.
2. `timing.md`: the timing sheet. One row for each part of the effect, with its start and end in milliseconds, what it looks like and what it tells the player. Include the reduced motion version.
3. `frames/`: 8 to 16 pictures from `shoot.mjs` that show the effect over time, on both floors, with reduced motion, and with three Wardens.
4. `notes.md`: at most 350 words. What you decided and why, the measured cost, whatever you did differently from the brief, and what is still open and who should settle it.

Only `effect.js` goes into the game. We run it ourselves on the same stage, at any moment and on both floors. Do not change the files in `fixtures/`.

You may use Node, Python and the headless browser on this machine. No web. If something here will not run for you, say so in the notes and leave that check open.
