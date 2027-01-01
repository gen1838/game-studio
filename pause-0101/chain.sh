cd /tmp/claude-0/s/599889995537/scratchpad; rm -f chain.done shots.done vfin.log
./turn.sh bash vfin.sh > vfin.log 2>&1 & p=$!; bash shots.sh $p > shots.log 2>&1; cat shots.log > chain.done
