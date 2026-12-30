S=/tmp/claude-0/s/599889995537/scratchpad; L=$S/levels-b; W=$L/work19/kitewake; C=$L/check-five
F=test_flights_furnace.gd
for n in $F:test_furnace_expert $F:test_furnace_beginner $F:test_furnace_clumsy; do echo "=== $n $(date -u +%T)"; ( cd $W && KITEWAKE_LONG=1 KITEWAKE_FLOWN=$C/rows-19-baked5.txt node tools/test.mjs --only "$n" 2>&1 | tail -12; echo "exit ${PIPESTATUS[0]}" ); done
