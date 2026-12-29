#!/bin/bash
# hand.sh <folder name> <island ids...>: files and patches for a hand-over
B=/tmp/claude-0/s/599889995537/scratchpad/env-b; H=$B/handover-$1; shift; rm -rf $H; mkdir -p $H/files/kitewake $H/patches
cd $B/work/kitewake
new="sky/pillars.gd sky/place_things.gd"
for i in "$@"; do new="$new sky/islands/$i.json sky/baked/$i.res"; done
new="$new $(cd $B/work/kitewake; git ls-files -o --exclude-standard sky/pieces props | tr '\n' ' ')"
for f in $new; do mkdir -p $H/files/kitewake/$(dirname $f); cp $f $H/files/kitewake/$f; done
cd $B/work
for f in sky/rock_shape.gd sky/island_maker.gd sky/pieces.json sky/island.gd; do git diff -- kitewake/$f > $H/patches/$(basename $f).patch; done
python3 - "$H" "$@" <<'P'
import json,sys,subprocess
H=sys.argv[1];ids=sys.argv[2:]
m=json.load(open('kitewake/flights/map.json'));old=json.loads(subprocess.check_output(['git','show',':kitewake/flights/map.json']))
json.dump({k:{i:v for i,v in m[k].items() if i in ids and old[k].get(i)!=v} for k in('islands','places') },open(H+'/patches/map-entries.json','w'),indent=1,ensure_ascii=False)
P
(cd $H; find . -type f | sort | tail -n +1 | wc -l; ls patches; cat patches/map-entries.json; wc -l patches/*)
