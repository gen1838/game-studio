import json,os
def sub(p,rs):
    s=open(p).read()
    for a,b in rs:
        assert s.count(a)==1,(p,a,s.count(a)); s=s.replace(a,b)
    open(p+'.n','w').write(s); os.replace(p+'.n',p)
sub('look/soft/soft_paint.gdshader',[('own.r > 0.3 && own.r > own.g * 1.9','what == S_CLAY && own.r > own.g * 1.35')])
old="""	if (COLOR.a > 0.91 && COLOR.a < 0.98 && own.r > 0.3 && own.r > own.g * 1.9) // tiles of an older roof: SkyPieces gives a house its age in COLOR.a
		own *= COLOR.a > 0.94 ? vec3(0.70, 0.82, 0.95) : vec3(0.47, 0.70, 0.95);
"""
s=open('look/soft/soft_piece.gdshader').read(); assert old in s; s=s.replace(old,'')
i=s.index('	int what = kind == -2'); j=s.index('\n',i)+1
s=s[:j]+old.replace('own.r > 0.3 && own.r > own.g * 1.9','what == S_CLAY && own.r > own.g * 1.35')+s[j:]
open('look/soft/soft_piece.gdshader','w').write(s)
sub('sky/place_things.gd',[
('				if not free.call(middle + side * (start + end) * 0.5 + along * (a + b) * 0.5):\n','				if [Vector2(start, a), Vector2(end, a), Vector2(start, b), Vector2(end, b)].any(func(q: Vector2) -> bool: return not free.call(middle + side * q.x + along * q.y)): # nor over the rim\n')])
p='sky/islands/halfloaf.json';d=json.load(open(p))
for m in d['machines']:
    if m['type']=='street' and m['wide']==5 and abs(m['through'][-1][0]-104.6)<3: m['through']+=[[97,133],[78,132],[60,126],[45,120]]; print('street',m['through'])
    if m['type']=='fields':
        m['plots'][2].update(at=[78,161],size=[30,22]); m['plots'][3].update(at=[-70,152],size=[52,22]); print(m['plots'][2:])
json.dump(d,open(p+'.n','w'),indent=1,ensure_ascii=False); os.replace(p+'.n',p)
