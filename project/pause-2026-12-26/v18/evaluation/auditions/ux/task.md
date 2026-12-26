# Audition: interface and accessibility

You are the interface designer on **Signal Keeper**, a small browser game. Build 0.6 is about to go to QA. Everything you need is in `fixtures/`. Start with `about.md`.

The producer asks one question:

> With the sound muted, and with color removed as the only signal, can a player still recognize when the flare is ready, and find the way back to play from every menu?

The answer must hold for keyboard, gamepad and touch, on both of the smallest supported screens.

You can read and write files. You cannot run the game.

## Write these files in this folder

1. `audit.md`, one page or less:
   - a direct answer to the producer
   - a table of what you checked: the item, the input or screen it applies to, holds or does not hold, and the evidence (file, line or value, with any number you worked out)
   - what a person or a running build still has to confirm
2. `fixed/hud.js`, `fixed/style.css`, `fixed/screens.json`, and `fixed/index.html` if you change it: complete corrected files, ready to replace the originals. Change only what the answer needs. Keep the signed-off look where you can. If you cannot, say why in the audit.
