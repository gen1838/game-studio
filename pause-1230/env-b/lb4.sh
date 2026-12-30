#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/env-b; F='generate_lod|vsync|^$|   at: push'; L=lb4_run.log
cp next/test_zq_cost.gd next/test_zq_places.gd work/kitewake/tests/; cp /home/user/game-studio/project/props/kitewake/new-look/islands/quilt_{rail,gable}_*.glb work/kitewake/sky/pieces/quilts/; rm -f quilts.json
node quick.mjs zq_places 2>&1 | grep -vE "$F" | cut -c1-400 > $L
python3 lb2_quilts.py >> $L 2>&1 || exit 1
node work/kitewake/sky/make/bake.mjs long_breath_quilts 2>&1 | grep -vE "$F" | cut -c1-300 >> $L
cp cams_q.json cams.json; { node pics.mjs zz_b; python3 sheet.py; cp pics/sheet.jpg pics/sheet_q.jpg; } 2>&1 | grep -vE "$F" | cut -c1-400 >> $L
