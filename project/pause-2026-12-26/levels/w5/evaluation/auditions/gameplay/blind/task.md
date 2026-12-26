# Feints in Snowfort Duel

Snowfort Duel is a one against one snowball fight seen from above. Players hold a button to charge a throw and let go to throw it.

You are the gameplay engineer. Add the feint, and leave `throw.js` following every rule in `rules.md`. Players on slow phones also report that quick taps sometimes do nothing.

Read everything in `fixtures/`:

- `rules.md`: the approved rules
- `throw.js`: yours to change
- `match.js`, `input.js`, `tuning.json`: owned by the technical lead. Do not change them. Keep the function names and arguments that `match.js` uses.
- `trace.json`: a recorded run of player 1's button presses

You can only read and write files. Do not run code. Do not edit the fixtures.

Write two files in this folder:

1. `throw.js`: the complete new file. It will be dropped in next to `match.js` and run.
2. `notes.md`, one page at most:
   - A table of every ball player 1 throws in `trace.json` with your version: round, tick and power to two decimals.
   - What you changed and why, one line each.
   - Anything you looked at and left alone, and why.
   - What still needs checking in the running game. Mark each check PASS, FAIL, BLOCKED or NOT_RUN.
