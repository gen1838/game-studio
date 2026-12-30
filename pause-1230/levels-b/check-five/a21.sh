S=/tmp/claude-0/s/599889995537/scratchpad; L=$S/levels-b; W=$L/work2/kitewake; C=$L/check-five
F=test_flights_bell.gd
for n in "$@"; do echo "=== $n $(date -u +%T)"; ( cd $W && KITEWAKE_FLOWN=$C/rows-21.txt node tools/test.mjs --only "$n" 2>&1 | tail -25; echo "exit ${PIPESTATUS[0]}" ); done
