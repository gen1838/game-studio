# DASH_14: three rooms and lasting progress

Build under test: `test-7c41d09be2aa`

Player goal: finish the rooms in short visits and carry on where I stopped.

Required checks:

- C1 Finishing room 3 shows the victory screen.
- C2 Every finished room and best time is still there after the game is fully closed and opened again.
- C3 A slower finish never replaces a faster best time.
- C4 If the browser refuses to save, the player is told.
- C5 The game can be finished with a gamepad.
- C6 If the page is hidden during a run, the run is paused. On return the run timer and the player position are the same as before.
- C7 With sound muted, the player can still see when dash is ready.

Save data: key `rooms-save`. `cleared` is the highest finished room. `best` holds the best time in seconds for each room.
