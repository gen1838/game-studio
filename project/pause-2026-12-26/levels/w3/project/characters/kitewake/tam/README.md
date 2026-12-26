# Tam, game model

Made after `project/kitewake/new-designs/tam-turnaround-gemini.png` (front, side, back; the owner has not commented on it yet) and the approved picture `tam-final-gemini.png` (length of the scarf), by the rules in `project/kitewake/look-anime.md`. By `characters`.

| File | What it is |
|---|---|
| `tam_pilot.glb` | For the kite: flying pose, no bones. Objects `pilot`, `head`, `scarf`, `bell`, empties `grip_l`, `grip_r` (1.0 m apart), far version `far_pilot`, `far_head`, `far_scarf` |
| `tam.glb` | For the harbour: 32 bones with Godot's humanoid names, one-frame actions `stand`, `hang`, `afraid` |
| `tam.blend` | The same with bones, to open in Blender |
| `beside-approved.png` | The turnaround and the model in pairs: front, side, back, in the game's own ink and light. The scarf is shown blown aside, cut off by the frame |
| `heads-beside-turnaround.png` | Heads only: pictures above, model below. Front, side, back, three-quarter |
| `tam_face_calm.png`, `_grin`, `_afraid` | 512 x 512 face pictures. Swap the picture of material `face` to change her expression |

18,866 triangles near, 1,481 far. She wears a leather harness and hangs under kite 1 with bent arms (`under-kite-1.png`, from the viewer of the game). The hair follows the real skull (`../crewhair.py`): one body, broad locks and curl ends; the headband lies on it. A further pass on volume and curls is ordered.

Measured against the turnaround: head to body, shoulders, sleeves, chest, waist, hem, hips, legs, boots and the scarf round the neck are within 3 percent. Her curls follow the outline of the picture, not each curl.

## Waiting for the owner

`candidates/` holds two flying files, neither is in the game: `tam_pilot_new_head.glb` and `tam_pilot_old_head.glb`. Both have the level pose (hands 0.65 m apart), the short scarf, the small hip bag and the bow of one cloth. Pictures: `tam-for-owner.png`. The files and scripts of the table above are still the old ones.

New head only: a blink needs the picture `candidates/tam_face_blink.png` and the shape key `blink` at 1, together. The key alone smears the lid, the picture alone lies on an open eye. `python3 check_blink.py <glb or gd files>` ends with 1 if only one of the two is used.

## Change something and rebuild

1. `python3 look.py` counts triangles and names any part that is not closed. Needs numpy.
2. `python3 facepaint.py` paints the faces. Needs numpy and Pillow, as does step 4.
3. `python3 data.py`, then `<python with bpy 5.3> build.py <folder> --far` writes both glb files and the .blend. With `--still` instead of `--far` it writes `tam_still.glb` (standing) and `tam_turn.glb` (arms out, like the turnaround), only for looking at her with the game's ink.
4. `python3 portrait.py <folder>` draws `tam.png` and `tam-afraid.png` for `kitewake/faces/`.
5. `python3 check.py <file.glb>` reads a finished file without Blender.

Body, clothes, colours and joints are in `shape.py`. Face, hair and headband are in `headshape.py`, poses in `posing.py`.

## Not final

- The far version is an automatic reduction.
- The actions hold one pose each. Movement belongs to `animation`.

## Rights

All shapes and pictures are made by these scripts for this game. No scan, no photo, no real person. Proportions were compared with a MakeHuman body (CC0); nothing of it is in the files.
The older drawings `../tam*.svg` and `../export/tam*.png` show the earlier design. Do not copy them to `kitewake/faces/` again.
