#!/bin/bash
# The quick round: one test file, the small screens, the night, and where the time goes at the end of a flight.
U=/tmp/claude-0/s/599889995537/scratchpad/ui; cd $U; R=$U/QUICK.tmp; : > $R
clean(){ (cd $U/$1/kitewake && git checkout -q project.godot && rm -f tests/show.gd); }
rm -rf disp/kitewake/.tools/{run,stage}
node disp/kitewake/tools/test.mjs --only test_ui_flight,test_every_file_loads > d.log 2>&1; grep "FAIL\|^ \|passed\|rror" d.log | tail -15 | cut -c1-250 >> $R
grep -h -A2 "SCRIPT ERROR\|SHADER ERROR\|Parse Error" disp/kitewake/.tools/last-export-test.log | head -10 | cut -c1-250 >> $R
for s in $SCREENS; do
COPY=disp SHAPES=$s timeout 1100 node show.mjs disp_show.gd $U/dispshot $SIZE > dp_$s.log 2>&1; echo "$s: $(grep -c SNAP dp_$s.log) $(grep 'SEE all' dp_$s.log) $(grep ' done' dp_$s.log) $(grep -m3 ERROR dp_$s.log)" >> $R; clean disp
done
if [ -n "$PROBE" ]; then for i in full disp; do COPY=$i timeout 900 node show.mjs disp_probe.gd $U/dispfilm 1920x1080 > pr_$i.log 2>&1; echo "probe $i" >> $R; grep "SEE\|ERROR" pr_$i.log | cut -c1-700 >> $R; clean $i; done; fi
df -h /tmp | tail -1 >> $R; mv $R $U/QUICK.txt
