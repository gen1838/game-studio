#!/bin/bash
# One patch per flight, each checked alone on bb7f1ec + Sunday + Goat, and all in a row
S=/tmp/claude-0/s/599889995537/scratchpad; W=$S/lev15to18; O=/home/user/game-studio/project/levels/land-15to18; mkdir -p $O; cd $W
F=kitewake/flights; T=kitewake/tests
git add -N $F/{the_toll,kind_regards,soup,please_bank_left}.json $T/test_flights_soup.gd
p() { n=$1; shift; git diff bb7f1ec --no-renames -- "$@" > $O/$n.patch; }
p flight-15 $F/the_toll.json $F/unfinished/the_toll.json $T/test_flights_toll.gd
p flight-16 $F/kind_regards.json $F/unfinished/kind_regards.json $T/test_flights_regards.gd $T/test_flights_pieces.gd
p flight-17 $F/soup.json $T/test_flights_soup.gd kitewake/pilots/patrol.gd $T/test_pilots_patrol.gd
p flight-18 $F/please_bank_left.json $F/unfinished/please_bank_left.json $T/test_flights_bank.gd $T/test_flights_data.gd
p pictures-tool $T/test_flights_pictures.gd
git reset -q
C=$S/l1518/applycheck; one() { rm -rf $C; mkdir -p $C; git archive bb7f1ec kitewake/flights kitewake/tests kitewake/pilots | tar xf - -C $C; cp $S/goatland/$F/map.json $C/$F/; cp $S/goatland/$T/test_sky_world.gd $C/$T/; (cd $C; git init -q; for x in "$@"; do git apply $O/$x.patch && echo "$x ok" || echo "$x FAILS"; done); }
for n in flight-15 flight-16 flight-17 flight-18 pictures-tool; do one $n; done; echo together; one flight-15 flight-16 flight-17 flight-18 pictures-tool
for f in flights/the_toll.json flights/kind_regards.json flights/soup.json flights/please_bank_left.json pilots/patrol.gd tests/test_flights_data.gd tests/test_flights_bank.gd; do cmp $C/kitewake/$f $W/kitewake/$f; done; ls $C/$F/unfinished; rm -rf $C; ls -la $O
