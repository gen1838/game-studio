# result.sh <21|26|17>: runs the job (inside a turn) and writes RESULT-<n>.txt
S=/tmp/claude-0/s/599889995537/scratchpad; L=$S/levels-b; C=$L/check-five; n=$1; out=$L/RESULT-$n.txt; log=$C/log-$n.txt
echo "RESULT $n: running since $(date -u +%F\ %T) UTC, not finished" > $out
case $n in 21) job=v21.sh; rows=rows-20-onmain.txt; pics=pics21v;; 26) job=c26.sh; rows=rows-26.txt; pics=pics26b;; 17) job=p17.sh; rows=rows-17.txt; pics=pics17;; esac
before=$(cat $C/$rows 2>/dev/null | wc -l)
bash $C/$job > $log 2>&1; r=$?
{ echo "RESULT $n, finished $(date -u +%F\ %T) UTC, exit of the script $r (says little: read the checks)"
  echo; echo "CHECKS"; grep -E '^=== |^all |FAIL|FAILED|^exit|^CHECKS|BROKEN|Stopped|^     ' $log | cut -c1-260
  echo; echo "FLIGHTS (ended true = home, ended false = lost or stopped)"; tail -n +$((before+1)) $C/$rows 2>/dev/null | grep FLOWN | sed 's/, spoken.*//' | cut -c1-300
  echo; echo "PICTURES"; ls -l --time-style=+%F_%T $C/$pics/*.png 2>/dev/null | awk '{print $6, $7}'; echo; echo "whole log: $log   rows: $C/$rows"; } > $out.new; mv $out.new $out
