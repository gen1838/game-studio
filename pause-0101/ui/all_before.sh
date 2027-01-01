# Everything still to check, in one turn. The short result is RESULT.txt; the long one all.log.
U=/tmp/claude-0/s/599889995537/scratchpad/ui; cd $U; R=$U/RESULT.tmp; : > $R
rm -f dispshot/* dispfilm/* see_*.jpg; mkdir -p lampshot dispshot dispfilm
say(){ cut -c1-330 >> $R; }
clean(){ (cd $U/$1/kitewake && git checkout -q project.godot && rm -f tests/show.gd); }
part(){ echo "== $1" | say; }
rm -rf full/kitewake/.tools/run full/kitewake/.tools/stage
part "display: tests"
node disp/kitewake/tools/test.mjs --only test_ui_,test_every_file_loads > d.log 2>&1; grep -v "^TIME\|^slowest" d.log | tail -40 | say
if grep -q "with errors\|Parse Error\|Compile Error" d.log; then part "stopped: it does not compile"; grep -h -A2 "SCRIPT ERROR\|Parse Error" disp/kitewake/.tools/last-export-test.log | head -40 | say
else
part "display: pictures"
COPY=disp timeout 1200 node show.mjs disp_show.gd $U/dispshot 2560x1080 > dp.log 2>&1; grep "SEE time\|SEE bolts\|SEE all\|ERROR\|done" dp.log | tail -30 | say
COPY=disp timeout 400 node show.mjs disp_film.gd $U/dispfilm 1920x1080 > df.log 2>&1; tail -12 df.log | say; clean disp
part "frame time: main with the lamps, then the new display (old_, new_)"
for i in full disp; do rm -rf {full,disp}/kitewake/.tools/{stage,run,test}; timeout 1500 node $i/kitewake/tools/measure.mjs --flights the_letter --seconds 200 --again --parts > m$i.log 2>&1; grep -v "^ *building" m$i.log | head -14 | say; done
fi
part "sheets and colours"; python3 look.py 2>&1 | say
df -h /tmp | tail -1 | say; echo over | say; mv $R $U/RESULT.txt
