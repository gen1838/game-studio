cd /tmp/claude-0/s/599889995537/scratchpad
r(){ V=$1; shift; for w in "$@"; do V=$V KITEWAKE_FIGHTS=20 ./bank.sh "$T${w/ /_}" "$w" 0; done; }
r v18 "${A[@]}" & r v18b "${B[@]}" & wait
python3 sumb.py keep/bank_$T*.txt
