cd /tmp/claude-0/s/599889995537/scratchpad/fergus; B=/tmp/claude-0/s/599889995537/scratchpad/blender/v/bin/python; rm -f out/*
python3 fergus.py parts; python3 sheet.py; python3 cross.py 3 | grep -v nothing | cut -c1-120; python3 specks.py | cut -c1-120
$B build.py out --far 2>&1 | grep -E "kB|rror|Trace|grips"|cut -c1-300; $B build.py out --still 2>&1 | grep -E "kB|rror|Trace"|cut -c1-300
$B dump.py 2>&1 | tail -1; python3 farview.py
python3 -c "
from PIL import Image
o=Image.new('RGB',(2400,2200),'white');s=Image.open('fergus-sheet.png');o.paste(s.resize((1372,2200),3),(0,0));o.paste(Image.open('_far.png').resize((1020,638),3),(1376,0));o.save('_r5.png')"
