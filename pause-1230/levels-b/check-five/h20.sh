L=/tmp/claude-0/s/599889995537/scratchpad/levels-b; C=$L/check-five; W=$L/h20/kitewake
sed "s#work20#h20#; s/rows-20/rows-20-onmain/" $C/a20.sh > $C/h20a.sh
bash $C/h20a.sh test_flights_data test_flights_bell.gd:test_fussy
cd $W; E1=$(ls -td .tools/run/*/ | head -1)Kitewake.x86_64; rm -rf $C/pics20b; mkdir -p $C/home $C/pics20b
HOME=$C/home XDG_DATA_HOME=$C/home KITEWAKE_PICTURES="$C/pics20b everyone_wants_metal 1,6,111,116,220,225" timeout 1500 xvfb-run -a -s "-screen 0 1280x720x24" $W/$E1 --fixed-fps 15 --audio-driver Dummy --resolution 1280x720 -- --check=test_flights_pictures.gd:test_pictures 2>&1 | tail -4
mkdir -p $C/pics21c; HOME=$C/home XDG_DATA_HOME=$C/home KITEWAKE_PICTURES="$C/pics21c two_kites 9,49" timeout 900 xvfb-run -a -s "-screen 0 1280x720x24" $W/$E1 --fixed-fps 15 --audio-driver Dummy --resolution 1280x720 -- --check=test_flights_pictures.gd:test_pictures 2>&1 | tail -3
