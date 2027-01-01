cd /home/user/game-studio/tests/kitewake
QA_HIGH=300 ./play-p5.sh 50_barnaby_falls 1280x720 w1 _clear
QA_HIGH=8 ./play-p5.sh 50_barnaby_falls 1280x720 w2 _cloud
QA_HIGH=300 QA_CALM=1 ./play-p5.sh 50_barnaby_falls 1280x720 w3 _clear_calm
QA_HIGH=8 QA_CALM=1 ./play-p5.sh 50_barnaby_falls 1280x720 w4 _cloud_calm
echo Q3 DONE
