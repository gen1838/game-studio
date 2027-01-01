#!/bin/bash
# Everything to check, in one turn. The short result is RESULT.txt.
# One run of the game for each screen: all six in one went past the 900 s after which show.mjs ends a run.
U=/tmp/claude-0/s/599889995537/scratchpad/ui; cd $U; R=$U/RESULT.tmp; : > $R
rm -f dispshot/* dispfilm/* see_*.jpg
say(){ cut -c1-330 >> $R; }
clean(){ rm -f $U/$1/kitewake/tests/show.gd; git -C /home/user/game-studio show bb7f1ec:kitewake/project.godot > $U/$1/kitewake/project.godot; }
part(){ echo "== $1" | say; }
rm -rf {full,disp}/kitewake/.tools/{run,stage}
part "tests"
node disp/kitewake/tools/test.mjs --only test_ui_,test_look,test_flights_data,test_every_file_loads > d.log 2>&1; grep -v "^TIME\|^slowest" d.log | tail -40 | say
if grep -q "with errors\|Parse Error\|Compile Error" d.log; then part "stopped: it does not compile"; grep -h -A2 "SCRIPT ERROR\|Parse Error" disp/kitewake/.tools/last-export-test.log | head -40 | say
else
part "pictures"
for s in hd hd150 w s10 s43 s43big time; do
z=1920x1080; [ $s = w ] && z=2560x1080
COPY=disp SHAPES=$s timeout 1200 node show.mjs disp_show.gd $U/dispshot $z > dp_$s.log 2>&1
echo "$s: $(grep -c SNAP dp_$s.log) pictures, $(grep 'SEE all' dp_$s.log) $(grep ' done' dp_$s.log)" | say; grep "SEE time\|ERROR" dp_$s.log | head -5 | say; clean disp; done
COPY=disp timeout 600 node show.mjs disp_film.gd $U/dispfilm 1920x1080 > df.log 2>&1; grep "SEE all\|ERROR\| done" df.log | say; clean disp
part "frame time: bb7f1ec (full), then with the new display (disp)"
for i in full disp; do rm -rf {full,disp}/kitewake/.tools/{stage,run,test}; timeout 1500 node $i/kitewake/tools/measure.mjs --flights the_letter --seconds 200 --again --parts > m$i.log 2>&1; echo "$i $(uptime | sed 's/.*load/load/')" | say; grep "end of the_letter" m$i.log | say; done
for i in full disp full disp; do COPY=$i timeout 900 node show.mjs disp_probe.gd $U/dispfilm 1920x1080 > pr_$i.log 2>&1; echo "$i: $(grep 'SEE ui\|ERROR' pr_$i.log | head -3)" | say; clean $i; done
fi
part "sheets and colours"; python3 look.py 2>&1 | say
df -h /tmp | tail -1 | say; echo over | say; mv $R $U/RESULT.txt
