# Saves and data versions

Read this when a ticket adds, renames, removes or changes the meaning of saved or shared data. Source numbers refer to `../references.md`. Points without a number are studio practice, not a published rule.

## Why saves break

A save is a message from an old build to a new one, and after a rollback from a new build to an old one. Google's protocol guidance starts from the same fact: the two sides are never updated together. [5] For a game this lasts longer, because a player may return after a year.

Three changes cause most damage:

1. **Same name, new meaning.** `best` was counted in ticks at 60 a second; now the game runs at 120. Nothing crashes. Every old record is silently wrong.
2. **Unknown treated as empty.** The loader does not recognise a version, returns defaults, and the next save writes those defaults over the player's progress.
3. **New data meets old code.** The team rolls back, and the older build does number 2 to everyone.

## Rules for the format

- Store a whole-number version in every save. If the first format had none, treat "no version" as version 0 and keep a fixture of it.
- Put the unit in the field name: `bestMs`, not `best`. Prefer units that do not depend on the build, such as milliseconds rather than ticks.
- Never change the type or meaning of an existing field. Add a field, and keep the old name reserved so nobody reuses it. [5]
- Use a missing value (`null`) for "none". Zero is a real number, and a best time of 0 can never be beaten.
- Keep the stored shape separate from the runtime shape, with one translation layer between them. [5]
- Prefer a named state to a true or false flag when a third state is likely. [5]

## Loading in order

1. Read the raw text. Reading itself can throw when storage is blocked. If it does, play without saving and tell the player.
2. No text means a new player. This is the only case that may start blank and write freely.
3. Parse. On failure, keep the raw text and start in a protected mode.
4. Check the shape. `null`, a list, a number and `{}` all parse correctly and are not saves.
5. Check the version:
   - **Older:** migrate one version at a time, with a pure function for each step, then check the result.
   - **Current:** check ranges and use it.
   - **Newer:** this is good data from a later build. Do not migrate, trim or replace it. Ask the player to update, or play without saving.
6. Restore owners before the things that refer to them, or links between saved objects break. [11]
7. Return the save with a status. The interface needs to say something different for "new", "migrated", "damaged" and "newer".

A migration should be repeatable: loading twice gives the same answer. Factorio's team treats save and load in a stricter way, as steps that must cause no observable change in the simulation. [17]

## Writing safely

- Copy the original to a backup key before the first write in a new format. Read it back and compare before going on.
- If the backup fails, for example because storage is full, do not overwrite the main save. A browser throws `QuotaExceededError`, so catch it. [12]
- Do not let a second failure replace the first backup. Keep the earliest good original, or name the backup by version.
- After writing, read back what you wrote before showing "saved".
- On platforms with files, write a temporary file, flush it, then rename it over the old one. Rename is normally the step that cannot be left half done. Check this on each platform.
- In a browser, two tabs can share one save. Read again and merge just before writing: keep the union of cleared levels and the better time.

## Planning the rollback

Open the loader of the build that is live now and trace what it does with the new format. There are three common answers:

| What the live build does | Safe plan |
|---|---|
| Ignores unknown versions and does not write | Roll back freely. Players miss new progress until the fix |
| Resets and writes | First ship a small release that leaves newer versions alone. Release the new format after most players have it |
| Cannot be changed | Write the new format to a new key and leave the old key untouched |

This is the usual expand, then contract order: first ship code that can read both, then write the new format, and only later remove the old path. State what a player loses in each case. "Revert the commit" is not a rollback plan when data has changed.

## Fixtures to keep

Keep one real example of every shipped version, plus: truncated text, an empty string, `null`, a wrong type in one field, a value outside its range, a newer version with an unknown field, and a level that no longer exists. Record the expected result beside each one.

For every fixture, test four things:

1. The result matches the expected save.
2. Loading twice gives the same result.
3. The original text still exists after loading and after the next write.
4. The same is true when every storage write throws.

The third and fourth find the bugs that lose players' progress. Remove a safeguard on purpose once to confirm that the test fails.
