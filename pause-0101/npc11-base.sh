#!/bin/bash
cd /tmp/claude-0/s/599889995537/scratchpad/npc11
sed -i '/"hide_away"/s/"value": 250/"value": 0/' kitewake/pilots/habits.json
timeout 900 node kitewake/tools/test.mjs --only test_flees_into_cloud,test_circling_is_no_hiding_place > ../npc11-base.log 2>&1; echo "exit $?" >> ../npc11-base.log
sed -i '/"hide_away"/s/"value": 0/"value": 250/' kitewake/pilots/habits.json
rm -rf kitewake/.tools/{run,stage}
