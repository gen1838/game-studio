# Houses of Ladle, new look

`ladle_house`, `ladle_low`, `ladle_tall`, `ladle_shop` (.glb), each with its `far_` model inside. Names, origins, sizes and marks are those of the old files one folder up.
One material `kinds`, kind number in UV.x (4 wood, 5 stone, 9 metal, 12 clay, 13 glow, 15 squared stone courses), colours in the corners, no pictures. The island's wall and roof colours must not tint them.
Kind 15 needs UV.y: metres along the wall. The courses themselves are drawn by the shader (`so_courses`, by art); without it the walls are plain.

Triangles near/far: 9,935/498, 2,580/250, 2,804/270, 2,661/230.

Rebuild: `python-with-bpy build.py -x`. Colours are at the top of `build.py`; the method is in `../../harbour-house/new-look/turn.py`. `view.png` shows the approved picture, near and far.
