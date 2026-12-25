# Tam, game model

Made after the approved picture `project/kitewake/new-designs/tam-final-gemini.png`, by the rules in `project/kitewake/look-anime.md`. By `characters`.

| File | What it is |
|---|---|
| `tam_pilot.glb` | For the kite: flying pose, no bones. Objects `pilot`, `head`, `scarf`, `bell`, empties `grip_l`, `grip_r` (1.0 m apart), far version `far_pilot`, `far_head`, `far_scarf` |
| `tam.glb` | For the harbour: 32 bones with Godot's humanoid names, one-frame actions `stand`, `hang`, `afraid` |
| `tam.blend` | The same with bones, to open in Blender |
| `beside-approved.png` | The approved picture, then the model from the front, three-quarter and back, in the game's own ink and light |
| `tam_face_calm.png`, `_grin`, `_afraid` | 512 x 512 face pictures. Swap the picture of material `face` to change her expression |

17,438 triangles near, 1,494 far. 1.70 m tall. 18 big soft locks of hair, three of them with a second tip.

## Change something and rebuild

1. `python3 look.py` counts triangles and names any part that is not closed. Needs numpy.
2. `python3 facepaint.py` paints the faces. Needs numpy and Pillow, as does step 4.
3. `python3 data.py`, then `<python with bpy 5.3> build.py <folder> --far` writes both glb files and the .blend. With `--still` instead of `--far` it writes `tam_still.glb`: standing, scarf in the wind, only for looking at her with the game's ink.
4. `python3 portrait.py <folder>` draws `tam.png` and `tam-afraid.png` for `kitewake/faces/`.
5. `python3 check.py <file.glb>` reads a finished file without Blender.

Body, clothes, colours and joints are in `shape.py`. Face, hair and headband are in `headshape.py`, poses in `posing.py`.

## Not final

- **Her back** is my own design: the lines under `# back` in `hair()`, `band()`, and the back of `jacket()`, `tail()` and `sling()`. Change it when the approved turnaround comes.
- The far version is an automatic reduction.
- The actions hold one pose each. Movement belongs to `animation`.

## Rights

All shapes and pictures are made by these scripts for this game. No scan, no photo, no real person. Proportions were compared with a MakeHuman body (CC0); nothing of it is in the files.
The older drawings `../tam*.svg` and `../export/tam*.png` show the earlier design. Do not copy them to `kitewake/faces/` again.
