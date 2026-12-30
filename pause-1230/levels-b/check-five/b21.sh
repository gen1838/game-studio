S=/tmp/claude-0/s/599889995537/scratchpad; L=$S/levels-b; W=$L/work19/kitewake; C=$L/check-five
F=test_flights_bell.gd
for n in test_flights_data test_flights_pieces $F:test_bell_expert $F:test_bell_beginner $F:test_bell_clumsy $F:test_bell_round_expert $F:test_bell_round_beginner $F:test_bell_round_clumsy $F:test_does_not $F:test_from_the_check $F:test_fall $F:test_nobody test_flight_shared; do echo "=== $n $(date -u +%T)"; ( cd $W && KITEWAKE_FLOWN=$C/rows-21-main.txt node tools/test.mjs --only "$n" 2>&1 | tail -12; echo "exit ${PIPESTATUS[0]}" ); done
cd $W; E1=$(ls -td .tools/run/*/ | head -1)Kitewake.x86_64; mkdir -p $C/home $C/pics21
HOME=$C/home XDG_DATA_HOME=$C/home KITEWAKE_PICTURES="$C/pics21 two_kites 6,9,38,49,51,61" timeout 900 xvfb-run -a -s "-screen 0 1280x720x24" $W/$E1 --fixed-fps 15 --audio-driver Dummy --resolution 1280x720 -- --check=test_flights_pictures.gd:test_pictures 2>&1 | tail -8
