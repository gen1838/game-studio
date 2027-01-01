cd /home/user/game-studio/tests/kitewake
QA_FROM=2 QA_STYLE=mouse QA_OLD=1 ./play-p5.sh 40_evening 1280x720 f6 _old_mouse
FPS=10 ./play-p5.sh 45_cover_full 1280x720 cc
./play-p5.sh 36_dives 1280x720 w8
QA_FINE=2 ./play-p5.sh 46_fight_keys 1280x720 w9
./play-p5.sh 16_pause_in_fight 1280x720 w7
echo Q4 DONE
