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

## Waiting for the owner

`candidates/` holds Barnaby with new clothes, not in the game: `barnaby.glb`, `barnaby_pilot.glb` and their scripts. Picture: `clothes-beside-approved.png`. The files above are still the old ones. His face and hair are unchanged; they wait for the owner's yes on Tam.
`python3 cross.py 9` in that folder checks that no layer of the clothes comes through another one, in the poses and between them. It ends with 1 if one does.
It still ends with 1 today: in 2 of 36 steps, between two poses, the arm presses about 1 mm through the front edge of an arm hole.
