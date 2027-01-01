cd /tmp/claude-0/s/599889995537/scratchpad; mkdir -p sf2/keepf; export PUT="$(cat put_f.json)" SIZE=1400x1400
for l in fa fb; do ./turn.sh sf2/go.sh $l.txt --as=fergus > shot_$l.log 2>&1; cp sf2/out/f_*.png sf2/keepf/; done; python3 fsheet.py > fsheet.log 2>&1
