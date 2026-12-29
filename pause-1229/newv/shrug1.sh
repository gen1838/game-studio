#!/bin/bash
# build Shrug, then near and far pictures; one step per call of turn.sh, so others get in
S=/tmp/claude-0/s/599889995537/scratchpad; T=${T-$S/turn.sh}; H=/home/user/game-studio/project/environment/kitewake/shrug-house/new-look; export SUN=-0.62,-0.6,-0.6; cd $S/newv
$T $S/b.sh shrug
R=$H/shrug_low.glb@-13@0@0@25,$H/shrug_tall.glb@-4@0@0@25,$H/shrug_wide.glb@4.5@0@0@-20,$H/shrug_house.glb@15@0@0@-25
for f in near far; do SIZE=1500x620 $T ./v.sh $R $PWD/shrug_$f.png 1,9,38,1,3,0,24 $f 9; done
$T ./v.sh $H/shrug_house.glb $PWD/s1.png 12,5.5,14,0,2.6,0,40 near 9
ls -la shrug_near.png shrug_far.png s1.png
