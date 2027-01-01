cd /tmp/claude-0/s/599889995537/scratchpad; rm -f nine.done
SIZE=1400x1400 ./turn.sh sf/go.sh l9.txt --as=nobody 2>&1 | grep -E "ERROR|SCRIPT|SAY" >nine.log; cp sf/out/n_*.png sf/keep/; echo >nine.done
