S=/tmp/claude-0/s/599889995537/scratchpad; L=$S/levels-b; W=$L/work2/kitewake; C=$L/check-five
run() { echo "=== $1 $(date -u +%T)"; ( cd $W && KITEWAKE_FLOWN=$C/rows-19b.txt node tools/test.mjs --only "$1" 2>&1 | tail -25; echo "exit ${PIPESTATUS[0]}" ); }
F=test_flights_furnace.gd
for n in test_flights_data test_flights_pieces $F:test_ingas $F:test_flies_past $F:test_furnace_expert $F:test_furnace_beginner $F:test_furnace_clumsy $F:test_beat_and_fall $F:test_home_from $F:test_nobody test_flights_goose test_flights_regards test_flights_fergus.gd:test_with_ears; do run $n; done
cd $W; E1=$(ls -td .tools/run/*/ | head -1)Kitewake.x86_64; mkdir -p $C/home
HOME=$C/home XDG_DATA_HOME=$C/home KITEWAKE_PICTURES="$C/pics furnace_breath 38,46,53,64,96" timeout 900 xvfb-run -a -s "-screen 0 1280x720x24" $W/$E1 --fixed-fps 15 --audio-driver Dummy --resolution 1280x720 -- --check=test_flights_pictures.gd:test_pictures 2>&1 | tail -8
W=$L/work3/kitewake
run test_flights_fergus.gd:test_into_the_cliff
run test_sky_world.gd:test_decks_have_a_free_way
