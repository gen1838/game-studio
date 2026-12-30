#!/bin/bash
B=/tmp/claude-0/s/599889995537/scratchpad/env-b; cd $B; W=work/kitewake/sky
cp /home/user/game-studio/project/environment/kitewake/halfloaf-house/new-look/*.glb $W/pieces/new/; cp next/halfloaf.json $W/islands/halfloaf.json
node work/kitewake/sky/make/bake.mjs halfloaf,halfloaf_tower 2>&1 | grep -vE "generate_lod|vsync|^$" | cut -c1-300 > bake6_run.log; echo "BAKE JOB ENDED" >> bake6_run.log
