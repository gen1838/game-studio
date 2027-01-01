cd /tmp/claude-0/s/599889995537/scratchpad/fergus; i=0
for v in .100,1.255 .104,1.235 .110,1.29; do i=$((i+1)); echo "== $v"; export VAR=$v; python3 r4.py _v$i.png; python3 cross.py 3 | grep -E "CROSSED.*(coat|collar)" | cut -c1-110; done
python3 -c "
from PIL import Image
o=Image.new('RGB',(2100,2100))
for i in(1,2,3): o.paste(Image.open('_v%d.png'%i),(0,700*i-700))
o.save('_r4.png')"
