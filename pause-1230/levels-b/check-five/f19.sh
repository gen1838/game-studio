L=/tmp/claude-0/s/599889995537/scratchpad/levels-b; C=$L/check-five; F=test_flights_furnace.gd
sed "s#work20#h20#; s/rows-20/rows-19/" $C/a20.sh > $C/f19a.sh
KITEWAKE_LONG=1 bash $C/f19a.sh $F:test_furnace_expert $F:test_furnace_beginner $F:test_furnace_clumsy
bash $C/f19a.sh $F:test_beat_and_fall
