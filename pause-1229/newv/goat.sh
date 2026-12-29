#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad; H=/home/user/game-studio/project/environment/kitewake; cd $S/newv; export T=
./bundle.sh halfloaf1 goat1
export SUN=-0.62,-0.6,-0.6
$S/blender/v/bin/python $H/tower/new-look/wax.py -p $PWD 2>&1 | grep -E "near|Error|line"
TAM=/home/user/game-studio/kitewake/look/models/tam_pilot.glb
SIZE=1200x1200 ./v.sh $PWD/wax_preview.glb,$H/harbour-house/new-look/harbour_house.glb@-17@0@0@0,$TAM@-1.5@0@9@0 $PWD/wax1.png 14,9,46,-5,12,0,40 near 9
./v.sh $PWD/wax_preview.glb,$TAM@-1.2@0@8.2@0 $PWD/wax2.png 9,5,20,0,3.6,0,42 near 9
./v.sh $PWD/wax_preview.glb $PWD/wax3.png -14,6,16,0,4,0,42 near 9
echo jobB-done
