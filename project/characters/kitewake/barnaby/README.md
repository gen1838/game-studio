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
