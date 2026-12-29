#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad; T=${T-$S/turn.sh}; H=/home/user/game-studio/project/environment/kitewake/longbreath-house/new-look; export SUN=-0.62,-0.6,-0.6; cd $S/newv
$T $S/b.sh longbreath
R=$H/longbreath_low.glb@-15@0@0@25,$H/longbreath_tall.glb@-7@0@0@25,$H/longbreath_store.glb@2@0@0@-15,$H/longbreath_house.glb@13@0@0@-30
for f in near far; do SIZE=1500x700 $T ./v.sh $R $PWD/longbreath_$f.png 0,9,42,0,4,0,25 $f 9; done
$T ./v.sh $H/longbreath_house.glb $PWD/lo1.png 12,7,15,0,4.2,0,42 near 9; ls -la longbreath_*.png lo1.png
