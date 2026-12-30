#!/bin/bash
# hand2.sh: Halfloaf's second bake against main 26efe6b
B=/tmp/claude-0/s/599889995537/scratchpad/env-b; H=$B/handover-halfloaf; rm -rf $H; mkdir -p $H/files/kitewake $H/patches; cd $B/work/kitewake
for f in sky/place_things.gd sky/rock_shape.gd sky/island_maker.gd sky/pieces.json flights/map.json tests/test_sky_doors.gd sky/islands/halfloaf.json sky/islands/halfloaf_tower.json $(ls sky/baked/*halfloaf*.res sky/pieces/new/halfloaf_*.glb props/soft/halfloaf_*.glb); do mkdir -p $H/files/kitewake/$(dirname $f); cp $f $H/files/kitewake/$f; done
cd ..; for f in place_things.gd rock_shape.gd island_maker.gd pieces.json; do git diff HEAD -- kitewake/sky/$f > $H/patches/$f.patch; done; git diff HEAD -- kitewake/flights/map.json > $H/patches/map.json.patch
cp $B/next/logic.md.patch $H/patches/; (cd /home/user/game-studio && patch -p1 --dry-run < $H/patches/logic.md.patch) 
cd $B; python3 -c "
from PIL import Image
s=Image.new('RGB',(1280,1440))
for i,n in enumerate(['street1','hl_100']):s.paste(Image.open('pics/%s.png'%n).convert('RGB'),(0,i*720))
s.save('$H/picture.jpg',quality=88)"
(cd $H; find . -type f | sort > /tmp/hl.list; mv /tmp/hl.list files.txt; wc -l < files.txt; du -sh .)
