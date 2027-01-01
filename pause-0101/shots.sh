cd /tmp/claude-0/s/599889995537/scratchpad; rm -f shots.done
while kill -0 $1 2>/dev/null; do sleep 5; done
if ! grep -q "vesna_pilot identical" vfin.log || grep -q "CROSSED\|HOLES\|STOPPED" vfin.log; then echo "NOT CLEAN, no pictures"; exit 1; fi
export PUT="$(cat put.json)" SIZE=1400x1400
for l in la lb; do ./turn.sh sf2/go.sh $l.txt --as=vesna > shot_$l.log 2>&1; cp sf2/out/*.png sf2/keep/; echo "$l $(ls sf2/out | wc -l)"; grep -E "rror|exit" shot_$l.log | head -4; done
python3 nsheet.py && echo > shots.done
