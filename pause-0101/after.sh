S=/tmp/claude-0/s/599889995537/scratchpad; export OWN=core,flight,look,rules,pilots KITEWAKE_DUELS=20 CUT=1200
until [ -s $S/real/f6_clumsy.txt ]; do sleep 15; done
KITEWAKE_DUELS_ONLY="chase slip" $S/t.sh test_pilots_rival.gd:test_table 8 900 > $S/new_model/chase12.txt 2>&1
KITEWAKE_DUELS_ONLY="holds_up" $S/t.sh test_pilots_rival.gd:test_table 10 900 > $S/new_model/up12.txt 2>&1
$S/t.sh test_pilots_vesna.gd:test_flight_4 60 900 > $S/new_model/vesna4.txt 2>&1
cat $S/new_model/{chase12,up12,vesna4}.txt
