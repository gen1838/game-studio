#!/bin/bash
# full.sh "own,list": every test there is, in three jobs one after the other in pairs. Run in the background.
S=/tmp/claude-0/s/599889995537/scratchpad; cd $S/ownerset; O=$1; P=(test_ui,test_core,test_flight_,test_every_file_loads,release,tools,test_sky,test_look,test_effects,test_sound,test_props test_flights_ test_pilots_)
: > $S/full.log
run() { nice -n 3 node kitewake/tools/test.mjs --own $O --only $1 > $S/full$2.log 2>&1; echo "$1: $(tail -1 $S/full$2.log | cut -c1-140)" >> $S/full.log; grep -hA4 FAIL $S/full$2.log | cut -c1-250 | head -20 >> $S/full.log; }
run ${P[0]} 0 & sleep 20; run ${P[1]} 1; wait; run ${P[2]} 2
# a new kind of test must not be left out
ls kitewake/tests/test_*.gd | sed 's#.*/##;s/\.gd//' | grep -vE '^test_(ui|core|flight_|every_file_loads|sky|look|effects|sound|props|flights_|pilots_)' | sed 's/^/NOT IN ANY GROUP: /' >> $S/full.log
cat $S/full.log; [ $(grep -cE ': all .* passed' $S/full.log) = 3 ] && ! grep -q 'NOT IN' $S/full.log && echo EVERYTHING PASSED
