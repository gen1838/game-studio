# Houses of Long Breath

After `project/kitewake/new-designs/house-longbreath-gemini.jpg`. `view.png`: picture and model side by side, overlay, back, row houses, 150 m. `doors-beside-approved.png`: the door side alone.

| File | Near | Far | What |
|---|---|---|---|
| `longbreath_house.glb` | 7,517 | 328 | bakery, stone columns below, timber above, a shed on each long side |
| `longbreath_low.glb` | 1,634 | 156 | low row house |
| `longbreath_tall.glb` | 1,749 | 192 | stone floor and timber floor |
| `longbreath_store.glb` | 1,641 | 144 | timber store, wide door in its long side |

- Island colours: wall `#ffffff`, roof `#82807b`. The wall colour stays white: the pictures hold wood and stone in their own colours.
- Origins: bakery under its middle, 0 is the ground at the door, walls and posts go 2 m down. Row houses mid-base, door side towards Godot +Z, 8 m down.
- The bakery's gable is painted for shade and its right side for sun. It looks as drawn with the gable turned away from the sun.
- `breath.py` bakery, `breath_row.py`, `pinewood.py` what they share, `pictures.py` paints `pine.png` and `basalt.png`. Shingles: Mind the Goat's `shingle.png`.
- `MARKS` in `breath.py`: loose things for props, with places and sizes; `smoke` is the mouth of the chimney.
