cd /home/user/game-studio/tests/kitewake
FPS=10 ./play-p4.sh 45_cover_full 1280x720 c1
./play-p4.sh 43_skips_lesson 1280x720 s1
for c in right left stay up down; do QA_CASE=$c ./play-p4.sh 44_first_volley 1280x720 v$(echo $c | cut -c1 | tr rlsud abcde) _$c; done
QA_STYLE=mouse QA_OLD=1 ./play-p4.sh 40_evening 1280x720 o1 _old_mouse
echo R1 DONE
