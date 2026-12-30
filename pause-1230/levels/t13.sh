#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/m10b/kitewake; export TURN_HELD=1
python3 $S/saw3.py try
timeout 2400 node ../../checkm10.mjs test_flights_saw_try.gd:test_starts "" > $S/t13a.txt 2>&1
python3 $S/saw3.py build > $S/t13b.txt 2>&1
timeout 3000 node ../../checkm10.mjs test_flights_nobody_saw.gd:test_nobody_saw,test_flights_nobody_saw.gd:test_rushing_is_seen "" >> $S/t13b.txt 2>&1
timeout 5000 node ../../checkm10.mjs test_flights_wrong_note.gd:test_wrong_note,test_flights_wrong_note.gd:test_his_bell_is_a_trap "" > $S/t11.txt 2>&1
