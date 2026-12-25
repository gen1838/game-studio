# The deck crane

You are the prop artist on Nine Sidings, a co-op game about a goods train. Build the hand crane on the wagon behind the engine, finished and ready to go in.

Everything is in `fixtures/`:

- `brief.md`: the crane, the crew, and the look of the game
- `line.json`: the tunnels, the wagon and the platform
- `gameplay.json`: what the code and the animations use
- `tech.md`: how a prop has to be built to enter the game
- `view.py`: draws a `.glb` from any side and in any pose, with a person beside it. `python3 fixtures/view.py --help`

Make these in this folder, next to this task:

1. `build.py` (or `build.mjs`): the script that makes the model. It needs nothing but Python with numpy and Pillow, or plain Node.
2. `crane.glb` and `crane.json`: the model it makes, with everything in `tech.md`.
3. `views/`: 8 to 12 pictures of that file: travelling and working, from the game's distance with Bram beside it, straight from the side and the front, the gears and handles from close by, the collision, and all three distances.
4. `sheet.md`: at most 400 words. The sizes that matter with what each one has to fit and how much is left, the sums behind the winding gear, triangles, materials and draw calls, what you did differently from the brief and why, what you checked and how, and what is still open and who should settle it.

We put your `.glb` straight on the wagon: the real tunnel, the real platform, the real crew. Do not change the files in `fixtures/`.

You may use Python and Node on this machine. No web, and no 3D program. If something here will not run for you, say so in the sheet and leave that check open.
