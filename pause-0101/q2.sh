cd /home/user/game-studio/tests/kitewake; S=/tmp/claude-0/s/599889995537/scratchpad; export QA_FINE=2
for s in pad keys; do for c in quick slow clumsy; do QA_STYLE=$s QA_SKILL=$c ./play-p5.sh 49_lesson_skill 1280x720 l$s$c _${s}_$c; done; done
for c in right left; do QA_CASE=$c ./play-p5.sh 44_first_volley 1280x720 w7 _$c; done
QA_STYLE=pad ./play-p5.sh 40_evening 1920x1080 L1 _pad_large
QA_STYLE=keys ./play-p5.sh 40_evening 1280x720 k1 _keys
QA_FROM=2 QA_STYLE=mouse QA_OLD=1 ./play-p5.sh 40_evening 1280x720 f2 _old_mouse
QA_FROM=2 QA_STYLE=pad QA_OLD=1 ./play-p5.sh 40_evening 1920x1080 f3 _old_pad
./play-p5.sh 43_skips_lesson 1280x720 s1
for c in late rock far; do QA_CASE=$c ./play-p5.sh 42_beginners 1280x720 b_$c _$c; done
./play-p5.sh 48_second_start 1280x720 s1 _one_won
echo Q2 DONE
