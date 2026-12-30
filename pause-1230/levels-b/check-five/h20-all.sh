L=/tmp/claude-0/s/599889995537/scratchpad/levels-b; C=$L/check-five; F=test_flights_metal.gd
bash $C/h20a.sh $F:test_metal_beginner $F:test_metal_expert $F:test_metal_clumsy $F:test_metal_fall $F:test_metal_only test_pilots_metal.gd test_pilots_busy
KITEWAKE_FROM=1 KITEWAKE_MANY=3 bash $C/h20a.sh $F:test_metal_clumsy
bash $C/h20a.sh test_flights_pieces test_flights_faults
