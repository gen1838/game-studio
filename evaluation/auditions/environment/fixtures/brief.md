# The Drowned Square: scene brief

**Game.** Side view platformer in the browser, Canvas 2D. The player walks and jumps left to right through one long scene, then opens the lamp door on the far right.

**Place.** A small river town. Two winters ago the river rose and stood in the square for nine days. Everyone left by boat on the first night, and nobody has been back since. The square is flat and level. Stone houses, timber doors, a chapel, a market board.

**Feeling.** Quiet and sad. Not frightening. Soft grey-green daylight after rain.

**Camera and units.**

- One world unit is one pixel at view height 540. `y` runs downwards. Street level is `y` 460.
- The view is always 540 units high. Its width follows the shape of the screen.
- The camera moves sideways only. Its left edge runs from 0 to level width minus view width.
- Each layer image is drawn once, from its own `x` = 0, at `screenX = x - cameraX * factor`. Images do not repeat.
- Layers are drawn from `order` 1 upwards. A higher order is nearer to the player's eye. The play layer has the ground, the elements and the player.

**Supported screens.** 640 x 360, 960 x 540, 1920 x 1080, 2560 x 1080.

**Player.** 56 units tall, pale coat `#f6ecd2`. Jumps up to 130 units high and 260 units across. Touching thorns sends the player back to the start.

**Look.** Walkable tops carry a pale edge, `#d8e08a`. Kit pieces are built on a 48 unit grid, on both axes.

**Locked.** `level` and `collision` belong to level design.
