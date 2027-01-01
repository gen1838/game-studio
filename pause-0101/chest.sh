# chest.sh <name> cx sole mm hx hy  <left top right bottom of the picture>
cd /tmp/claude-0/s/599889995537/scratchpad; bash crop.sh $1 $2 $3 $4 $5 $6 | tail -1; python3 - "$@" <<'P'
import sys
from PIL import Image
n=sys.argv[1];b=list(map(int,sys.argv[7:11]));w,h=b[2]-b[0],b[3]-b[1];o=Image.new('RGB',(2200,int(1100*h/w)));r=Image.open('/home/user/game-studio/project/kitewake/new-designs/%s-gemini.png'%n).convert('RGB');H=o.size[1];o.paste(r.crop(b).resize((1100,H),3),(0,0))
mm=float(sys.argv[4]);k=1080/2.1*mm/1000;cx=float(sys.argv[2]);cy=float(sys.argv[3])-.95*1000/mm;f=lambda x,y:(1200+(x-cx)*k,540+(y-cy)*k);g=Image.open('godot-tam/shots/P_front.png').convert('RGB');o.paste(g.crop([int(v) for v in(*f(b[0],b[1]),*f(b[2],b[3]))]).resize((1100,H),3),(1100,0));o.save('_bc.png')
P
