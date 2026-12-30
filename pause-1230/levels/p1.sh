#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels; cd $S/wd/kitewake
GOOSE_PICTURES=1 TURN_HELD=1 timeout 1200 node ../../lookd.mjs test_flights_answers.gd:test_hob_pictures "" > $S/p1.txt 2>&1
