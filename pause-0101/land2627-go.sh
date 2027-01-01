#!/bin/bash
# land2627-go.sh [pics]: checks and pictures of flights 26 and 27 -> land2627-out/RESULT-$N.txt
S=/tmp/claude-0/s/599889995537/scratchpad; W=$S/land2627/kitewake; O=$S/land2627-out; N=${1:-checks}; L=$O/log-$N.txt
mkdir -p $O/home; cd $W; rm -f $L; export KITEWAKE_FLOWN=$O/rows-$N.txt
run() { echo "=== $*" >> $L; timeout 3400 node tools/test.mjs --only "$@" 2>&1 | tail -30 >> $L; }
run test_flights_agreed; run test_flights_data; run test_flights_crossing; run test_flights_pictures
E1=$(ls -td .tools/run/*/ | head -1)Kitewake.x86_64; rm -rf $O/p26l $O/p27l; mkdir $O/p26l $O/p27l
pic() { echo "=== pics $1 $2" >> $L; HOME=$O/home XDG_DATA_HOME=$O/home KITEWAKE_PICTURES="$O/$1 $2" timeout 1800 xvfb-run -a -s "-screen 0 1280x720x24" $W/$E1 --fixed-fps 15 --audio-driver Dummy --resolution 1280x720 -- --check=test_flights_pictures.gd:test_pictures 2>&1 | grep -E 'ERROR|NO PICTURE|FAIL|CHECKS|  at:' | sort | uniq -c | head -12 >> $L; }
pic p26l "as_agreed lead+13,lead+15,lead+16.5 search"
pic p27l "worst_pilots_pace home+12,home+17,home+22,home+27,home+32,home+37,home+42,home+47,home+52,home+57,home+62,home+67 home watches"
{ date -u +%T; grep -vE '^kite-|^slowest' $L | cut -c1-230; [ -f $O/rows-$N.txt ] && sed 's/; spoken.*//;s/, spoken.*//' $O/rows-$N.txt | cut -c1-330; ls $O/p26l $O/p27l; } > $O/RESULT-$N.txt
rm -rf .tools/run .tools/stage .tools/own
