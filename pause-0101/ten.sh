cd /tmp/claude-0/s/599889995537/scratchpad; rm -f ten.done
export PUT='[["look/models/vesna_pilot.glb","/tmp/claude-0/s/599889995537/scratchpad/vesna/out/vesna_pilot.glb"]]'
SIZE=1400x1400 ./turn.sh sf2/go.sh l1.txt --as=vesna >ten.log 2>&1; cp sf2/out/*.png sf2/keep/; echo >ten.done
