#!/bin/bash
# sum.sh <folder...>: the events that matter of each run
cd "$(dirname "$0")/evidence/${P:-p5}"
for f in "$@"; do echo "=== $f"; grep -E "STAIR|OLD HANDS|gate_passed player|phase_ch|LESSON|FLIGHT 3|flight_ended|COVER RES|bolt_hit player|hull_changed player|kite_fell|kite_slipped|attack_warned|ERR|END|OPEN|FALL|Now up|flew past|RESULT|NOW|LOSS|OFFER|entle|STILL|WORDS|SAVE BROK|still" $f/log.txt | grep -vE "TEXT|STATE" | cut -c1-170; done
