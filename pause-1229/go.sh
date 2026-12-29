cd /home/user/game-studio/kitewake
timeout 1500 node sky/make/bake.mjs 2>&1 | grep "BAKED\|rror"
for f in ui look flights story core pilots props sky; do rm -rf /tmp/claude-0/s/599889995537/scratchpad/copy/kitewake/$f; cp -r $f /tmp/claude-0/s/599889995537/scratchpad/copy/kitewake/; done; cp project.godot /tmp/claude-0/s/599889995537/scratchpad/copy/kitewake/
python3 - <<'P'
import json
a='/tmp/claude-0/s/599889995537/scratchpad/copy/kitewake/flights/out_of_the_sun.json'; d=json.load(open(a))
k=json.load(open('/home/user/game-studio/kitewake/flights/unfinished/kind_regards.json'))
print('goat in flight', [x if isinstance(x,str) else x.get('id') for x in d.get('new_islands',{})]); d.setdefault('new_islands',k['new_islands'])
if isinstance(d['new_islands'],dict): d['new_islands']['goat_island']=k['new_islands']['goat_island']
json.dump(d,open(a,'w'))
P
bash /tmp/claude-0/s/599889995537/scratchpad/c.sh; echo ALLDONE
