cd /home/user/game-studio/tests/kitewake; S=/tmp/claude-0/s/599889995537/scratchpad
QA_STYLE=mouse QA_SKILL=quick ./play-p5.sh 49_lesson_skill 1280x720 la _mouse_quick
QA_STYLE=mouse ./play-p5.sh 40_evening 1280x720 n1 _mouse
for c in clumsy slow; do QA_STYLE=mouse QA_SKILL=$c ./play-p5.sh 49_lesson_skill 1280x720 la$c _mouse_$c; done
QA_HIGH=300 ./play-p5.sh 50_barnaby_falls 1280x720 w1 _clear
QA_HIGH=8 ./play-p5.sh 50_barnaby_falls 1280x720 w2 _cloud
QA_HIGH=300 QA_CALM=1 ./play-p5.sh 50_barnaby_falls 1280x720 w3 _clear_calm
QA_HIGH=8 QA_CALM=1 ./play-p5.sh 50_barnaby_falls 1280x720 w4 _cloud_calm
./play-p5.sh 47_retries 1280x720 w5
bash $S/exe5.sh
./play-p5.sh 48_second_start 1280x720 n1 _all_won
./play-p5.sh 11_gentle_yes 1280x720 w6
for c in s_cut s_empty s_newer; do ./play-p5.sh 17_saves 1280x720 $c _$c; done
echo Q1 DONE
