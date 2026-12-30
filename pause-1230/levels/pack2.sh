#!/bin/bash
# builds for-pc2 from m10b
set -e
cd /tmp/claude-0/s/599889995537/scratchpad/levels
rm -rf for-pc2/files; mkdir -p for-pc2/files/project/levels
tar -C m10b --exclude=.tools --exclude=.godot --exclude='*_try*' --exclude='lamp_*_heron.json' -cf - kitewake | tar -C for-pc2/files -xf -
cp for-pc/files/project/levels/numbers.mjs for-pc2/files/project/levels/
T=m10b/kitewake/tests; n=0
{ cat <<'H'
Flights: the older ones again, plus 10, 10b and 15. Numbers only, no window, no pictures.

files/ holds the WHOLE kitewake/ tree, on main c09890d. Replace kitewake/ with it (do not merge). Nothing in it is meant for main yet.
Then, from the repository's folder, one after the other. Save the whole output of each ("tools/test.mjs" hides the seconds, so please use numbers.mjs):

H
for t in answers toll two_bells goose rescue regards answered data faults fight first_steps jory laps naive pieces race ring slow_trick tune; do
 n=$((n+1)); l=$(grep -oP '^func \Ktest_\w+' $T/test_flights_$t.gd | grep -v '^test_pictures$' | sed "s/^/test_flights_$t.gd:/" | paste -sd,)
 echo "$n. node project/levels/numbers.mjs $l"; done
cat <<'H'

1 is flight 10b, 2 is 15 with the careful, beginner and clumsy pilots, 3 is 10, 4 is 8, 6 is 16. The rest is older.
If there is no time for all, 1 to 3 first, then from 7 on, then 4 to 6.

Passed: the last line says "all passed" and the exit code is 0.
Not passed: any line FAIL, or a check without a line "TIME ... ok" (it broke off or ran out of 20 minutes).
Read NOTES.txt first: some FAIL lines come from islands that are not baked yet.
A pass means only that the scripted pilots came through. I still read the seconds, falls and knocks before I hand a flight over.
H
} > for-pc2/JOB.txt
du -sh for-pc2; find for-pc2 | grep -c _try || true
cp NOTES2.txt for-pc2/NOTES.txt
