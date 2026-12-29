cd /tmp/claude-0/s/599889995537/scratchpad/newv; N=/home/user/game-studio/project/environment/kitewake/harbour-house/new-look; export SUN=-0.62,-0.6,-0.6; A=$N/house_small.glb@-14@0@0@25,$N/house_tall.glb@-4@0@0@20,$N/house_stilts.glb@7@1@0@-30,$N/harbour_house.glb@22@0@0@-25
for f in near far; do SIZE=1600x560 ./v.sh $A $PWD/$f.png 4,14,54,4,6,0,19 $f 9; done
python3 -c "
from PIL import Image
n,f=[Image.open(x+'.png').convert('RGB') for x in ('near','far')]
o=Image.new('RGB',(1600,1120)); o.paste(n,(0,0)); o.paste(f,(0,560)); o.save('nf.png')"
