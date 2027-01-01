cd /tmp/claude-0/s/599889995537/scratchpad
for w in "rocks beginner" "waits expert" "rocks clumsy" "open beginner" "waits beginner" "rocks expert" "open clumsy" "open expert" "both beginner" "both clumsy" "both expert" "slips beginner" "slips clumsy" "slips expert"; do
 KITEWAKE_FIGHTS=20 ./bank.sh "T_${w/ /_}" "$w" 0; python3 sumb.py "keep/bank_T_${w/ /_}.txt"
done
