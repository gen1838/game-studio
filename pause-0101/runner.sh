cd /tmp/claude-0/s/599889995537/scratchpad
end=$(( $(date +%s) + 6600 ))
while [ $(date +%s) -lt $end ]; do
 j=$(ls myjobs 2>/dev/null | head -1)
 [ -z "$j" ] && { sleep 3; continue; }
 mv myjobs/$j mydone/$j; echo "start $j $(date +%T)"; ./turn.sh bash mydone/$j > mydone/$j.out 2>&1; echo "done $j $(date +%T)"; touch mydone/$j.ok
done
