S=/tmp/claude-0/s/599889995537/scratchpad; L=$S/levels-b; W=$L/work19/kitewake; C=$L/check-five
F=test_flights_bell.gd
for n in test_flights_data $F:test_does_not_look $F:test_fussy $F:test_bell_expert $F:test_bell_beginner $F:test_bell_clumsy $F:test_bell_round_expert $F:test_bell_round_beginner $F:test_bell_round_clumsy $F:test_does_not_ring $F:test_from_the_check $F:test_fall $F:test_nobody; do echo "=== $n $(date -u +%T)"; ( cd $W && KITEWAKE_TRACE=1 KITEWAKE_FLOWN=$C/rows-21-sinks2.txt node tools/test.mjs --only "$n" 2>&1 | tail -12; echo "exit ${PIPESTATUS[0]}" ); done
