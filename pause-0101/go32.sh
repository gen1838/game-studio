cd /tmp/claude-0/s/599889995537/scratchpad; export V=v32 OWN=pilots,flights,rules KW_MS=290000 CUT=420
T=test_pilots_metal.gd; B='^FAIL|rror|xpected'; H=$1
for x in test_aim test_thief test_she_falls_at_the_third; do ./v.sh $T:$x 40 320 > keep/m_$x.txt; cat keep/m_$x.txt; grep -qE "$B" keep/m_$x.txt && exit; grep -q "^TIME.* ok" keep/m_$x.txt || { echo NOT RUN; exit; }; done
export KITEWAKE_STEAL=$H
KITEWAKE_TRACE=1 KITEWAKE_WHO=perfect KITEWAKE_FIGHTS=3 ./v.sh $T:test_waves 3000 320 > keep/steal_${H}_perfect.txt; grep -v NOTE keep/steal_${H}_perfect.txt
python3 -c "
import re,sys;m=re.search(r'METAL perfect:.*stopped (\d+) of (\d+)',open('keep/steal_${H}_perfect.txt').read());sys.exit(0 if m and int(m[1])>=.9*int(m[2]) else 1)" || { echo "UNDER 9 OF 10"; exit; }
for w in asleep clumsy beginner expert; do n=5; [ $w = asleep ] && n=1; KITEWAKE_TRACE=1 KITEWAKE_WHO=$w KITEWAKE_FIGHTS=$n ./v.sh $T:test_waves 9000 320 > keep/steal_${H}_$w.txt; grep -v "ATTACK\|NOTE" keep/steal_${H}_$w.txt; done
