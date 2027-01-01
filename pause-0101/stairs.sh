S=/tmp/claude-0/s/599889995537/scratchpad; cd /home/user/game-studio/kitewake
timeout 1500 node tools/test.mjs --own kitewake/sky,kitewake/look,kitewake/look/effects,kitewake/props --only test_stairs,test_letter > $S/stairs.txt 2>&1; echo "exit $?" >> $S/stairs.txt
