#!/bin/bash
# try.sh <name>: the checks of flight 27, those of the shared follower, and a trace of the one who rushes.
cd /tmp/claude-0/s/599889995537/scratchpad/lev27/w/kitewake
T27=test_flights_data.gd:test_every_flight,test_flights_data.gd:test_starts_and_checkpoints_are_safe,test_flights_crossing.gd:test_crossing_expert,test_flights_crossing.gd:test_crossing_beginner,test_flights_crossing.gd:test_crossing_clumsy,test_flights_crossing.gd:test_crossing_falls,test_flights_crossing.gd:test_crossing_rushing
P=test_pilots_follower.gd:test_who_stays,test_pilots_follower.gd:test_speed_and_torn_wing,test_pilots_follower.gd:test_lost_and_found,test_pilots_follower.gd:test_a_line_closes_up,test_pilots_follower.gd:test_he_waits_for_you,test_pilots_twelve.gd:test_a_long_line,test_flights_three.gd:test_three_expert,test_flights_three.gd:test_three_beginner,test_flights_three.gd:test_three_clumsy
timeout 3000 node /tmp/claude-0/s/599889995537/scratchpad/lev27/check.mjs $T27 "" > /tmp/claude-0/s/599889995537/scratchpad/lev27/$1-c27.txt 2>&1
timeout 3000 node /tmp/claude-0/s/599889995537/scratchpad/lev27/check.mjs $P "" > /tmp/claude-0/s/599889995537/scratchpad/lev27/$1-p27.txt 2>&1
KITEWAKE_TRACE=rushes timeout 1500 node /tmp/claude-0/s/599889995537/scratchpad/lev27/check.mjs test_flights_crossing.gd:test_trace "" > /tmp/claude-0/s/599889995537/scratchpad/lev27/trace-$1-rushes.txt 2>&1
python3 /tmp/claude-0/s/599889995537/scratchpad/lev27/result.py $1 $T27 $P
