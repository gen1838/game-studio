cd /home/user/game-studio/project/props/kitewake/new-look; S=/tmp/claude-0/s/599889995537/scratchpad; M=$PWD/models
PROPS_OUT=$M PYTHONDONTWRITEBYTECODE=1 timeout 100 $S/blender/v/bin/python things.py 2>&1 | grep "triangles\|Error\|line " | tail
timeout 110 $S/blender/v/bin/python $S/props/nl.py $S/props/shots/nl_t.png 1280 600 24 0,-5.6,1.6 0,0,.7 46 $M/hive.glb@-1.7@.3@25@1 $M/beehive.glb@-.4@-.2@20@1 $M/barrel.glb@.65@0@0@1 $M/woodpile.glb@1.8@.4@-15@1 $M/rope_coil.glb@2.9@.8@0@1 2>&1 | grep -i "error\|Trace" | grep -v "Draco\|MeshOpt"; true
