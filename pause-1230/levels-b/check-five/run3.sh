S=/tmp/claude-0/s/599889995537/scratchpad; L=$S/levels-b; W=$L/work3; C=$L/check-five
run() { echo "=== $2 $(date -u +%T)"; ( cd $1 && KITEWAKE_FLOWN=$3 node $1/kitewake/tools/test.mjs --only "$2" 2>&1 | tail -25; echo "exit ${PIPESTATUS[0]}" ); }
F=test_flights_fergus.gd; P=test_flights_spring.gd; D=test_flights_doors.gd; T=test_flights_three.gd; J=test_flights_jory.gd
for n in test_flights_data test_flights_pieces $F:test_with_ears $F:test_never_rings $F:test_nobody $P:test_spring_expert $P:test_spring_beginner $P:test_spring_clumsy $P:test_where $P:test_nobody \
 $D:test_answers_expert $D:test_answers_beginner $D:test_answers_clumsy $D:test_one_answer $D:test_a_fall $D:test_nobody $D:test_seven_expert $D:test_seven_beginner $D:test_seven_clumsy \
 $T:test_three_expert $T:test_three_beginner $T:test_three_clumsy $T:test_one_pass $T:test_a_fall $T:test_lamps $T:test_nobody $J:test_jory $J:test_hurry; do run $W $n $C/rows3.txt; done
