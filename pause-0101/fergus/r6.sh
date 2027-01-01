cd /tmp/claude-0/s/599889995537/scratchpad/fergus; B=/tmp/claude-0/s/599889995537/scratchpad/blender/v/bin/python
python3 fergus.py parts; $B build.py out --far 2>&1 | grep -E "kB|rror|Trace"|cut -c1-200; $B dump.py 2>&1 | tail -1; python3 farview.py
mkdir -p /home/user/game-studio/project/characters/handover-fergus/model /home/user/game-studio/project/characters/handover-fergus/pictures /home/user/game-studio/project/characters/handover-fergus/source; cp out/fergus_{pilot,still,sorry,rope}.glb /home/user/game-studio/project/characters/handover-fergus/model/; cp fergus-sheet.png /home/user/game-studio/project/characters/handover-fergus/; cp _far.png /home/user/game-studio/project/characters/handover-fergus/pictures/near-above-far-below.png; cp _p_rope.png /home/user/game-studio/project/characters/handover-fergus/pictures/rope.png
cp fergus.py fhead.py fitlayers.py cloth.py toon.py build.py sheet.py cross.py specks.py fit.pkl fergus_face_*.png /home/user/game-studio/project/characters/handover-fergus/source/
cat > /home/user/game-studio/project/characters/handover-fergus/NOTES.txt <<'N'
Hand-over, characters, 1 January 2027: Fergus

SHEET FOR THE OWNER   fergus-sheet.png (drawing left, model right; there is no drawing of him hanging, so that row shows the model twice)

WHAT GOES WHERE (nothing has been copied into kitewake/, nothing tried in the game)
  model/fergus_pilot.glb   -> kitewake/look/models/fergus_pilot.glb   hanging pose, near and far version in one file, grips 0.325 m left and right
  model/fergus_rope.glb    hanging on the rope, letters in his shoes; no bones, near only
  model/fergus_still.glb   standing as drawn; model/fergus_sorry.glb second stance. No bones, near only. Both carry the calm face texture
  source/                  the scripts and the fitted cloth. They also need the shared folder "tam" (shape, posing, clothes and others) beside them

TRIANGLES   kite, near 29,956; far 3,788. Standing 29,984. On the rope 30,268: 268 over the budget of 30,000

CHANGED IN THIS LAST PART
  beard drawn to a point; plait and tie no longer come apart; lens reflections; throat inside the shirt collar; coat edge no longer across the throat;
  loose stitches put back on the cloth; lining of the far version has the colour of the cloth, so that it does not show through in patches

OPEN FAULTS
  1. Cloth is plainer than drawn: no dirt strokes, few creases in trousers, shoes without laces. Left hand stiffer than drawn.
  2. Face a little broader than drawn, lenses clear instead of milky.
  3. Hanging, seen from the side or below: small dark specks on the cloak where the lining comes through, and ragged edges by the shoulder.
  4. cross.py still reports 3 pairs: sleeve through cape (rope, the clearest), shirt with coat, coat with sleeve. None shows in the sheet at the collar.
  5. The pictures are drawn by the studio's own viewer, not by the game. In it spectacles, loose hair and pencil throw no shadow on the face;
     if the game's shadows are fine enough, they will draw lines there. Look at this first in the game.
  6. No rigged file: the cloak is laid separately for each pose and cannot follow bones.
N
ls -R /home/user/game-studio/project/characters/handover-fergus | head -40
