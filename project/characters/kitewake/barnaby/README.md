# Barnaby, game model

After `project/kitewake/new-designs/barnaby-gemini.png`. The scripts use Tam's part makers in `../tam` and the crew's hair method in `../crewhair.py`. 17,550 triangles near, 1,437 far.

- `barnaby_pilot.glb`: kite pose, no bones. Objects `pilot`, `head`, `far_pilot`, `far_head`, empties `grip_l`, `grip_r`.
- `barnaby.glb`, `barnaby.blend`: with bones; poses `stand`, `hang`, `lost`.
- `barnaby_face_calm.png`, `barnaby_face_lost.png`: the two faces.
- `heads-beside-approved.png`: the head as drawn, front, side, back.
- `close-beside-approved.png`: head and chest, close.
- `beside-approved.png`: the approved picture beside the model in the game's ink.

Rebuild: `python3 barnaby.py faces`, `python3 barnaby.py parts` (numpy, Pillow), then `python build.py out --far` with Blender's Python module.

Height 1.86 m (accepted by the lead). The chain from the watch to the waistcoat is left out.

## Accepted by the owner (D42)

`candidates/` holds the new Barnaby (new head, face, hair and clothes), not in the game: `barnaby.glb`, `barnaby_pilot.glb` and their scripts. Picture: `barnaby-for-the-owner.png`. The files above are still the old ones. 29,938 triangles near, 1,431 far. After D42 only two things changed: the broken ink line above his left ear from behind, and 1,164 triangles fewer, taken where clothes and hair always cover them. `clothes-beside-approved.png` shows an earlier step with the old head.

In `candidates/`, in this order:
- `python3 bform.py`: head form, only if the form changes. It also draws a check picture that needs a crop of the drawing which is not kept here.
- Blender's Python with `bmesh.py`: hair from the traced outlines in `btrace.py`.
- `python3 bface.py`: the two faces, 1024 px, from the pictures in `project/kitewake/new-designs/`.
- `python3 barnaby.py parts`, then Blender's Python with `build.py out --far`. This step alone is enough if only the clothes change.
- `python3 cross.py 9`: no layer of the clothes may come through another, in the poses and between them. Passes. It leaves out the hair.
- `python3 hairclothes.py`: the same for hair against collar, vest and neckerchief, in the three poses and half way between. Passes.

- `thin.py` takes out the hidden triangles while the parts are made; `unseen.pkl` lists the corners that are never seen. Only if the form changes, make it again: `hidden.py`, `hiddenbody.py`, `hiddenhair.py`, `unseen.py`.
- The far version is made from the figure before these two changes, so it is the accepted one.

The grips are 0.65 m apart. The watch chain is in.

`candidates/closed-seat/`: the accepted candidate with the hole below the belt closed (44 triangles more, nothing else changed) and a far version of 3,991 triangles in which every lock and garment is reduced on its own. Its `barnaby.py` and `build.py` replace those in `candidates/` for a rebuild; `python3 holes.py` checks that there is no hole in the clothes in the flying poses, from behind, above and below. Not in the game.
