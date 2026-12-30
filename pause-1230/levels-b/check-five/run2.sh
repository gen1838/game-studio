S=/tmp/claude-0/s/599889995537/scratchpad; W=$S/levels-b/work3; D=$S/levels-b/check-five
cd $W
for n in test_flights_doors.gd:test_nobody test_flights_doors.gd:test_seven_expert test_flights_doors.gd:test_seven_beginner test_flights_doors.gd:test_seven_clumsy test_flights_three.gd:test_three_expert test_flights_three.gd:test_three_beginner test_flights_three.gd:test_three_clumsy test_flights_three.gd:test_one_pass test_flights_three.gd:test_a_fall test_flights_three.gd:test_lamps test_flights_three.gd:test_nobody; do
  echo "=== $n $(date -u +%T)"
  KITEWAKE_FLOWN=$D/rows.txt $S/turn.sh node $W/kitewake/tools/test.mjs --only "$n" 2>&1 | tail -25
  echo "exit ${PIPESTATUS[0]}"
done
