S=/tmp/claude-0/s/599889995537/scratchpad/ui; cd $S
bash run.sh l3 test_ui_sheet $S/letterset $S/storyset
/tmp/claude-0/s/599889995537/scratchpad/turn.sh node dbg.mjs > dbg2.txt 2>&1
bash run.sh l4 test_ui,test_core.gd $S/letterset $S/storyset
