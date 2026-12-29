#!/bin/bash
# b.sh island [names]
timeout 110 /tmp/claude-0/s/599889995537/scratchpad/blender/v/bin/python /home/user/game-studio/project/environment/kitewake/$1-house/new-look/build.py -x "${@:2}" 2>&1 | grep -E "near|Error|line|error"
