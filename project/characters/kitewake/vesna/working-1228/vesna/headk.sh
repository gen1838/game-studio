# full build and pictures in the game's look; run in the background. "shots": pictures only
cd /tmp/claude-0/s/599889995537/scratchpad/vesna; B=../blender/v/bin/python; T=../godot-k/tamtest; mkdir -p out outl
[ "$1" = shots ] || { bash sync.sh; rm -f parts.pkl; python3 vesna.py parts || exit 1; rm -f ../godot-k/shots/*
FACE=caught $B build.py outl --still >outl/log 2>&1 || exit 2; $B build.py out --still >out/log 2>&1 || exit 2; $B build.py out --far 2>&1 | grep -E "grips|rror|pose"
rm -f $T/p_*; cp out/vesna_turn.glb $T/p_turn.glb; cp outl/vesna_turn.glb $T/p_turnlost.glb; cp outl/vesna_caught.glb $T/p_lost.glb; cp out/vesna_still.glb $T/p_still.glb; cp out/vesna_pilot.glb $T/p_pilot.glb; }
python3 ../headsv.py; cd ../godot-k; ./run.sh pack; bash run2.sh res://tamtest/cv.tscn --shots=$PWD/shots 2>&1 | grep -iE "error" | head -5; ./run.sh res://tamtest/h.tscn --shots=$PWD/shots 2>&1 | grep -iE "error" | head -5; ls -la shots | head -30
