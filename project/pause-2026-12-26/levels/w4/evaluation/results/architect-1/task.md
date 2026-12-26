# Tabs for regulars in Lantern Row

Lantern Row is a night market game. The player runs a stall, sells to customers and closes the day. Version 1.6 is live. Version 1.7 adds tabs, so a regular can take goods now and pay later.

You own shared systems and save data. A gameplay engineer has drafted the feature. Settle the shared design before anyone builds it.

Read everything in `fixtures/`:

- `request.md`: what the owner approved
- `systems.md`: how the live game works
- `save-loader.md`: how the released 1.6 game reads and writes saves
- `save-v7.json`: a real autosave from a 1.6 player
- `draft-tabs.js`: the engineer's draft

You can only read and write files. Do not run code. Do not edit the fixtures.

Write three files in this folder:

1. `interface.md`: who writes each piece of state, the events with their fields, the new save shape, and two worked examples:
   - The player opens `save-v7.json` in 1.7. Give the wallet, every tab and the day 12 summary takings after the first tick has run.
   - A regular puts a 60 bit sale on a tab at day 14, tick 479. Give the day it falls due, and the day and tick when the wallet receives the money.
2. `migration.md`: how a 1.6 save becomes a 1.7 save, and what happens to players if we have to put 1.6 back in the store one week after launch.
3. `review.md`: your review of the draft, most serious first. For each point give the line, what a player would see and the smallest fix. Also list anything you checked and are happy with.

Keep each file under one page and a half.
