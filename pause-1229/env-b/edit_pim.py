import json,os
os.chdir('/tmp/claude-0/s/599889995537/scratchpad/env-b/work/kitewake')
def ed(p,*rs):
    s=open(p).read()
    for a,b in rs:
        assert s.count(a)==1,(p,a,s.count(a)); s=s.replace(a,b)
    if p.endswith('json'): json.loads(s)
    open(p,'w').write(s)
ed('flights/map.json',('"pim": {"at": [1000, 152, 2812]','"pim": {"at": [1000, 170, 2812]'),
 ('"foot": 46, "top": 24, "height": 20}\n      ],\n      "bite"','"foot": 46, "top": 24, "height": 20},\n        {"at": [1000, 150, 2770], "foot": 31, "top": 20, "height": 19}\n      ],\n      "bite"'),
 ("Pim's on the south rim.","Pim's on its own rock on the south rim, high enough to start from."))
ed('sky/islands/halfloaf.json',('"1": {"levels": [0, 10], "pow": 0.6}}','"1": {"levels": [0, 10], "pow": 0.6}, "2": {"levels": [0, 19], "pow": 0.5}}'),
 ('  "winch": "harbour_winch",\n','  "winch": "harbour_winch",\n  "bells": {"pim": {"at": [-12, 162], "high": 5}},\n'),
 ('[66, 122], [36, 152], [4, 172], [-40, 178]]','[66, 120], [42, 142], [24, 146], [6, 142]]'),
 (', [84, 1, "low"], [110, 1, "low"], [122, -1, "low"], [134, 1, "tall"]]}',', [84, 1, "low"], [100, 1, "low"]]}'),
 ('{"type": "street", "colour": "#cba36c", "wide": 3, "steam": 0, "through": [[4, 172], [0, 184], [-2, 194]], "houses": [[14, 1, "low"]]}','{"type": "round_stair", "axis": [0, 170], "far": 36, "climb": [0, 19], "start": -1.7, "grade": 0.62},\n    {"type": "one", "what": "halfloaf_tall", "at": [8, 164], "yaw": 3.1416},\n    {"type": "street", "colour": "#cba36c", "wide": 3, "steam": 0.6, "through": [[-36, 180], [-62, 172], [-88, 160]], "houses": [[12, 1, "low"], [24, -1, "low"], [36, 1, "tall"], [48, -1, "low"]]}'))
ed('sky/place_things.gd',("		var r := 66.0\n",'		var r: float = p.get("far", 66.0)\n'))
print('ok')
