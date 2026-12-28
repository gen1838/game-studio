# Doorstep's houses in the new look

`python-with-bpy build.py -x house_tall` writes the model here. `soft.py`: rounded parts. `houses.py`: the houses. Today's models in the folder above stay as they are.

- Same names, place, size, door and marks as today's model. Collision does not change.
- One material, `kinds`: `kind` = -1, the number is in UV.x, the colour (guide's palette, nothing painted into it) in the corners. One draw. `-n` writes one material for each kind instead.
- Near model up to 55 m in the new look (`reach`), far model beyond; today's look keeps 150 m.
