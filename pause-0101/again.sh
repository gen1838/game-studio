W=/tmp/claude-0/s/599889995537/scratchpad; cd $W; SIZE=1400x1400 ./turn.sh sf/go.sh l3.txt 2>&1 | grep -E "ERROR|SCRIPT|exit"; cp sf/out/n_*.png sf/keep/; echo done
