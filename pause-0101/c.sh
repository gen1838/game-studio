#!/bin/bash
# c.sh: copy sky and take the cams.json pictures
S=/tmp/claude-0/s/599889995537/scratchpad; C=$S/env_newlook/kitewake; cd /home/user/game-studio/kitewake
cp $S/cams.gd $C/tests/test_zz_cams.gd; cd $C
timeout 600 node $S/cams.mjs test_cams | grep "MIRR\|ERR"
