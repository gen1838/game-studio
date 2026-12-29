# Houses of Mind the Goat, new look

Files (.glb), each with its `far_` model inside. Names, origins, sizes and marks are those of the old files one folder up.
One material `kinds`, kind number in UV.x (4 wood, 9 metal, 12 clay), colours in the corners, no pictures. The island's wall and roof colours must not tint them.

Triangles near/far: `goat_house` 9,362/550, `goat_low` 2,998/248, `goat_tall` 3,333/302, `goat_store` 3,252/272.

Rebuild: `python-with-bpy build.py -x`. Colours are at the top of `build.py`; the method is in `../../harbour-house/new-look/turn.py`. `view.png` shows the approved picture beside the large house, then near and far.
