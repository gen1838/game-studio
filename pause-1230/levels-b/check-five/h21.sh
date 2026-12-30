S=/tmp/claude-0/s/599889995537/scratchpad; L=$S/levels-b; W=$L/h21/kitewake; C=$L/check-five
F=test_flights_metal.gd
for n in "$@"; do echo "=== $n $(date -u +%T)"; ( cd $W && KITEWAKE_TRACE=1 KITEWAKE_FLOWN=$C/rows-21-onmain.txt node tools/test.mjs --only "$n" 2>&1 | tail -22; echo "exit ${PIPESTATUS[0]}" ); done
bash /tmp/claude-0/s/599889995537/scratchpad/levels-b/check-five/p21.sh
