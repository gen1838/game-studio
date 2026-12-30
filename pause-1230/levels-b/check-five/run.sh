S=/tmp/claude-0/s/599889995537/scratchpad; W=$S/levels-b/work3; D=$S/levels-b/check-five
cd $W
for n in test_flights_data test_flights_pieces test_flights_fergus.gd:test_with_ears test_flights_fergus.gd:test_never_rings test_flights_fergus.gd:test_nobody \
 test_flights_spring.gd:test_spring_expert test_flights_spring.gd:test_spring_beginner test_flights_spring.gd:test_spring_clumsy test_flights_spring.gd:test_where test_flights_spring.gd:test_nobody \
 test_flights_doors.gd:test_answers_expert test_flights_doors.gd:test_answers_beginner test_flights_doors.gd:test_answers_clumsy test_flights_doors.gd:test_one_answer test_flights_doors.gd:test_a_fall test_flights_doors.gd:test_nobody \
 test_flights_doors.gd:test_seven_expert test_flights_doors.gd:test_seven_beginner test_flights_doors.gd:test_seven_clumsy \
 test_flights_three.gd:test_three_expert test_flights_three.gd:test_three_beginner test_flights_three.gd:test_three_clumsy test_flights_three.gd:test_one_pass test_flights_three.gd:test_a_fall test_flights_three.gd:test_lamps test_flights_three.gd:test_nobody; do
  echo "=== $n $(date -u +%T)"
  KITEWAKE_FLOWN=$D/rows.txt $S/turn.sh node $W/kitewake/tools/test.mjs --only "$n" 2>&1 | tail -25
  echo "exit ${PIPESTATUS[0]}"
done
