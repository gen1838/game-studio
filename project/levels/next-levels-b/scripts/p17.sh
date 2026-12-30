L=/tmp/claude-0/s/599889995537/scratchpad/levels-b; C=$L/check-five; W=$L/h17/kitewake
cd $W; KITEWAKE_TRACE=1 KITEWAKE_FLOWN=$C/rows-17.txt node tools/test.mjs --only test_flights_soup.gd:test_soup 2>&1 | tail -8
E1=$(ls -td .tools/run/*/ | head -1)Kitewake.x86_64; mkdir -p $C/home $C/pics17
HOME=$C/home XDG_DATA_HOME=$C/home KITEWAKE_PICTURES="$C/pics17 unfinished/soup 6,9,12,15,18,21,24,27,30,40,60,80,90,100,108" timeout 2400 xvfb-run -a -s "-screen 0 1280x720x24" $W/$E1 --fixed-fps 15 --audio-driver Dummy --resolution 1280x720 -- --check=test_flights_pictures.gd:test_pictures 2>&1 | tail -4
