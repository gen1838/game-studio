S=/tmp/claude-0/s/599889995537/scratchpad; export KITEWAKE_DUELS=20 OWN=core,flight,look,rules,pilots
KITEWAKE_DUELS_PILOT=barnaby $S/t.sh test_pilots_rival.gd:test_table 60 700 > $S/new_model/table_barnaby.txt 2>&1
KITEWAKE_DUELS_PILOT=leaves_at_5 $S/t.sh test_pilots_rival.gd:test_table 60 700 > $S/new_model/table_leaves5.txt 2>&1
cat $S/new_model/table_barnaby.txt $S/new_model/table_leaves5.txt
