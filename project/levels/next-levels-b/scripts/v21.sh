L=/tmp/claude-0/s/599889995537/scratchpad/levels-b; C=$L/check-five; W=$L/h20/kitewake
bash $C/h20a.sh test_flights_data test_flights_bell.gd:test_closing_view test_flights_bell.gd:test_bell_beginner
cd $W; E1=$(ls -td .tools/run/*/ | head -1)Kitewake.x86_64; rm -rf $C/pics21v; mkdir -p $C/home $C/pics21v
HOME=$C/home XDG_DATA_HOME=$C/home KITEWAKE_PICTURES="$C/pics21v two_kites 54.6,55.9,57.1,58.2" timeout 900 xvfb-run -a -s "-screen 0 1280x720x24" $W/$E1 --fixed-fps 15 --audio-driver Dummy --resolution 1280x720 -- --check=test_flights_pictures.gd:test_pictures 2>&1 | tail -8
