# Vesna, game model

Waiting for the owner. Not in the game. After `project/kitewake/new-designs/vesna-gemini.png` and `vesna-caught-gemini.jpg`; the pictures win. Owner's sheet: `vesna-for-the-owner.png`.

- `vesna_pilot.glb`: kite pose, no bones, without the pot. Objects `pilot`, `head`, `far_pilot`, `far_head`, empties `grip_l`, `grip_r`, 0.65 m apart. Origin between the hips.
- `vesna.glb`: with bones; poses `stand`, `hang`, `caught`. The pot is its own object `pot`, held by `LeftHand`.
- `vesna_face_calm.png`, `vesna_face_caught.png`: the two faces, 1024 px.

Where it comes from:
- Projected from the drawing: the caught face.
- Traced: calm face, hair line, strands and lights on the drawn side, bun outline, loose strands, earring, goat brooch, collar wings. Coat, boots and pot are measured on the calm picture.
- Own reading: back of the head and of the bun, back of the coat, the front behind the pot, the hidden parts of the legs, the pose under the kite.

Rebuild:
- `python3 vface.py`: the two faces.
- `python3 emblems.py`: brooch and wings, only if the picture changes.
- `python3 vesna.py parts`, then Blender's Python with `build.py out --far`.
- `python3 cross.py 9`: no layer of the clothes may come through another, in the poses and between them.
- `python3 hairclothes.py`: the same for the hair against the clothes.

29,132 triangles near with the pot (27,652 without), 1,446 far. Height 1.77 m with the bun. A rebuild gives the same files; in `vesna.glb` two bones with equal hold can swap places at a few corners, which changes nothing.

The scripts use Tam's part makers, copied into `base/`.
