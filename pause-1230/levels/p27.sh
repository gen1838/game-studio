#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels
cd $S/n27/kitewake; export TURN_HELD=1; O=$S/p27.txt; : > $O
timeout 3000 node ../../check27.mjs "test_pilots_follower.gd:test_who_stays,test_pilots_follower.gd:test_speed_and_torn_wing,test_pilots_follower.gd:test_lost_and_found,test_pilots_follower.gd:test_a_line_closes_up,test_pilots_follower.gd:test_he_waits_for_you,test_pilots_twelve.gd:test_a_long_line,test_flights_three.gd:test_three_expert,test_flights_three.gd:test_three_beginner,test_flights_three.gd:test_three_clumsy" "" >> $O 2>&1; echo "finished $?" >> $O
