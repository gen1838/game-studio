# Doorstep's houses in the new look

`python-with-bpy build.py -x` writes the four models here (or name one). `soft.py`: rounded parts and all colours (top of the file). `houses.py`: small, tall, on stilts; `SPEC` lists windows, stones, worn places and cracks, `CRACKS=False` leaves the cracks out. `harbour.py`: rounds every part of `../hero.py` and gives it new straw. Today's models in the folder above stay as they are.

- Same names, place, size, doors and marks as today's models. Collision does not change.
- One material, `kinds`: `kind` = -1, the number is in UV.x, the colour in the corners. One draw. `-n` writes one material for each kind instead.
- Near models up to 55 m in the new look, far ones beyond. Today's look keeps 150 m.
