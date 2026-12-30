#!/bin/bash
# Long Breath against main e6c8ec7 (Ladle merged)
B=/tmp/claude-0/s/599889995537/scratchpad/env-b; H=$B/handover-long-breath; G=/home/user/game-studio
rm -rf $H; mkdir -p $H/patches; cd $B/work/kitewake
E="sky/place_things.gd sky/pieces.json flights/map.json"
for f in $E sky/islands/{long_breath,sun_rock_long_breath}.json sky/baked/{long_breath,soft_long_breath,sun_rock_long_breath,soft_sun_rock_long_breath}.res $(ls sky/pieces/new/longbreath_*.glb props/soft/longbreath_*.glb); do mkdir -p $H/files/kitewake/$(dirname $f); cp $f $H/files/kitewake/$f || echo MISSING $f; done
for f in $E; do git -C $G show HEAD:kitewake/$f | diff -u --label a/kitewake/$f --label b/kitewake/$f - $f > $H/patches/$(basename $f).patch; (cd $G && patch -p1 --dry-run -s < $H/patches/$(basename $f).patch && echo "$f applies"); done
cd $B; python3 -c "
from PIL import Image
s=Image.new('RGB',(1280,1440))
for i,n in enumerate(['lb_way_in','lb_door']):s.paste(Image.open('pics/%s.png'%n).convert('RGB').resize((1280,720)),(0,i*720))
s.save('$H/picture.jpg',quality=88)"
cd $H; find . -type f | sort > $B/x.list; mv $B/x.list files.txt; cat files.txt; du -sh .
