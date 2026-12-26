# Houses of Mind the Goat

After `project/kitewake/new-designs/house-mindthegoat-gemini.jpg`. `view.png`: picture and model side by side, overlay, back, door side enlarged, row houses. `doors-beside-approved.png`: the door side alone.

| File | Near | Far | What |
|---|---|---|---|
| `goat_house.glb` | 3,494 | 488 | the house on stilts with deck and ladder, as drawn |
| `goat_low.glb` | 1,236 | 228 | low row house |
| `goat_tall.glb` | 1,332 | 276 | two floors |
| `goat_store.glb` | 1,368 | 252 | wool store, wide door below the eave |

- Island colours: wall `#ffffff`, roof `#a89886`. The wall colour stays white: `timber.png` holds red stones, boards and timber in their own colours, and a tint would spoil one of them.
- Origin on the ground under the middle. Main house: 0 is the foot of the ladder; its stilts go 2 m down, the ones of the row houses 8 m. In the picture the ground rises to the left, up to 1.7 m under the left stilt.
- `goat.py` builds the main house, `goat_row.py` the others, `wood.py` has what they share (timbers, shingle roof, windows), `pictures.py` paints `timber.png` and `shingle.png`. Nothing here uses `worn.png`.
- Every shingle is a piece of its own. Stones, boards and grain are painted.
- The front gable has darker tones of its own (`GABLE`), as on Sunday and Ladle.
- `MARKS` in `goat.py` lists the loose things for props, with places and sizes. The ropes round the stilts belong to the fleece lines.
