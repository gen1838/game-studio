cd /home/user/game-studio/tests/kitewake; S=/tmp/claude-0/s/599889995537/scratchpad
until grep -q "R1 DONE" $S/r1.txt; do sleep 3; done
QA_FROM=2 QA_STYLE=mouse ./play-p4.sh 40_evening 1280x720 f1 _from2_mouse
./play-p4.sh 47_retries 1280x720 L3
bash $S/exe.sh
QA_CASE=a ./play-p4.sh 41_flight2_naive 1280x720 f3 _a
QA_CASE=b ./play-p4.sh 41_flight2_naive 1280x720 f4 _b
for c in drops up far late rock; do QA_CASE=$c ./play-p4.sh 42_beginners 1280x720 b_$c _$c; done
./play-p4.sh 48_second_start 1280x720 n1 _all_won
./play-p4.sh 48_second_start 1280x720 s1 _one_won
echo R3 DONE
