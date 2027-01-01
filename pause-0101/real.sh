S=/tmp/claude-0/s/599889995537/scratchpad; export KW_MS=3000000 CUT=1500
run(){ OWN=core,flight,flights,look,rules,story,pilots KITEWAKE_REAL="$1" $S/t.sh test_pilots_real_flights.gd:test_table 60 3000 > "$S/real/$2.txt" 2>&1; }
rm -f $S/real/*
run "first_whistle clumsy climbs 1 20" f3_clumsy
run "first_whistle beginner climbs 1 20" f3_beginner
run "out_of_the_sun clumsy no 1 20" f6_clumsy
run "out_of_the_sun beginner no 1 20" f6_beginner
export OWN=core,flight,look,rules,pilots KITEWAKE_DUELS=20
KITEWAKE_DUELS_ONLY="chase slip" $S/t.sh test_pilots_rival.gd:test_table 8 900 > $S/new_model/chase12.txt 2>&1
KITEWAKE_DUELS_ONLY="holds_up" $S/t.sh test_pilots_rival.gd:test_table 10 900 > $S/new_model/up12.txt 2>&1
$S/t.sh test_pilots_vesna.gd:test_flight_4 60 900 > $S/new_model/vesna4.txt 2>&1
