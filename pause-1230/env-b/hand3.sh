#!/bin/bash
# Ladle against main efab5d9 (Halfloaf merged)
B=/tmp/claude-0/s/599889995537/scratchpad/env-b; H=$B/handover-ladle; rm -rf $H; mkdir -p $H/files/kitewake $H/patches $H/for-next-halfloaf-bake; cd $B/work/kitewake
for f in sky/place_things.gd sky/island_maker.gd sky/kit.gd sky/pieces.json flights/map.json sky/islands/ladle.json sky/baked/ladle.res sky/baked/soft_ladle.res $(ls sky/pieces/new/ladle_*.glb props/soft/{ladle_,furnace,bellows,sack_}*.glb); do mkdir -p $H/files/kitewake/$(dirname $f); cp $f $H/files/kitewake/$f; done
G=/home/user/game-studio
for f in sky/place_things.gd sky/island_maker.gd sky/kit.gd sky/pieces.json flights/map.json sky/islands/ladle.json; do git -C $G show HEAD:kitewake/$f > /tmp/hand3.a; diff -u --label a/kitewake/$f --label b/kitewake/$f /tmp/hand3.a $f > $H/patches/$(basename $f).patch; (cd $G && patch -p1 --dry-run -s < $H/patches/$(basename $f).patch && echo "$f applies"); done; rm -f /tmp/hand3.a
cp $B/next/halfloaf.next-bake.json $H/for-next-halfloaf-bake/halfloaf.json
cd $B; python3 -c "
from PIL import Image
s=Image.new('RGB',(1280,2160))
for i,n in enumerate(['ld_front','ld_furnace','ld_house']):s.paste(Image.open('pics/%s.png'%n).convert('RGB'),(0,i*720))
s.save('$H/picture.jpg',quality=88)"
mkdir -p $H/for-art; cp $B/next/art/washing-stripes.png $H/for-art/; echo "Washing over Halfloaf's street, 3 cm thick and two-sided: the first cloth (grey, bottom right corner), the second (cream, left half) and the fourth (cream, right half) still show faint stripes; the third (blue) is clean. No bake of its own." > $H/for-art/washing-stripes.txt
cd $H; find . -type f | sort > $B/hl.list; mv $B/hl.list files.txt; cat files.txt; du -sh .
