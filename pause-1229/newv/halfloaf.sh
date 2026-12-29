#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad; H=/home/user/game-studio/project/environment/kitewake; cd $S/newv; export T=
./bundle.sh sunday1 ladle1 shrug1 longbreath1
export SUN=-0.62,-0.6,-0.6
./v.sh $H/sunday-house/new-look/sunday_house.glb $PWD/su_shade.png 11,7,-14,0,2.8,0,34 near 9
for d in 40 100 300; do SIZE=600x400 ./v.sh $H/sunday-house/new-look/sunday_house.glb $PWD/su_${d}_near.png $(python3 -c "d=$d;print(f'{d*.55:.1f},{d*.25:.1f},{d*.8:.1f},0,3,0,{1400/d*.8:.1f}')") near 9; done
SIZE=600x400 ./v.sh $H/sunday-house/new-look/sunday_house.glb $PWD/su_100_far.png 55,25,80,0,3,0,11.2 far 9
echo jobA-done
