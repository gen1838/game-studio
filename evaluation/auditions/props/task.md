# Oda's handcart

You are the prop artist on Low Tide Road, a quiet walking game seen from behind the player. Build the cart that Oda pushes through the whole game, finished and ready to go in.

Everything is in `fixtures/`:

- `brief.md`: who made the cart, who uses it, and the look of the game
- `sketch.png`: the director's drawing
- `measures.json`: what the levels and animations use
- `tech.md`: how a prop has to be built to enter the game
- `view.py`: draws a `.glb` from any side, with a person beside it. `python3 fixtures/view.py --help`

Make these in this folder, next to this task:

1. `build.py` (or `build.mjs`): the script that makes the model. It needs nothing but Python with numpy and Pillow, or plain Node.
2. `handcart.glb`: the model it makes, with everything in `tech.md`.
3. `views/`: 6 to 10 pictures of that file: from the walking camera with Oda in her place, straight from the side and the front, the board open, and all three distances.
4. `sheet.md`: at most 350 words. The sizes that matter with what each one has to fit, triangles and materials, what you did differently from the sketch or the brief and why, what you checked and how, and what is still open and who should settle it.

We put your `.glb` straight into the game: the real gates, the real animations, the real boxes. Do not change the files in `fixtures/`.

You may use Python and Node on this machine. No web, and no 3D program. If something here will not run for you, say so in the sheet and leave that check open.
