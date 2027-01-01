#!/bin/bash
# lev26-run.sh <attempt>: all checks, six pictures, RESULT-<attempt>.txt
S=/tmp/claude-0/s/599889995537/scratchpad; T=$S/lev26; W=$T/kitewake; R=$T/rows-$1.txt; O=$T/log-$1.txt; F=test_flights_agreed.gd
cd $W; rm -f $R $O; export KITEWAKE_FLOWN=$R
one() { echo "=== $*" >> $O; node tools/test.mjs --only "$@" 2>&1 | tail -25 >> $O; }
if [ "$1" = 1 ]; then
  cp flights/pieces/fetch.gd $T/fetch-new.gd; cp $T/fetch-old.gd flights/pieces/fetch.gd
  KITEWAKE_TRACE=1 KITEWAKE_FLOWN=$T/rows-old.txt one $F:test_agreed_hurry
  cp $T/fetch-new.gd flights/pieces/fetch.gd; rm -rf .tools/run .tools/stage
fi
export KITEWAKE_TRACE=1
one $F:test_agreed_hurry; one $F:test_agreed_turns_back; one $F:test_agreed_search; one $F:test_agreed_falls
unset KITEWAKE_TRACE; export KITEWAKE_MANY=5
one $F:test_agreed_expert; one $F:test_agreed_beginner; one $F:test_agreed_clumsy
unset KITEWAKE_MANY
one test_flights_data
M=$(python3 - $R <<'P'
import re,sys
l=[x for x in open(sys.argv[1]) if 'turns back 1' in x][0]
a=re.search(r'lost at ([\d.]+)',l); b=re.search(r'"with at ([\d.]+)',l)
a=float(a[1]) if a else 30.; b=float(b[1]) if b else a+20
print(','.join('%.1f'%x for x in sorted([a-4,a+1,a+4,(a+b)/2+1,b-1.5,b+1])))
P
)
E1=$(ls -td .tools/run/*/ | head -1)Kitewake.x86_64; rm -rf $T/pics-$1; mkdir -p $T/pics-$1 $T/home
HOME=$T/home XDG_DATA_HOME=$T/home KITEWAKE_PICTURES="$T/pics-$1 unfinished/as_agreed $M search" timeout 900 xvfb-run -a -s "-screen 0 1280x720x24" $W/$E1 --fixed-fps 15 --audio-driver Dummy --resolution 1280x720 -- --check=test_flights_pictures.gd:test_pictures >> $O 2>&1
{ echo "attempt $1, $(date -u +%T)"; grep -E '^=== |^all |FAIL|^     |SCRIPT ERROR|Parse Error' $O | cut -c1-220; [ -f $T/rows-old.txt ] && { echo OLD; grep FLOWN $T/rows-old.txt | sed 's/, spoken.*//'; }; echo NEW; grep FLOWN $R | sed 's/, spoken.*//;s/falls \([0-9]*\) \[.*\], on the way/falls \1, on the way/' | cut -c1-330; echo "moments $M"; ls $T/pics-$1; } > $T/RESULT-$1.txt
rm -rf .tools/run .tools/stage
