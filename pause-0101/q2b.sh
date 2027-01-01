cd /home/user/game-studio/tests/kitewake
QA_FROM=2 QA_STYLE=mouse ./play-own.sh 40_evening 1280x720 large1 _large2
for c in drops up far late rock; do QA_CASE=$c ./play-own.sh 42_beginners 1280x720 beg_$c _$c; done
echo Q2 DONE
