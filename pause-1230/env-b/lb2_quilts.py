import json
B='/tmp/claude-0/s/599889995537/scratchpad/env-b/';q=json.load(open(B+'quilts.json'))
d={"makes":"Quilts airing for the evacuees, on rails and out of the windows. Places taken from the baked long_breath: bake that first","seed":3,"cell":1.0,"triangles":[300,80],
"colours":{"rock_a":"#7f8087","rock_b":"#565a66","crack":"#262a38","grass_a":"#eef2f7","grass_b":"#c9d6e6","wall":"#ffffff","roof":"#82807b","trim":"#6b5442"},"grass":0,"grass_above":900,"props":[{"type":"quilts",**q}]}
L=json.dumps(d,indent=1);open(B+'work/kitewake/sky/islands/long_breath_quilts.json','w').write(L);print('QUILTS',len(q['hang']))
