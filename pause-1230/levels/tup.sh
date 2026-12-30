#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad/levels
cd $S/up/kitewake; export TURN_HELD=1; : > $S/tup.txt
A() { for t in "$@"; do grep -oP '^func \Ktest_\w+' tests/test_$t.gd | grep -v pictures | sed "s/^/test_$t.gd:/"; done | paste -sd,; }
timeout 4000 node ../../checkup.mjs $(A flights_data flights_pieces ui_sheet ui_end ui_menus flights_wrong_note flights_answers flights_thief) "" >> $S/tup.txt 2>&1; echo "finished $?" >> $S/tup.txt
