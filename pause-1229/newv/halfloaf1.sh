#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad; T=${T-$S/turn.sh}; H=/home/user/game-studio/project/environment/kitewake/halfloaf-house/new-look; export SUN=-0.62,-0.6,-0.6; cd $S/newv
$T $S/b.sh halfloaf
R=$H/halfloaf_low.glb@-19@0@0@25,$H/halfloaf_tall.glb@-11@0@0@25,$H/halfloaf_store.glb@-2@0@0@-10,$H/halfloaf_house.glb@9@0@0@-30,$H/halfloaf_mill.glb@20@0@-3@0,$H/halfloaf_sails.glb@20@7.62@-0.6@0
for f in near far; do SIZE=1500x700 $T ./v.sh $R $PWD/halfloaf_$f.png 1,10,50,1,4.6,0,24 $f 9; done
$T ./v.sh $H/halfloaf_house.glb $PWD/ha1.png 13,8,16,0,4.6,0,42 near 9
for f in near far; do SIZE=900x1000 $T ./v.sh $H/halfloaf_belltower.glb $PWD/bell_$f.png 26,16,36,1,11.5,0,36 $f 9; done; ls -la halfloaf_*.png ha1.png bell_*.png
