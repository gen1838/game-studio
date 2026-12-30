# reads the failed doors of halfloaf from check7_run.log and leaves those houses out
import re,json
B='/tmp/claude-0/s/599889995537/scratchpad/env-b/';f=B+'work/kitewake/sky/islands/halfloaf.json'
bad=[[float(a),float(b)] for a,b in re.findall(r'NOTE halfloaf halfloaf_\w+ at \(([-\d.]+), [-\d.]+, ([-\d.]+)\)',open(B+'check7_run.log').read())]
d=json.load(open(f))
for m in d['machines']:
    if m['type']=='town':m['leave']+=bad
json.dump(d,open(f,'w'),indent=1,ensure_ascii=False);print('LEFT OUT',bad)
