cd /home/user/game-studio/tests/kitewake; S=/tmp/claude-0/s/599889995537/scratchpad
until grep -q "R3 DONE" $S/r3.txt; do sleep 3; done
QA_STYLE=pad QA_OLD=1 ./play-p4.sh 40_evening 1920x1080 o4 _old_pad
QA_STYLE=mouse QA_OLD=1 ./play-p4.sh 40_evening 1280x720 o3 _old_mouse
QA_STYLE=mouse ./play-p4.sh 11_gentle_yes 1280x720 vi
./play-p4.sh 10_lose_three 1280x720 vj
for c in s_cut s_empty s_newer; do ./play-p4.sh 17_saves 1280x720 $c _$c; done
QA_FROM=2 QA_STYLE=mouse ./play-p4.sh 40_evening 1280x720 f5 _from2_mouse
./play-p4.sh 47_retries 1280x720 ck
bash $S/exe2.sh
echo R5 DONE
