W=/tmp/claude-0/s/599889995537/scratchpad; timeout 110 bash $W/godot-tam/person.sh "$@"; python3 -c "
from PIL import Image
o=Image.open('$W/godot-tam/shots/_person.png');o.crop((0,1090,3300,1750)).save('$W/godot-tam/shots/_h.png')"; ls -la --time-style=full-iso $W/godot-tam/shots/_h.png; date
