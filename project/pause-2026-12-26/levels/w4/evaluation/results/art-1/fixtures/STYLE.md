# Moth Hollow: style rules

A cosy farm seen from straight above, run by moths. The player is a pale moth, #EBEBEB.

1. Grey value = 0.30 R + 0.59 G + 0.11 B, on the picture as the player sees it, from 0 to 255.
2. The player differs from what is around it by at least 30 in grey value, at the busiest moment too.
3. The ripe and spoiled stages of a crop share one outline. They differ by at least 30 in grey value whenever the
   crop can be picked. Fernroot can be picked at any time of day.
4. Ripe is the warm one, spoiled the cool or dull one. Both differ from the soil by at least 15.
5. An effect must be seen. At its densest point it lifts the ground by at least 60.
6. A pixel channel cannot go above 255.

Glowcaps grow in rows in bare soil. The player stands on the soil beside a plant to pick it.
