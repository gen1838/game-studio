S=/tmp/claude-0/s/599889995537/scratchpad; L=$S/levels-b; W=$L/work25/kitewake; C=$L/check-five
F=test_flights_three.gd
for n in test_flights_data test_sky_world $F:test_three_expert $F:test_three_beginner $F:test_three_clumsy $F:test_one_pass $F:test_a_fall $F:test_lamps $F:test_nobody; do echo "=== $n $(date -u +%T)"; ( cd $W && KITEWAKE_FLOWN=$C/rows-25-baked.txt node tools/test.mjs --only "$n" 2>&1 | tail -14; echo "exit ${PIPESTATUS[0]}" ); done
