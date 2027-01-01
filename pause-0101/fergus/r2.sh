cd /tmp/claude-0/s/599889995537/scratchpad/fergus
python3 neck.py; python3 fergus.py draw; python3 cross.py 3 | cut -c1-200; python3 pv.py rope x 1.9
python3 -c "
from PIL import Image
o=Image.new('RGB',(2400,2300),'white');o.paste(Image.open('_neck.png'),(0,0));o.paste(Image.open('_draw.png').crop((0,0,1728,1152)).resize((1050,700),3),(0,1600));o.paste(Image.open('_p_rope.png').convert('RGB').resize((1120,700),3),(1100,1600));o.save('_r2.png')"
