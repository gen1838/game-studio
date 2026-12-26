# RUN-14: Player run and dash

**Goal:** the player can run, dash across the end of the floor, pause and restart.

**Done when**
- One press gives one dash that covers the approved distance.
- The dash indicator and sound can be driven from the events alone.
- Pause and restart work at any moment, including in the middle of a dash.

**Comments**

> **Art:** the new trail looks great with the 24-tick dash.

> **Interface:** I draw the cooldown ring from `state().cooldownTicksLeft`. I play the "not yet" click on `dash_refused`.

> **Audio:** when I test, I often press a hair before the ring is full and nothing happens. Celeste remembers a press for a few frames. Could the dash do that too? It would feel much better.

> **Shell:** wiring is in. I forward every `keydown` and `keyup` for the dash key straight from the browser, and call `frame` from `requestAnimationFrame`. When the player opens the pause menu I call `pause()`. Key events still reach you while the menu is open.
