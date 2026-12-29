# Houses of Halfloaf, new look

Files (.glb), each with its `far_` model inside. Names, origins, sizes and marks are those of the old files one folder up.
One material `kinds`, kind number in UV.x (0 cloth, 4 wood, 5 stone, 6 leaf, 9 metal, 12 clay), colours in the corners, no pictures. The island's wall and roof colours must not tint them.

Triangles near/far: `halfloaf_house` 10,076/604, `halfloaf_low` 2,394/230, `halfloaf_tall` 2,812/296, `halfloaf_store` 2,310/252, `halfloaf_mill` 2,270/231, `halfloaf_sails` 784/244, `halfloaf_belltower` 9,824/657.

The three small houses are cream (`CREAM` in `build.py`), lighter than the approved drawing, so that the town stays a bright band from 300 m; granary, mill and bell tower keep the ochre of the drawing. The owner has not decided on the cream yet.
`halfloaf_sails` turns about its own origin; the mark `sails` of the mill says where it belongs.

Rebuild: `python-with-bpy build.py -x`. Colours are at the top of `build.py`; the method is in `../../harbour-house/new-look/turn.py`. `view.png` shows the approved picture beside the large house, then near and far.
