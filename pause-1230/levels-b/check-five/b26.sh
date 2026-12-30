L=/tmp/claude-0/s/599889995537/scratchpad/levels-b; C=$L/check-five; W=$L/workm/kitewake; F=test_flights_agreed.gd
bash $C/a26.sh test_flights_data $F:test_agreed_hurry $F:test_agreed_search $F:test_agreed_falls
KITEWAKE_MANY=5 bash $C/a26.sh $F:test_agreed_expert $F:test_agreed_beginner $F:test_agreed_clumsy
cd $W; E1=$(ls -td .tools/run/*/ | head -1)Kitewake.x86_64; mkdir -p $C/home $C/pics26b
HOME=$C/home XDG_DATA_HOME=$C/home KITEWAKE_PICTURES="$C/pics26b unfinished/as_agreed 120,207,216,236" timeout 1500 xvfb-run -a -s "-screen 0 1280x720x24" $W/$E1 --fixed-fps 15 --audio-driver Dummy --resolution 1280x720 -- --check=test_flights_pictures.gd:test_pictures 2>&1 | tail -4
