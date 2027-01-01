cd /home/user/game-studio/tests/kitewake; S=/tmp/claude-0/s/599889995537/scratchpad
until grep -q "R2 DONE" $S/r2.txt; do sleep 3; done
QA_FINE=2 ./play-p4.sh 46_fight_keys 1280x720 vf _fine2
QA_STYLE=keys QA_FINE=2 ./play-p4.sh 40_evening 1280x720 k1 _keys
QA_FROM=2 QA_STYLE=pad ./play-p4.sh 40_evening 1280x720 f2 _from2_pad
QA_FINE=2 ./play-p4.sh 46_fight_keys 1280x720 vg _fine2b
./play-p4.sh 36_dives 1280x720 L2
FPS=10 ./play-p4.sh 37_first_seconds 640x360 vh
echo R4 DONE
