#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad; T=${T-$S/turn.sh}; H=/home/user/game-studio/project/environment/kitewake/sunday-house/new-look; export SUN=-0.62,-0.6,-0.6; cd $S/newv
$T $S/b.sh sunday; $T $S/b.sh sunday sunday_long
R=$H/sunday_low.glb@-15@0@0@25,$H/sunday_tall.glb@-7@0@0@25,$H/sunday_long.glb@2.5@0@0@-15,$H/sunday_house.glb@15@0@-2@-35
for f in near far; do SIZE=1500x620 $T ./v.sh $R $PWD/sunday_$f.png 1,9,40,1,3,0,24 $f 9; done
$T ./v.sh $H/sunday_house.glb $PWD/su1.png 13,6,16,1,2.6,0,40 near 9; ls -la sunday_*.png su1.png
