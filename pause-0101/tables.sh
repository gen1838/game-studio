S=/tmp/claude-0/s/599889995537/scratchpad; export KITEWAKE_DUELS=20
for m in old new; do
 [ $m = old ] && export OWN=pilots || export OWN=flight,look,rules,pilots
 mkdir -p $S/${m}_model
 $S/t.sh test_pilots_rival.gd:test_slow_is_dangerous 10 200 > $S/${m}_model/slow.txt 2>&1
 for w in "" barnaby; do KITEWAKE_DUELS_PILOT=$w $S/t.sh test_pilots_rival.gd:test_table 60 700 > $S/${m}_model/table_$w.txt 2>&1; done
done
