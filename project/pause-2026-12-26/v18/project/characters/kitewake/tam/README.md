# Tam, game model

The owner accepted this model, with the tilted bow (told to `characters` by the lead). It is the measure for the rest of the crew. Made by `characters` after `project/kitewake/new-designs/tam-turnaround-gemini.png`, `tam-final-gemini.png` and `tam-afraid-gemini.jpg`, by the rules in `project/kitewake/look-anime.md`.

| File | What it is |
|---|---|
| `tam_pilot.glb` | For the kite: level flying pose, no bones. Objects `pilot`, `head`, `scarf`, `bell`, empties `grip_l`, `grip_r` (0.65 m apart), far version `far_*`, shape key `blink` |
| `tam.glb`, `tam.blend` | For the harbour: bones with Godot's humanoid names, one-frame actions `stand`, `hang`, `afraid` |
| `tam_face_calm.png`, `_grin`, `_afraid`, `_blink` | 1024 x 1024 face pictures. Swap the picture of material `face` to change her expression |
| `tam-for-owner.png` | The sheet that the owner saw |
| `pose-under-kite.png`, `expressions-in-game-look.png`, `head-*.png`, `faces-*.png` | Comparisons in the game's look |
| `candidates/tam_pilot_old_head.glb` | The other version that was offered, not chosen. `candidates/tam_pilot_new_head.glb` has the same bytes as `tam_pilot.glb` |

29,452 triangles near. A blink needs the picture `tam_face_blink.png` and the shape key `blink` at 1, together. The key alone smears the lid, the picture alone lies on an open eye. `python3 check_blink.py <glb or gd files>` ends with 1 if only one of the two is used.

Face: irises and upper lids are projected from the large picture, the other features are traced from the calm drawings. The grin and the closed eyes are our own reading, no picture shows them.

## Change something and rebuild

`<bpy>` is a Python with bpy 5.3. The other steps need numpy and Pillow.

1. `<bpy> hairmesh.py` turns the traced hair outlines of `hairtrace.py` into nets (`hairmesh.pkl`).
2. `python3 facepaint.py` paints the faces.
3. `python3 data.py` collects the parts.
4. `mkdir -p out`, then `<bpy> build.py out --far` writes both glb files and the .blend. With `--still` instead of `--far` it writes standing copies, only for looking at her with the game's ink.
5. `python3 check.py <file.glb>` reads a finished file without Blender. `python3 look.py` counts triangles and names open parts.

Body, clothes, colours and joints: `shape.py`. Head form: `headform.py`. Face, ears, hair, headband and bow: `headshape.py`, `hairform.py`. Poses: `posing.py`.

## Not final

- The far version is an automatic reduction.
- The actions hold one pose each. Movement belongs to `animation`.
- `portrait.py` was not checked with the new head.
- `beside-approved.png`, `heads-beside-turnaround.png` and `under-kite-1.png` show the earlier head and pose.

## Rights

All shapes and pictures are made by these scripts for this game. No scan, no photo, no real person. Proportions were compared with a MakeHuman body (CC0); nothing of it is in the files.
The older drawings `../tam*.svg` and `../export/tam*.png` show the earlier design. Do not copy them to `kitewake/faces/` again.
