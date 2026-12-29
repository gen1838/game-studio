S=/tmp/claude-0/s/599889995537/scratchpad/ui; P=$S/stage/kitewake
sed -i 's/ and _can_slip() and _teaches()/ and _teaches()/' $P/ui/mirror.gd
bash $S/st.sh test_ui_flight.gd:test_no_slip h2
cp $S/heavyset/ui/mirror.gd $P/ui/mirror.gd
bash $S/st.sh test_ui,test_flight,test_core h3
