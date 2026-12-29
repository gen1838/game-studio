S=/tmp/claude-0/s/599889995537/scratchpad; $S/blender/v/bin/python $S/props/cols2.py 2>/dev/null | grep "^C"
cd $S/props/soft; MODELS=/home/user/game-studio/project/props/kitewake/new-look/models SIZE=1200x675 timeout 560 node run.mjs props $PWD/out 2>&1 | grep -i "error\|exit \|broken" | cut -c1-200
