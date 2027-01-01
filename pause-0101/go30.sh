cd /tmp/claude-0/s/599889995537/scratchpad; export V=v30 OWN=pilots,flights KW_MS=280000 CUT=420
./v.sh test_pilots_metal.gd:test_she_falls_at_the_third 40 320
KITEWAKE_TRACE=1 KITEWAKE_WHO=beginner KITEWAKE_FIGHTS=1 ./v.sh test_pilots_metal.gd:test_waves 250 320
for m in usual new; do echo "== $m"; KITEWAKE_METAL=$m KITEWAKE_WHO="asleep,clumsy,beginner,expert,hunts beginner" KITEWAKE_FIGHTS=5 ./v.sh test_pilots_metal.gd:test_waves 60 320; done
