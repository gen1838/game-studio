cd /tmp/claude-0/s/599889995537/scratchpad; rm -f vend.done
while pgrep -f "turn.sh bash vc.sh" >/dev/null; do sleep 5; done
./turn.sh bash vc.sh > vc2.log 2>&1
G=/home/user/game-studio/kitewake/look/soft/soft.gdshaderinc
for i in $(seq 360); do grep -q "S_HAIR) m.gloss.xy = vec2(0.30, 1.0)" $G || break; sleep 15; done
export PUT='[["look/models/vesna_pilot.glb","/tmp/claude-0/s/599889995537/scratchpad/vesna/out/vesna_pilot.glb"]]' SIZE=1400x1400
for l in la lb; do ./turn.sh sf2/go.sh $l.txt --as=vesna > shot_$l.log 2>&1; cp sf2/out/*.png sf2/keep/; done
python3 nsheet.py > sheet.log 2>&1
echo 'cd /tmp/claude-0/s/599889995537/scratchpad; bash vdeliver.sh; cd vesna; python3 cross.py 9 | cut -c1-260; python3 holes.py vesna | tail -2; python3 hairclothes.py | tail -1' > vfin.sh
./turn.sh bash vfin.sh > vfin.log 2>&1
echo > vend.done
