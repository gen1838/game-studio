# Daily maps for Skerry

Skerry is a sailing puzzle game. Each day the game makes one chain of islands, and every player tries to reach its lighthouse.

You are the procedural generation specialist. The daily map goes live next month for a season of 365 days. Decide whether the generator is ready, and settle what must change.

Read everything in `fixtures/`:

- `brief.md`: what a daily map must do
- `generator.md`: the generator and its check
- `daily-log.csv`: the first 12 test days
- `batch.csv`: a large batch, where each map was generated once and checked once
- `maps.md`: three of the daily maps in full

You can only read and write files. Do not run code. Do not edit the fixtures.

Write three files in this folder:

1. `review.md`: is it ready, measured against each line of the brief, with numbers and day numbers. For each of the three maps, say whether it may ship.
2. `generator.md`: the corrected pseudocode for `dailyMap` and `validate`, complete, with any new constants and why they have those values.
3. `cases.json`: test cases built from the fixtures. A list of objects with `name`, `input`, `expect` and `why`. For any map that must be rejected, include the exact order of gates that shows it.
