S=/tmp/claude-0/s/599889995537/scratchpad; cd /home/user/game-studio/project/props/kitewake/new-look; export PYTHONDONTWRITEBYTECODE=1; P=$S/blender/v/bin/python
bash $S/props/plants.sh | grep "tree\|rror"
PROPS_OUT=$PWD/doorstep $P round.py $(ls doorstep | sed 's/.glb//') 2>&1 | grep "MOVED\|rror\|line " 
PROPS_OUT=$PWD/islands $P round.py shrug_yard shrug_row_a shrug_row_b shrug_row_c shrug_row_d shrug_pumpkin pots potter_wheel drum_clay belt_house belt_pulley belt_jack belt_drive sunday_yard sunday_yard_life sunday_cloth sunday_row_a sunday_row_b sunday_row_c clock clock_hand clock_hand_hour clock_hand_minute clock_great clock_scape clock_pendulum ladle_yard ladle_yard_ingots ladle_row_a ladle_row_b ladle_row_c furnace furnace_glow bellows bellows_beam bellows_lung halfloaf_yard halfloaf_row_a halfloaf_row_b halfloaf_row_c halfloaf_crane halfloaf_tower_things goat_yard goat_row_a goat_row_b goat_row_c longbreath_yard longbreath_row_a longbreath_row_b longbreath_row_c longbreath_sledge 2>&1 | grep "^DONE\|rror\|line "
cd /home/user/game-studio/kitewake/props/make; N=/home/user/game-studio/project/props/kitewake/new-look
echo CHECK; for d in doorstep islands; do PROPS_OUT=$N/$d node check.mjs $(ls $N/$d | tr '\n' ' ') | grep '!!' | cut -c1-230; done
rm -rf $S/props/all; mkdir $S/props/all; cp $N/models/*.glb $N/doorstep/*.glb $N/islands/*.glb $S/props/all/
cd $S/props/soft; rm -f out/*; MODELS=$S/props/all SIZE=1500x844 timeout 560 node run.mjs props $PWD/out 2>&1 | grep -i "error\|exit \|broken" | cut -c1-200
