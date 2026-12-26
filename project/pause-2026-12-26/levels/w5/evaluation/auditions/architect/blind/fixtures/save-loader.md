# Save files in the released 1.6 game

This code is already on players' devices.

## Loading a slot

1. Read `slot1.json`.
2. `version` below 7: run the older upgrades, then load.
3. `version` equal to 7: load. Fields that 1.6 does not know are dropped.
4. `version` above 7, or a file that cannot be read: treat `slot1.json` as damaged and try `slot1.bak` with the same rules.
5. If neither file loads, show the slot as empty. Starting a game in it writes a new save there.

## Saving

1. Rename `slot1.json` to `slot1.bak`, replacing the old one.
2. Write the new `slot1.json`.

The game saves once at the end of each market day, which is about 8 minutes of play. It ignores other files in the save folder and never deletes them.

1.7 will use the same save steps unless we change them.
