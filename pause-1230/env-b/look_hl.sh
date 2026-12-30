#!/bin/bash
# Halfloaf baked for a look only; the handed-over files go back afterwards
cd /tmp/claude-0/s/599889995537/scratchpad/env-b; ./bake7.sh
node quick.mjs sky_doors 2>&1 | grep -E "halfloaf|CHECKS" > look_hl.log
cp cams_hl3.json cams.json; node pics.mjs zz_b 2>&1 | grep -E "MIRROR|CHECKS|ERROR" >> look_hl.log
cp handover-halfloaf/files/kitewake/sky/baked/*halfloaf*.res work/kitewake/sky/baked/; cat bake7_run.log look_hl.log
