#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad; H=/home/user/game-studio/project/environment/kitewake; cd $S/newv; export T=
./bundle.sh longbreath1 sunday1 ladle1
export SUN=-0.62,-0.6,-0.6; G=$H/sunday-house/new-look/sunday_house.glb
for d in 40 100 300; do for k in near far; do ./v.sh $G $PWD/d_${d}_$k.png $(python3 -c "d=$d;print(f'{d*.55:.1f},{d*.25:.1f},{d*.8:.1f},0,3,0,60')") $k 9; ./v.sh $G $PWD/e_${d}_$k.png $(python3 -c "d=$d;print(f'{-d*.7:.1f},{d*.35:.1f},{d*.62:.1f},0,3,0,60')") $k 9; done; done
echo jobC-done
