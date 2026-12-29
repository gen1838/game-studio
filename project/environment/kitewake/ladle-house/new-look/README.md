# Houses of Ladle, new look

Files (.glb), each with its `far_` model inside. Names, origins, sizes and marks are those of the old files one folder up.
One material `kinds`, kind number in UV.x (4 wood, 5 stone, 9 metal, 12 clay, 13 glow, 15 squared stone courses), colours in the corners, no pictures. The island's wall and roof colours must not tint them.
Kinds 14 and 15 need UV.y: metres along the wall. The courses themselves are drawn by the shader (`so_courses`, by art); without it these walls are plain.

Triangles near/far: `ladle_house` 9,935/498, `ladle_low` 2,580/268, `ladle_tall` 2,804/294, `ladle_shop` 2,661/248.

Rebuild: `python-with-bpy build.py -x`. Colours are at the top of `build.py`; the method is in `../../harbour-house/new-look/turn.py`. `view.png` shows the approved picture beside the large house, then near and far.
