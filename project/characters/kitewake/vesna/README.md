# Vesna, game model

Waiting for the owner. Not in the game. After `project/kitewake/new-designs/vesna-gemini.png` and `vesna-caught-gemini.jpg`; the pictures win. Owner's sheet: `vesna-for-the-owner.png`.

- `vesna_pilot.glb`: kite pose, no bones, without the pot. Objects `pilot`, `head`, `far_pilot`, `far_head`, empties `grip_l`, `grip_r`, 0.65 m apart. Origin between the hips.
- `vesna.glb`: with bones; poses `stand`, `hang`, `caught`. The pot is its own object `pot`, held by `LeftHand`.
- `vesna_face_calm.png`, `vesna_face_caught.png`: the two faces, 1024 px.

Where it comes from:
- Projected from the drawing: the caught face.
- Traced: calm face, hair line, strands and lights on the drawn side, bun outline, loose strands, earring, goat brooch, collar wings. The folds and shades on the front of the coat and on both sleeves, and the nose line, are traced too. Coat, hem, boots and pot are measured on the calm picture.
- Own reading: back of the head and of the bun, back of the coat with its seam and folds, the folds at her right side, the underside of the chin, the front behind the pot, the hidden parts of the legs, the pose under the kite.

Rebuild:
- `python3 vface.py`: the two faces.
- `python3 emblems.py`: brooch and wings, only if the picture changes.
- `python3 vesna.py parts`, then Blender's Python with `build.py out --far`.
- `python3 cross.py 9`: no layer of the clothes may come through another, in the poses and between them.
- `python3 hairclothes.py`: the same for the hair against the clothes.
- `python3 holes.py vesna`: no hole in the clothes in any flying pose, from behind, above and below, also with the legs swung.
- `python3 lining.py`: the lining of the coat does not come through the cloth round the collar (limit 40 pixels in the closest view; now at most 20). Lining seen from inside, through the slit of the collar, is only told.

29,342 triangles near with the pot (27,862 without), 3,984 far. The far version is made part by part, so no layer comes through another. Height 1.77 m with the bun. A rebuild gives the same files; in `vesna.glb` two bones with equal hold can swap places at a few corners, which changes nothing.

Folds are thin painted sheets cut out of the cloth itself (`paint` in `vesna.py`), so they follow it in every pose. The nose line is a ribbon before the nose, not in the face pictures, so that it stays a line from the side.

The scripts use Tam's part makers, copied into `base/`.
