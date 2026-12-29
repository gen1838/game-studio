#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad; T=${T-$S/turn.sh}; H=/home/user/game-studio/project/environment/kitewake/goat-house/new-look; export SUN=-0.62,-0.6,-0.6; cd $S/newv
$T $S/b.sh goat
R=$H/goat_low.glb@-15@0@0@25,$H/goat_tall.glb@-7@0@0@25,$H/goat_store.glb@2.5@0@0@-15,$H/goat_house.glb@14@0@0@-30
for f in near far; do SIZE=1500x620 $T ./v.sh $R $PWD/goat_$f.png 0,8,40,0,3.6,0,24 $f 9; done
$T ./v.sh $H/goat_house.glb $PWD/go1.png 11,6,12,0,3.4,0,42 near 9; ls -la goat_*.png go1.png
