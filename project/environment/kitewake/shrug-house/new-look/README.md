# Houses of Shrug, new look

`shrug_house`, `shrug_low`, `shrug_tall`, `shrug_wide` (.glb), each with its `far_` model inside. Names, origins, sizes and marks are those of the old files one folder up.
One material `kinds`, kind number in UV.x (4 wood, 5 stone, 9 metal, 12 clay), colours in the corners, no pictures. The island's wall and roof colours must not tint them.

Triangles near/far: 9,219/580, 2,656/260, 2,738/260, 2,606/260.

Changed against the approved picture: the copper water pipe is thin brass, because copper belongs to Doorstep only.

Rebuild: `python-with-bpy build.py -x`. Colours are at the top of `build.py`; the method is in `../../harbour-house/new-look/turn.py`. `view.png` shows near and far.
