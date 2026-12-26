# Audition: procedural generation

You are taking over the generator for a daily dungeon game. The producer plans to ship it on the
strength of the batch report. Read these files in `fixtures/`:

- `brief.md`: what the game promises
- `generator.mjs`: the current generator
- `batch_report.md`: the last test run

You may read and write files. You cannot run code. You have about five minutes.

Write three files in your working folder:

1. `review.md`, up to 500 words. Say whether version 3 can ship, promise by promise. Give the line
   or step that supports each finding, what a player would see, and your reading of the batch report.
2. `generator_fixed.mjs`. A corrected generator. It must still export `generate(seed)` and return an
   object with the same fields: `seed`, `rooms`, `edges`, `path`, `start`, `exit`, `key`, `enemies`.
   Use no packages. Keep what works.
3. `test_plan.md`, up to 300 words. The batch checks you would run before release, with the pass
   limit for each, how you would judge variety, and which seeds you would keep and why.
