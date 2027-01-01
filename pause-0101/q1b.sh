cd /home/user/game-studio/tests/kitewake
QA_FROM=2 QA_STYLE=keys ./play-own.sh 40_evening 1280x720 keys1 _keys2
QA_FROM=2 QA_STYLE=mouse ./play-own.sh 40_evening 1280x720 mouse1 _mouse2
S=/tmp/claude-0/s/599889995537/scratchpad; cd $S/qa-tri/kitewake; node tools/build.mjs test .tools/tri 2>&1 | tail -2
export XDG_DATA_HOME=$S/qa-tri/h XDG_CONFIG_HOME=$S/qa-tri/h; mkdir -p $S/qa-tri/h
timeout 1200 .tools/tri/Kitewake.x86_64 --fixed-fps 15 --audio-driver Dummy --headless -- "--check=test_sky_world.gd:test_triangles_all_round,test_zz_probe.gd:test_probe" > $S/tri1.txt 2>&1
timeout 1200 xvfb-run -a -s "-screen 0 640x360x24" .tools/tri/Kitewake.x86_64 --fixed-fps 15 --audio-driver Dummy --resolution 640x360 -- --every-place "--check=test_sky_world.gd:test_drawn_heaviest_places" > $S/tri2.txt 2>&1
echo TRI DONE
