#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/m10b/kitewake; export TURN_HELD=1
timeout 6000 node ../../checkm10.mjs test_flights_lamp_try.gd:test_bolts,test_flights_lamp.gd:test_the_way_up,test_flights_lamp.gd:test_lamp_at_sunday,test_flights_lamp.gd:test_never_slipping,test_flights_rescue.gd:test_the_raider "" > $S/t14.txt 2>&1; echo "finished $?" >> $S/t14.txt
