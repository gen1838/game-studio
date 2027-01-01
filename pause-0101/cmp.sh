while pgrep -f "f.sh test_pilots_real" >/dev/null || pgrep -f "test.mjs --own pilots --only pilots" > /dev/null; do sleep 5; done
sed "s#scratchpad/fv/#scratchpad/fv2/#g" trace_fv.mjs > trace_fv2.mjs; sed "s#scratchpad/fv;#scratchpad/fv2;#; s#trace_fv.mjs#trace_fv2.mjs#" f.sh > f2.sh; chmod +x f2.sh
for x in "beginner climbs" "beginner waits" "clumsy climbs" "clumsy waits"; do set -- $x; KITEWAKE_REAL="first_whistle $1 $2 1 10" KW_MS=1700000 CUT=2000 ./f2.sh test_pilots_real_flights.gd 60 1750 > keep/hand_$1_$2.txt 2>&1; done; echo finished
