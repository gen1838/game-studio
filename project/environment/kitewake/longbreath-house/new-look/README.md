# Houses of Long Breath, new look

Files (.glb), each with its `far_` model inside. Names, origins, sizes and marks are those of the old files one folder up.
One material `kinds`, kind number in UV.x (4 wood, 5 stone, 8 plaster, 9 metal, 12 clay, 13 glow, 14 rubble courses), colours in the corners, no pictures. The island's wall and roof colours must not tint them.
Kinds 14 and 15 need UV.y: metres along the wall. The courses themselves are drawn by the shader (`so_courses`, by art); without it these walls are plain.

Triangles near/far: `longbreath_house` 8,918/394, `longbreath_low` 2,812/210, `longbreath_tall` 3,215/244, `longbreath_store` 2,771/180, `longbreath_low_b` 2,812/210, `longbreath_tall_b` 3,215/248, `longbreath_store_b` 2,771/180.

The thin snow lines and flecks belong to the houses; snow on the ground is laid by the island. The `_b` houses are the same with the snow field on the other roof side, for places where the wind comes from there.

Rebuild: `python-with-bpy build.py -x`. Colours are at the top of `build.py`; the method is in `../../harbour-house/new-look/turn.py`. `view.png` shows the approved picture beside the large house, then near and far.
