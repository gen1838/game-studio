# Wax house of Doorstep (approved by the owner, D51)

`wax_house.glb` with its `far_` model inside. It takes the place of the plain tower on the lower street, at the island's size .72, so the file is 1/.72 larger than the house in the game.
One material `kinds`, kind number in UV.x, colours in the corners, no pictures. The island's wall and roof colours must not tint it. Kind 15 (chimney) needs UV.y, metres along the wall, and art's `so_courses`; without it the chimney is plain.

Origin: middle of the house, ground at 0, front towards +Z in Godot. The mark `steam` is the chimney's mouth: 38.05 m of the file, in the middle.
Triangles near/far: 8,058/835. The far shape leaves out faces that no one can see from outside (`unseen`).

Measures in metres of the file (x left to right, y up, z towards the front):
- house with eaves and the hearth's back: x -7.0 to 6.9, z -8.0 to 8.0, y 0 to 11.4
- chimney foot: x -4.0 to 2.1, z -3.0 to 3.0, y up to 14.4
- chimney: x -2.9 to 2.1, z -2.3 to 2.3, y up to 40.2
- drying rack to x -8.7, wood store to x 8.8 (thin posts), hoist beam to z 9.7

Rebuild: `python-with-bpy wax.py -x`. `-p folder` writes `wax_preview.glb` in the size of the game.
