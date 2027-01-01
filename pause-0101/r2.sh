cd /home/user/game-studio/tests/kitewake
QA_STYLE=mouse ./play-p4.sh 40_evening 1920x1080 n1 _mouse
QA_STYLE=pad QA_OLD=1 ./play-p4.sh 40_evening 1920x1080 o2 _old_pad
QA_STYLE=pad ./play-p4.sh 40_evening 1280x720 L1 _pad_large
echo R2 DONE
