S=/tmp/claude-0/s/599889995537/scratchpad; L=$S/levels-b; W=$L/h20/kitewake; C=$L/check-five
F=test_flights_metal.gd
for n in "$@"; do echo "=== $n $(date -u +%T)"; ( cd $W && KITEWAKE_TRACE=1 KITEWAKE_FLOWN=$C/rows-20-onmain.txt node tools/test.mjs --only "$n" 2>&1 | tail -22; echo "exit ${PIPESTATUS[0]}" ); done
