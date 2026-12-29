#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad; T=${T-$S/turn.sh}; H=/home/user/game-studio/project/environment/kitewake/ladle-house/new-look; export SUN=-0.62,-0.6,-0.6; cd $S/newv
$T $S/b.sh ladle
R=$H/ladle_low.glb@-15@0@0@25,$H/ladle_tall.glb@-7@0@0@25,$H/ladle_shop.glb@2.5@0@0@-15,$H/ladle_house.glb@15@0@-2@-30
for f in near far; do SIZE=1500x620 $T ./v.sh $R $PWD/ladle_$f.png 1,9,40,1,3,0,24 $f 9; done
$T ./v.sh $H/ladle_house.glb $PWD/la1.png 9,5,17,0,2.6,0,40 near 9; ls -la ladle_*.png la1.png
