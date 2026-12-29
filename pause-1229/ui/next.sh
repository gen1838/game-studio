S=/tmp/claude-0/s/599889995537/scratchpad/ui
until grep -q ^done $S/w1.txt; do sleep 3; done
bash $S/run.sh l1 test_ui_sheet,test_ui_cover $S/letterset
