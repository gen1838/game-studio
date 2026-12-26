# Kitewake on the owner's PC

**Changed on 2026-12-25.** The owner set a ten-day limit, so the cloud session builds the game. **A session on this PC does not write game code.** Two sessions in the same files would undo each other's work.

What it does instead:

1. Clone `https://github.com/gen1838/game-studio` to `Documents\Kitewake`, or pull if it is there. If the folder holds anything else, ask.
2. Run `node kitewake/tools/setup.mjs`, then `node kitewake/tools/build.mjs windows`. This has never been tried on Windows, so report exactly what fails.
3. Start the game for the owner. Write down the processor, graphics card, driver, Windows version, frame rate and any stutter in `project/kitewake/pc-results.md`.
4. Ask the owner the questions in `project/kitewake/design/game-design.md`, section 5, and write the answers down in their own words.
5. Push only that results file.

Stay inside `Documents\Kitewake`, ask before installing any program, and never pay, publish or contact anyone.
