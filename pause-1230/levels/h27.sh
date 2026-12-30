#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels
$S/c27.sh test_flights_data.gd:test_every_flight,test_flights_data.gd:test_starts_and_checkpoints_are_safe,test_flights_crossing.gd:test_crossing_expert,test_flights_crossing.gd:test_crossing_beginner,test_flights_crossing.gd:test_crossing_clumsy,test_flights_crossing.gd:test_crossing_falls,test_flights_crossing.gd:test_crossing_rushing
$S/p27.sh
python3 $S/result27.py
