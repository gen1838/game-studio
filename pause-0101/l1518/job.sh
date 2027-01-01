#!/bin/bash
S=/tmp/claude-0/s/599889995537/scratchpad; L=$S/l1518; K=$S/lev15to18/kitewake; R=$L/RESULT.txt; cd $K
echo "running $(date -u +%T)" > $R
[ $(df --output=avail -m /tmp | tail -1) -lt 1800 ] && { echo "DISK too full" >> $R; exit 1; }
own() { rm -f $L/log/$1.txt; timeout 7000 node $L/run.mjs own "$@" > $L/log/$1.err 2>&1; echo "## $1"; grep '^exit\|FAIL\|ERROR' $L/log/$1.txt | cut -c1-240 | head -16; tail -3 $L/log/$1.err | cut -c1-300; }
for p in ${PARTS:-data 15 16 17 18}; do case $p in
data) timeout 3400 node tools/test.mjs --only test_flights_data,test_flights_pieces,test_pilots_patrol > $L/log/data.txt 2>&1; echo "## data exit $?"; grep -A2 'FAIL\|passed\|failed' $L/log/data.txt | cut -c1-240 | tail -24;;
15) T=test_flights_toll.gd; own 15 $T:test_the_toll $T:test_other_hands $T:test_the_same_side_again_costs_time;;
16) T=test_flights_regards.gd; own 16 $T:test_kind_regards $T:test_only_flying_on $T:test_they_go_for_her $T:test_only_up $T:test_a_fall_in_every_step;;
17) T=test_flights_soup.gd; KITEWAKE_LONG=1 own 17 $T:test_soup $T:test_only_behind $T:test_clouds $T:test_waiting;;
18) own 18 test_flights_bank.gd:test_trying; rm -f $L/log/18series.txt; timeout 14000 node $L/run.mjs series 3 2>&1 | cut -c1-240 | tail -12;;
esac; done >> $R 2>&1
timeout 7000 python3 $L/pics.py ${PICS-15 16 17 18} >> $R 2>&1
rm -rf $K/.tools/{run,stage,own} $L/home; df -h /tmp | tail -1 >> $R; echo ALLDONE >> $R
