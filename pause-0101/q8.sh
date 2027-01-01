S=/tmp/claude-0/s/599889995537/scratchpad
cd /home/user/game-studio/tests/kitewake
QA_STYLE=keys ./play-own.sh 40_evening 1280x720 all_k _all_keys
for s in s_cut s_empty s_newer; do ./play-own.sh 17_saves 1280x720 $s _$s; done
# Private proof of the cause only: same build with one line changed in the copy.
cp $S/qa-own/kitewake/core/driver/test_driver.gd $S/qa-tri/kitewake/core/driver/test_driver.gd
sed -i 's/_cover.set_anchors_preset(Control.PRESET_FULL_RECT)/_cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)/' $S/qa-tri/kitewake/core/preparing.gd
cd $S/qa-tri/kitewake && node tools/build.mjs test .tools/qa-build | tail -1
cd /home/user/game-studio/tests/kitewake; sed 's#qa-own/kitewake#qa-tri/kitewake#' play-own.sh > $S/play-tri.sh; sed -i "s#^H=.*S=\$1#H=/home/user/game-studio/tests/kitewake; S=\$1#" $S/play-tri.sh
FPS=10 bash $S/play-tri.sh 45_cover_full 1280x720 cov2 _one_line_changed
echo Q8 DONE
