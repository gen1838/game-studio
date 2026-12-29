cd /tmp/claude-0/s/599889995537/scratchpad
while pgrep -f "bash t1.sh" >/dev/null; do sleep 5; done
python3 sumb.py keep/bank_U_waits_expert.txt
for w in "$@"; do ./turn.sh bash line.sh "$w"; done
