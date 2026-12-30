#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/m10b/kitewake; export TURN_HELD=1
timeout 2400 node ../../checkm10.mjs test_flights_answers.gd:test_answers_home,test_flights_answers.gd:test_no_letters_sent,test_flights_data.gd:test_every_flight,test_flights_data.gd:test_starts_and_checkpoints_are_safe,test_flights_pieces.gd:test_conditions "" > $S/t10b.txt 2>&1; echo "finished $?" >> $S/t10b.txt
