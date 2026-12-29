# Houses of Sunday, new look

`sunday_house`, `sunday_low`, `sunday_tall`, `sunday_long` (.glb), each with its `far_` model inside. Names, origins, sizes and marks are those of the old files one folder up.
One material `kinds`, kind number in UV.x (4 wood, 5 stone, 8 plaster, 9 metal, 12 clay), colours in the corners, no pictures. The island's wall and roof colours must not tint them.

Triangles near/far: 8,921/460, 2,742/200, 3,094/226, 2,856/220.

The stones that were drawn in a picture are now corner stones and a few raised stones; the door boards are modelled.

Rebuild: `python-with-bpy build.py -x`. Colours are at the top of `build.py`; the method is in `../../harbour-house/new-look/turn.py`. `view.png` shows near and far.
