cd /tmp/claude-0/s/599889995537/scratchpad; export V=v32 OWN=pilots,flights,rules KW_MS=290000 CUT=420
T=test_pilots_metal.gd
for H in 10 12; do echo "== $H s"; export KITEWAKE_STEAL=$H
for w in asleep beginner clumsy expert; do n=5; [ $w = asleep ] && n=1; KITEWAKE_TRACE=1 KITEWAKE_WHO=$w KITEWAKE_FIGHTS=$n ./v.sh $T:test_waves 9000 320 > keep/steal_${H}_$w.txt; grep -v "ATTACK\|NOTE" keep/steal_${H}_$w.txt; done
python3 - $H <<'P' && { echo "HOLDS AT $H"; break; }
import re,sys
def c(w):
    m=re.search(r'home without losing a wave (\d+)',open(f'keep/steal_{sys.argv[1]}_{w}.txt').read()); return int(m[1]) if m else -1
sys.exit(0 if c('beginner')>=4 and c('clumsy')>=2 and c('expert')>=5 else 1)
P
done
