#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad; H=/home/user/game-studio/project/environment/kitewake; cd $S/newv; export T=
python3 courses.py
./bundle.sh sunday1 ladle1 shrug1 halfloaf1 goat1 longbreath1
export SUN=-0.62,-0.6,-0.6
./v.sh $H/sunday-house/new-look/sunday_house.glb $PWD/su_shade.png 11,7,-14,0,2.8,0,34 near 9
for d in 40 100; do for k in near far; do SIZE=600x400 ./v.sh $H/sunday-house/new-look/sunday_house.glb $PWD/su_${d}_$k.png $(python3 -c "d=$d;print(f'{d*.55:.1f},{d*.25:.1f},{d*.8:.1f},0,3,0,{1400/d*.8:.1f}')") $k 9; done; done
echo all-done
/tmp/claude-0/s/599889995537/scratchpad/blender/v/bin/python $H/tower/new-look/wax.py -p $PWD 2>&1 | grep -iE "near|error|line"
TAM=/home/user/game-studio/kitewake/look/models/tam_pilot.glb
SIZE=1200x1200 ./v.sh $PWD/wax_preview.glb,$H/harbour-house/new-look/harbour_house.glb@-17@0@0@0,$TAM@-1.5@0@9@0 $PWD/wax1.png 14,9,46,-5,12,0,40 near 9
./v.sh $PWD/wax_preview.glb,$TAM@-1.2@0@8.2@0 $PWD/wax2.png 9,5,20,0,3.6,0,42 near 9
./v.sh $PWD/wax_preview.glb $PWD/wax3.png -14,6,16,0,4,0,42 near 9
./v.sh $PWD/wax_preview.glb $PWD/wax_far.png 26,12,48,0,12,0,40 far 9
echo wax-done
