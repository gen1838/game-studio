cd /tmp/claude-0/s/599889995537/scratchpad/env-b; mv goat_run.log goat_run.old.log 2>/dev/null
node quick.mjs zh_why > why.log 2>&1
n=$(grep "NOTE home" why.log | grep -c '"house"'); echo "$n of 6 noses have a house"
[ "$n" -ge 5 ] || { echo "STOPPED, not baked"; exit 1; }
bash goat.sh; echo BAKED AND CHECKED
