#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/jory/kitewake || exit 1
{ timeout 900 node sky/make/bake.mjs jory_ledge 2>&1 | cut -c1-300
timeout 900 xvfb-run -a -s "-screen 0 1280x720x24" node props/make/view.mjs ../view.json --size 1280x720 2>&1 | cut -c1-300 | head -30
[ -n "$CHECK" ] && timeout 1800 node tools/test.mjs --only test_flights_data 2>&1 | grep -v "^slowest" | cut -c1-300 | tail -15; } > ../RESULT.txt
cd ..; python3 - <<'P'
from PIL import Image
w=Image.new('RGB',(1280,1080))
for n,b in (('150',(0,0,640,360)),('60',(640,0,1280,360)),('30',(0,360,1280,1080))): w.paste(Image.open(n+'.png').convert('RGB').crop((320,180,960,540) if n!='30' else (0,0,1280,720)).resize((b[2]-b[0],b[3]-b[1])),b[:2])
w.save('sheet.jpg',quality=86)
P
rm -rf kitewake/.tools/run kitewake/.tools/stage kitewake/.tools/own
