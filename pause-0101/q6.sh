cd /home/user/game-studio/tests/kitewake
until grep -q DONE /tmp/claude-0/s/599889995537/scratchpad/q4.txt; do sleep 2; done
./play-own.sh 21_places 1280x720 we
./play-own.sh 10_lose_three 1280x720 wf
./play-own.sh 11_gentle_yes 1280x720 wg
./play-own.sh 16_pause_in_fight 1280x720 wh
./play-own.sh 18_flight2_badly 1280x720 wi
./play-own.sh 31_fight_badly 1280x720 wj
./play-own.sh 33_fight_best 1280x720 wk
echo Q6 DONE
