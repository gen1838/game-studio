cd /home/user/game-studio/tests/kitewake
until grep -q DONE /tmp/claude-0/s/599889995537/scratchpad/q3.txt; do sleep 2; done
./play-own.sh 36_dives 1280x720 wa
./play-own.sh 09_landing 1280x720 fr1
./play-own.sh 13_settings 1280x720 wb
./play-own.sh 14_resize 1280x720 wc
FPS=10 ./play-own.sh 37_first_seconds 640x360 wd
echo Q5 DONE
