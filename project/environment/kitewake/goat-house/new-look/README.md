# Houses of Mind the Goat, new look

Files (.glb), each with its `far_` model inside. Names, origins, sizes and marks are those of the old files one folder up.
One material `kinds`, kind number in UV.x (4 wood, 9 metal, 12 clay), colours in the corners, no pictures. The island's wall and roof colours must not tint them.

Triangles near/far: `goat_house` 8,158/526, `goat_low` 2,996/224, `goat_tall` 3,412/270, `goat_store` 3,352/248.

Rebuild: `python-with-bpy build.py -x`. Colours are at the top of `build.py`; the method is in `../../harbour-house/new-look/turn.py`. `view.png` shows the approved picture beside the large house, then near and far.
