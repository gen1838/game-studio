#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad; T=${T-$S/turn.sh}; H=/home/user/game-studio/project/environment/kitewake/tower/new-look; export SUN=-0.62,-0.6,-0.6; cd $S/newv
$T timeout 110 $S/blender/v/bin/python $H/build.py -x 2>&1 | grep -E "near|Error|line"
for f in near far; do SIZE=1000x900 $T ./v.sh $H/tower.glb@-13@0@0@20,$H/shrug_tower.glb@13@0@0@20 $PWD/tower_$f.png 0,26,88,0,18.5,0,30 $f 9; done; ls -la tower_*.png
