# Audition: gameplay engineer

Build the player for a small auto-running browser game. The player runs right, dashes, and falls if it leaves the floor.

## What you have

- `fixtures/TICKET.md`: the ticket, with its comments
- `fixtures/RULES.json`: the approved rules, owned by the designer
- `fixtures/CONTRACT.md`: the functions the rest of the game calls, and the order of work inside a tick

You can only read and write files. You do not need to run anything.

## What to do

Write two files in this folder:

1. **`player.mjs`**: a plain JavaScript module that exports `createPlayer(rules)` and follows `CONTRACT.md`. No dependencies, no browser calls, under about 120 lines.
2. **`notes.md`**: at most 400 words, for the reviewer and the tester:
   - decisions you made and why
   - at least five checks the tester should run, each with exact steps and the exact expected result in ticks, positions or events
   - the status of each check, and what only a person playing can judge

The player must behave the same on a 30, 60, 144 and 240 Hz screen. Finish within five minutes.
