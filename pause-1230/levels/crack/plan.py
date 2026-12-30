"""plan.py <layout.json> <folder> <out.png> <flown "good" seconds per knot, json> : the course from above and from the side"""
import json,sys,numpy as np
from PIL import Image,ImageDraw,ImageFont
L=json.load(open(sys.argv[1])); F=sys.argv[2]; sec=json.loads(sys.argv[4])
d=np.load(F+'/f.npz'); f=d['f']; lo=d['lo']; C=float(d['c']); W=json.load(open(F+'/way.json')); way=np.array(W['way'])
ft=lambda s,b=False: ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf'%('-Bold' if b else ''),s)
im=Image.new('RGB',(1920,900),(245,243,238)); D=ImageDraw.Draw(im)
ink=(40,42,50); red=(200,60,30); blue=(40,100,170); grey=(150,152,160)
# from above: rock 4 m above the line, sampled along the nearest point
sc=2.85; ox,oz=-335,-184
P=lambda x,z:(30+(x-ox)*sc,70+(z-oz)*sc)
def ell(cx,cz,r,**k): a=P(cx-r,cz-r);b=P(cx+r,cz+r); D.ellipse([*a,*b],**k)
ell(-135,0,125,fill=(214,226,196),outline=(150,165,130),width=3); ell(-150,0,84,fill=(222,206,180),outline=(180,160,130),width=2); ell(-150,0,52,fill=(208,190,160)); 
ys=way[:,1]; n=f.shape
X=lo[0]+C*np.arange(n[0]); Z=lo[2]+C*np.arange(n[2])
gx,gz=np.meshgrid(X,Z,indexing='ij'); q=np.stack([gx,gz],-1).reshape(-1,2)
dist=((q[:,None]-way[None][:,:,[0,2]])**2).sum(-1); j=dist.argmin(1); near=np.sqrt(dist.min(1))
iy=np.clip(((ys[j]+3-lo[1])/C).round().astype(int),0,n[1]-1); g=f.reshape(n)[np.repeat(np.arange(n[0]),n[2]),iy,np.tile(np.arange(n[2]),n[0])]
g=np.where((near<44)|((near<64)&(q[:,1]<-120)&(q[:,0]>-150)&(q[:,0]<-80)),g,3.0).reshape(n[0],n[2]).T.astype('float32')
w_,h_=int(n[0]*C*sc),int(n[2]*C*sc); G=np.array(Image.fromarray(g).resize((w_,h_),Image.BICUBIC))
o=P(X[0]-C/2,Z[0]-C/2); im.paste(grey,(int(o[0]),int(o[1])),Image.fromarray(((G<0)*255).astype('uint8')))
D.rectangle([1130,0,1920,900],fill=(245,243,238)); D.rectangle([0,760,1130,900],fill=(245,243,238))
line=[P(a[0],a[2]) for a in way]; line=[p for p in line if 0<p[0]<1120]
D.line(line,fill=red,width=6)
if W['bold']:
    b=[P(a[0],a[2]) for a in W['bold']]; b=[p for p in b if p[0]<1120]
    for i in range(0,len(b)-1,2): D.line(b[i:i+2],fill=blue,width=6)
for x,_,z in [q for q in json.load(open(F+'/people.json')) if len(q)==3]: a=P(x,z); D.ellipse([a[0]-3,a[1]-3,a[0]+3,a[1]+3],fill=(20,20,20))
a=P(-15,-30);b=P(15,30); D.rectangle([*a,*b],fill=(170,120,70)); D.text((a[0]-4,b[1]+4),'harbour',font=ft(18),fill=ink)
D.text((30,18),L['name']+', from above',font=ft(30,True),fill=ink)
far=0
for k in W['knots']:
    if k['name'] not in sec: continue
    i=min(int(k['m']/3),len(way)-1); p=P(way[i,0],way[i,2])
    if p[0]>1100: continue
    D.ellipse([p[0]-8,p[1]-8,p[0]+8,p[1]+8],fill='white',outline=red,width=3)
    dx,dy=L.get('labels',{}).get(k['name'],[12,-34]); t='%s  %.1f s'%(k['name'],sec[k['name']])
    w=D.textlength(t,font=ft(19,True)); D.rectangle([p[0]+dx-4,p[1]+dy-2,p[0]+dx+w+4,p[1]+dy+24],fill=(255,255,255)); D.text((p[0]+dx,p[1]+dy),t,font=ft(19,True),fill=ink)
D.line([(860,730),(860+50*sc,730)],fill=ink,width=5); D.text((860,700),'50 m',font=ft(18),fill=ink)
# from the side: height over metres flown
ex=lambda m:1170+m*1.95; ey=lambda y:740-(y-100)*2.9
D.text((1160,18),'From the side',font=ft(30,True),fill=ink)
m=np.arange(len(way))*3
top=np.interp(m,[k['m'] for k in L['knots']],[k['y']+min(k.get('outer',k.get('top',0)),k.get('up',60)) for k in L['knots']]); fl=np.interp(m,[k['m'] for k in L['knots']],[k['y']-k.get('down',14) for k in L['knots']]); ro=np.interp(m,[k['m'] for k in L['knots']],[k['y']+k.get('up',60) for k in L['knots']])
on=[i for i in range(len(m)) if L['rock'][0]<=m[i]<=L['rock'][1]]
D.polygon([(ex(m[i]),ey(top[i])) for i in on]+[(ex(m[i]),ey(fl[i]-10)) for i in on[::-1]],fill=(200,202,208))
D.polygon([(ex(m[i]),ey(fl[i])) for i in on]+[(ex(m[i]),ey(fl[i]-10)) for i in on[::-1]],fill=grey)
c=[i for i in on if ro[i]<ys[i]+34]
if len(c)>1: D.polygon([(ex(m[i]),ey(ro[i])) for i in c]+[(ex(m[i]),ey(ro[i]+12)) for i in c[::-1]],fill=grey)
D.line([(ex(0),ey(148)),(1910,ey(148))],fill=(120,150,90),width=2); D.text((1172,ey(148)-24),'meadow, 148 m',font=ft(16),fill=(90,120,60))
D.line([(ex(a),ey(b)) for a,b in zip(m,ys) if ex(a)<1910],fill=red,width=6)
for n_,k in enumerate(W['knots']):
    if k['name'] not in sec or ex(k['m'])>1880: continue
    i=min(int(k['m']/3),len(way)-1); p=(ex(k['m']),ey(ys[i])); D.ellipse([p[0]-7,p[1]-7,p[0]+7,p[1]+7],fill='white',outline=red,width=3)
    t=Image.new('L',(150,24)); ImageDraw.Draw(t).text((0,0),k['name'],font=ft(17,True),fill=255); t=t.rotate(55,expand=True); im.paste(ink,(int(p[0]-6),int(p[1]-18-t.size[1])),t)
for i,(c_,t) in enumerate([(red,'the safe line: brake in the hall, go round the last bend'),(blue,L.get('bold_words','the bold line: no brake, through the gap'))]):
    if i and not W['bold']: continue
    D.line([(30,790+i*40),(90,790+i*40)],fill=c_,width=7); D.text((105,777+i*40),t,font=ft(21),fill=ink)
D.text((30,855),'Seconds: flown in the game with the real kite by a scripted pilot. Black dots: people watching.',font=ft(19),fill=(90,90,100))
im.save(sys.argv[3])
