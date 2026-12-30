L=/tmp/claude-0/s/599889995537/scratchpad/levels-b; C=$L/check-five; W=$L/work20/kitewake; F=test_flights_metal.gd
bash $C/a20.sh test_flights_data
KITEWAKE_MANY=4 bash $C/a20.sh $F:test_metal_expert
KITEWAKE_MANY=3 bash $C/a20.sh $F:test_metal_beginner
KITEWAKE_MANY=3 bash $C/a20.sh $F:test_metal_clumsy
bash $C/a20.sh $F:test_metal_only $F:test_metal_fall test_pilots_metal.gd test_flight_shared
cd $W; E1=$(ls -td .tools/run/*/ | head -1)Kitewake.x86_64; mkdir -p $C/home $C/pics20
HOME=$C/home XDG_DATA_HOME=$C/home KITEWAKE_PICTURES="$C/pics20 everyone_wants_metal 6,17,20,345" timeout 1500 xvfb-run -a -s "-screen 0 1280x720x24" $W/$E1 --fixed-fps 15 --audio-driver Dummy --resolution 1280x720 -- --check=test_flights_pictures.gd:test_pictures 2>&1 | tail -8
