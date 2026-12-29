# Houses of Sunday, new look

Files (.glb), each with its `far_` model inside. Names, origins, sizes and marks are those of the old files one folder up.
One material `kinds`, kind number in UV.x (4 wood, 5 stone, 8 plaster, 9 metal, 12 clay, 14 rubble courses), colours in the corners, no pictures. The island's wall and roof colours must not tint them.
Kinds 14 and 15 need UV.y: metres along the wall. The courses themselves are drawn by the shader (`so_courses`, by art); without it these walls are plain.

Triangles near/far: `sunday_house` 7,879/460, `sunday_low` 2,330/200, `sunday_tall` 2,682/226, `sunday_long` 2,440/220.

The roof slates are kind 12, so that they keep their colour; moss is a few greener slates.

Rebuild: `python-with-bpy build.py -x`. Colours are at the top of `build.py`; the method is in `../../harbour-house/new-look/turn.py`. `view.png` shows the approved picture beside the large house, then near and far.
