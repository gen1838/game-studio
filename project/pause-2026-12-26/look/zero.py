import sys
F=sys.argv[1]
src=open('/tmp/claude-0/s/599889995537/scratchpad/look/skin.py').read().split("for nd in")[0]; exec(src)
for nd in j['nodes']:
    if 'mesh' in nd:
        for p in j['meshes'][nd['mesh']]['primitives']:
            if 'COLOR_0' not in p['attributes']: continue
            C=acc(p['attributes']['COLOR_0']); I=acc(p['indices']).astype(int).reshape(-1,3)
            if C.shape[1]>3: print(nd['name'],p.get('material'),len(I),'all zero',(C[I][:,:,3].max(1)<=0.001).sum())
