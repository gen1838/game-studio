cd /tmp/claude-0/s/599889995537/scratchpad; export PUT="$(cat put.json)" SIZE=1400x1400
./turn.sh sf2/go.sh lc.txt --as=vesna > shot_lc.log 2>&1; cp sf2/out/n_caught.png sf2/keep/ && python3 nsheet.py && cp nsheet.png /home/user/game-studio/project/characters/kitewake/vesna/vesna-for-the-owner.png
python3 -c "
from PIL import Image
i=Image.open('nsheet.png').convert('RGB');o=Image.new('RGB',(2000,1900));o.paste(i.crop((1000,700,2000,1200)),(0,0));o.paste(i.crop((0,700,1000,1200)),(1000,0));o.paste(i.crop((0,3900,2000,5100)).resize((2000,1200)),(0,600));o.save('_v2.png')"
