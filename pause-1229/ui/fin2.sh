S=/tmp/claude-0/s/599889995537/scratchpad/ui; cd $S
OVERLAY=$S/oldset bash pic5.sh show_red.gd redold 1280x720
OVERLAY=$S/trial bash pic5.sh show_red.gd rednew 1280x720
bash run.sh l3 test_ui_sheet $S/letterset
rm -rf runs/l4; mkdir -p runs/l4; bash run.sh l4 test_ui,test_core.gd $S/letterset $S/trial
