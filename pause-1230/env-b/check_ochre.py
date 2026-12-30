# D57: no ochre wall colour in Halfloaf's row houses. Run before every bake: python3 check_ochre.py <folder with halfloaf_*.glb> [recipe.json]
import json,struct,sys,os
lin=lambda h:tuple((c/12.92 if c<=.04045 else ((c+.055)/1.055)**2.4)*65535 for c in(int(h[i:i+2],16)/255 for i in(1,3,5)))
O={h:lin(h) for h in '#e6bd82 #cda16b #e4d0aa #dfbb86 #d9bd92 #d6b488 #c2a47c #cdb185'.split()};bad=0
for n in('low','store','tall','house','mill','belltower'):
    p=f'{sys.argv[1]}/halfloaf_{n}.glb';d=open(p,'rb').read();N=struct.unpack('<I',d[12:16])[0];j=json.loads(d[20:20+N]);b=28+N;hit={}
    for m in j['meshes']:
        for q in m['primitives']:
            def at(k):
                a=j['accessors'][q['attributes'][k]];v=j['bufferViews'][a['bufferView']];return b+v.get('byteOffset',0)+a.get('byteOffset',0),v.get('byteStride') or 8,a['count']
            co,cs,c=at('COLOR_0');uo,us,_=at('TEXCOORD_0')
            for i in range(c):
                if round(struct.unpack_from('<f',d,uo+i*us)[0])!=12:continue
                v=struct.unpack_from('<3H',d,co+i*cs)
                for h,o in O.items():
                    if max(abs(x/y-1) for x,y in zip(v,o))<.06:hit[h]=hit.get(h,0)+1
    row=n in('low','store','tall');bad+=bool(row and hit);print(n,'FAIL' if row and hit else 'PASS' if row else 'stays ochre',hit)
if len(sys.argv)>2:
    s=open(sys.argv[2]).read().lower();h=[x for x in O if x in s];print('recipe',h or 'PASS');bad+=bool(h)
sys.exit(bad)
