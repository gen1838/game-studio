# chain.sh [skiptry]: trial of the rock, bake, doors, ways, mirror, pictures, tests. Short result in result.txt, whole logs in log/
W=/tmp/claude-0/s/599889995537/scratchpad/env-sun; S=$W/set; R=$W/result.txt; mkdir -p $W/log $W/pics; : > $R
G=$(ls /nix/store/*godot-4.8-stable/bin/godot | head -1); df -h /tmp | tail -1 >> $R
free=$(df --output=avail -m /tmp | tail -1); [ $free -lt 1500 ] && { echo "DISK too full" >> $R; exit 1; }
if [ "$1" != skiptry ]; then
  cp $S/sky/islands/*.json $W/try/sky/islands/; cp $S/sky/*.gd $W/try/sky/; rm -f $W/try/sky/sky.gd
  ( export HOME=$W/try-home; mkdir -p $HOME; timeout 600 $G --headless --path $W/try --import > $W/log/imp.txt 2>&1; timeout 2400 $G --headless --path $W/try --script res://try.gd > $W/log/try.txt 2>&1 )
  grep "BALL\|BACK\|rror" $W/log/try.txt | head -14 >> $R
  back=$(grep "^BACK" $W/log/try.txt | cut -d' ' -f2)
  case "$back" in ''|none) echo "TRIAL FAILED" >> $R; exit 1;; esac
  python3 - $back <<'P'
import json,sys
p='/tmp/claude-0/s/599889995537/scratchpad/env-sun/set/sky/islands/sunday.json'; b=float(sys.argv[1]); d=json.load(open(p))
for o in d['extra']:
    if o.get('mode')=='cut' and o['at'][0]==4: o['at'][2]=61.5-b; o['size'][2]=24.3+b
json.dump(d,open(p,'w'))
P
fi
cd $S; timeout 3000 node sky/make/bake.mjs ${BAKE:-sunday,warm_rock_a,warm_rock_b} > $W/log/bake.txt 2>&1; echo "bake exit $?" >> $R; grep "BAKED\|rror\|ground" $W/log/bake.txt >> $R
[ -f sky/baked/soft_sunday.res ] || { echo "NO BAKE" >> $R; exit 1; }
cp $W/mine/test_zz_sunday.gd tests/; sed 's/wrong <= 12/wrong <= 60/' tests/test_sky_doors.gd > tests/test_zz_doors.gd
python3 - <<'P'
import json
f='/tmp/claude-0/s/599889995537/scratchpad/env-sun/set/flights/'
d=json.load(open(f+'the_letter.json')); d.setdefault('changes',{})['sunday']={'state':'alive'}; json.dump(d,open(f+'unfinished/zz_alive.json','w'))
P
timeout 3000 node $W/mine/run.mjs test_zz_doors.gd:test_doors test_zz_sunday.gd:test_zz_ways test_zz_sunday.gd:test_zz_mirror test_zz_sunday.gd:test_zz_look > $W/log/own.txt 2>&1; cat $W/log/own.txt | cut -c1-260 >> $R
rm -f tests/test_zz_*.gd flights/unfinished/zz_alive.json
timeout 3400 node tools/test.mjs --only sky,test_core_preparing,test_flights_data > $W/log/test.txt 2>&1; echo "tests exit $?" >> $R; grep -A3 "FAIL\|passed\|failed" $W/log/test.txt | cut -c1-300 | tail -50 >> $R
cd $W/pics && montage -tile 3x -geometry 620x349+4+4 -label '%t' [01]*.png $W/sheet.jpg 2>/dev/null || echo "no montage" >> $R
df -h /tmp | tail -1 >> $R; echo ALLDONE >> $R
