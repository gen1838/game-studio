# Audition: technical director

You are joining a small browser game called Lantern Run. Version 3.0 changes how progress is saved. You own the shared save module.

## What you have

- `fixtures/SAVE_FORMAT.md`: the save formats and the module's contract
- `fixtures/RELEASES.md`: release history
- `fixtures/live-2.3/save.mjs`: the save module in the build that players have today
- `fixtures/saves/`: save data collected from testers' browsers

You can only read and write files. You do not need to run anything.

## What to do

Write two files in this folder:

1. **`save.mjs`**: the version 3.0 save module, following the contract in `SAVE_FORMAT.md`. Plain JavaScript module, no dependencies, under about 150 lines.
2. **`interface.md`**: one page, at most 500 words, for the menu programmer and the release engineer. Include:
   - the exported functions, the fields with their units, and every `status` value with what the menu should do for it
   - what happens to each file in `fixtures/saves/`
   - the plan if 3.0 has to be rolled back to 2.3 two days after release

The studio's rule for saved data: a save either loads correctly, or it fails safely and the player's original data can still be recovered.

Finish within five minutes. If you decide something that the documents leave open, write the decision and the reason in `interface.md`.
