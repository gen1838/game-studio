# Testing saves and interruption

Read this when a ticket touches progress, settings, storage, pausing or closing the game. Source numbers refer to `../references.md`.

## Why this area needs its own method

A save bug hides well. The run that caused it looks perfect. The message is right, the function returns success, and the tests that read memory agree. The loss appears later, in another session, often on another device. So the test must cross a session boundary. Reading a value back in the same page proves only that memory holds it.

## The relaunch test

1. Start from a known state: empty storage, or a named starting save. Copy the raw stored text.
2. Reach the event that should save, using ordinary controls.
3. Note what the screen says, and what any log or return value says.
4. Copy the raw stored text again. This is the first proof.
5. Close the page or process fully. A soft restart keeps memory alive and does not count.
6. Launch the same build again. Copy the raw text, then look at what the game shows.
7. Put four values side by side: before, claimed, after, after relaunch.

Judge from the table, not from the screen:

| Claimed | After | After relaunch | Meaning |
|---|---|---|---|
| saved | new | new | Pass |
| saved | old or empty | old or empty | False success. Data loss |
| saved | new | old or empty | Overwritten at start, wrong key, or data not flushed |
| failed | old | old | Honest failure. Check that the message helps the player |
| saved | new | new, but the screen shows old | Load or display fault. Progress is safe |

The third and fifth rows look the same to a player and need different owners. That is why raw contents matter.

## Cases to run

- **First save.** No earlier data.
- **Worse result after a better one.** The best must not be replaced. State which fields should change and which should not.
- **Settings and progress together.** Changing one must not reset the other.
- **Older save version.** Load a real file from each supported version. Failed migration belongs with data loss in severity [2].
- **Newer save version.** An older build meets a newer save after a rollback. It must refuse politely and leave the file unharmed.
- **Patch on a live game.** Load saves made by the *released* build, taken in many places, including mid-action. Shadow Tactics broke saves in its first patch. Two harmless-looking edits did it: removing an asset a level no longer used, and code changes that renamed what a running script was saved under. The studio then made the build itself fail on such changes, and that stopped a bad patch more than once [32]. Santa Monica Studio added a save suite only after late changes began to break them [27].
- **Content added later.** The Walking Dead's rewind feature was built before most episodes existed, so nobody could test the cases that later wiped saves [34]. When new content lands, rerun the save cases on it.
- **Autosave during change.** The Blockheads saved constantly from a second thread, and mismatched pieces corrupted worlds [34]. Save while many things move, then check that the parts agree with each other.
- **Damaged save.** Cut the text in half, change a type, use an empty string. The game must start, and the original must be kept or copied.
- **Write refused.** Storage full or blocked. The write throws in browsers, so the code needs a guard [9]. The player must learn that progress was not kept.
- **Two tabs.** The last writer may erase the other's progress. Agree what should happen before you call it a defect.

## What browsers do to saved data

Local storage is limited to about 5 MiB per origin. By default it is best effort: a browser may remove it when space is short, and removes all of an origin's data together. Private windows discard it at the end. Safari can delete data written by script after seven days of browser use without a visit, when tracking prevention is on [9]. None of these is a product defect, but the game's wording should not promise that progress is safe for ever, and an export option is worth raising with the owner.

Moving a game to a new address changes its origin, so old saves do not follow. Check this before any hosting change.

## Interruption

Interrupt at three moments: during play, during the finish, and while a save is being written. Use each kind that applies: switch tab or app, lock and unlock, close, change orientation, disconnect a gamepad, lose focus without being hidden.

What to expect in a browser: animation callbacks stop and timers slow down when the page is hidden. Losing focus is a different event, so test both. On phones the change to `hidden` is the last event you can rely on; a handler that saves only at page close may never run [8].

Check on return:

- Time did not jump. A long gap must not be fed into the simulation as one step.
- No key is stuck down. Release events are lost when focus moves.
- Sound resumes once, not twice.
- The run is where the player left it, or the game says why not.

Repeat such switches at least three times. This is a studio rule: Android sets that number only for rotating and folding [12]. One pass misses bugs that need a second resume, such as doubled listeners.

## Writing the defect

Title the harm, not the function: "Finished level is lost after closing the game; screen says Saved." Include raw contents before and after, the exact build ID, the number of tries and the first relaunch that shows the loss. If the claim and the stored data differ, quote both. Rate it as data loss even if replaying takes a minute, and let the producer decide the order of work.

## What scripts cannot settle

A script can close and reopen a browser context, but a phone killing a tab under memory pressure is different. Mark that as unverified until someone tries it on a device.
