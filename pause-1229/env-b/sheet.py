import json,os
from PIL import Image
B='/tmp/claude-0/s/599889995537/scratchpad/env-b/'
n=[c['name'] for c in json.load(open(B+'cams.json'))['cams']]
o=Image.new('RGB',(1600,450*((len(n)+1)//2)))
for i,x in enumerate(n): o.paste(Image.open(B+'pics/'+x+'.png').convert('RGB').resize((800,450)),(800*(i%2),450*(i//2)))
o.save(B+'pics/sheet.jpg',quality=86)
