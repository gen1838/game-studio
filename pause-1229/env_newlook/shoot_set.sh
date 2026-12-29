# shoot.sh <kitewake folder> <tag>
sed "s#/tmp/claude-0/s/599889995537/scratchpad/env_newlook/kitewake/tools#$1/tools#; s/640x360/1280x720/" /tmp/claude-0/s/599889995537/scratchpad/new.mjs > /tmp/claude-0/s/599889995537/scratchpad/env_newlook/shoot_$2.mjs
cp /tmp/claude-0/s/599889995537/scratchpad/env_newlook/shots_set.gd $1/tests/test_zz_new.gd; cd $1; SHOT_TAG=$2 timeout 900 node /tmp/claude-0/s/599889995537/scratchpad/env_newlook/shoot_$2.mjs test_look; rm $1/tests/test_zz_new.gd
