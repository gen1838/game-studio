# Technical notes for 1.3

**Build.** Build 412 is what we have for both stores. It is approved by both and waiting for a date. Anything newer needs a new submission.

**Stages.** At 5%, 1 player in 20 is offered the update. The rest stay on 1.2.4. A stage can be stopped at any time. Stopping means nobody new is offered 1.3. Those who have it keep it.

**Saves.** 1.3 stores the pantry in a new way. The first time it opens, it rewrites the player's save from format 7 to format 8. Version 1.2.4 reads formats 1 to 7. If it finds a save it does not know, it starts a new kitchen in its place.

**Crashes.** 1.2.4 has 0.6 crashed sessions in 100. The test group on 1.3 had 0.5.

**The event.** It runs from our own server, not from the app. When it opens, a lantern appears on the home screen of every player, whatever version they have. The screens behind it are in 1.3. On 1.2.4 the lantern leads to an empty screen and the game has to be closed. The server has a field, `min_version`, that hides the lantern from older versions. It is empty now. Opening time, closing time and `min_version` can be changed at any time without an update, and the event can be switched off in a minute.

**How fast people update.** Three days after an update is offered to everybody, about 7 players in 10 have it.
