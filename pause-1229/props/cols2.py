import re
s=open('/tmp/claude-0/s/599889995537/scratchpad/props/cols.py').read()
import os
P='/home/user/game-studio/kitewake/props/';W='/home/user/game-studio/project/props/kitewake/waiting/'
L="shrug_yard shrug_row_a shrug_row_b shrug_row_c shrug_row_d shrug_pumpkin pots potter_wheel drum_clay belt_house belt_pulley belt_jack belt_drive sunday_yard sunday_yard_life sunday_cloth sunday_row_a sunday_row_b sunday_row_c clock clock_hand clock_hand_hour clock_hand_minute clock_great clock_scape clock_pendulum ladle_yard ladle_yard_ingots ladle_row_a ladle_row_b ladle_row_c furnace furnace_glow bellows bellows_beam bellows_lung goat_yard goat_row_a goat_row_b goat_row_c crate crate_goose".split()
L+=[f[:-4] for f in sorted(os.listdir(W)) if f.endswith('.glb') and f[:4] in('half','long','tall','cran','sled','towe','tall') ]
s=re.sub(r'L=".*"\.split\(\)','L='+repr(L),s).replace("P+n+'.glb'","(P if os.path.exists(P+n+'.glb') else W)+n+'.glb'").replace('import bpy','import os,bpy',1)
s=s.replace("print(m,h","print('C',m,h")
exec(s)
