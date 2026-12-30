L=/tmp/claude-0/s/599889995537/scratchpad/levels-b; cd $L/work19/kitewake
KITEWAKE_TRACE=1 KITEWAKE_FLOWN=$L/check-five/trace-21.txt node tools/test.mjs --only test_flights_bell.gd:test_bell_expert 2>&1 | tail -4
