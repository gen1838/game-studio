from PIL import Image,ImageDraw,ImageFont; import numpy as np,glob
D='/home/user/game-studio/project/art/kitewake/look-mockups/'
lum=lambda a:(np.where(a/255.<=.04045,a/255./12.92,((a/255.+.055)/1.055)**2.4))@[.2126,.7152,.0722]
R=lambda p:np.asarray(Image.open(p).convert('RGB')).astype(float); crops={}
for v,n in(('3','rock'),('4','sky')):
    a=R(f'out/v{v}s.png');b=R(f'out/v{v}n.png'); box=(slice(460,620),slice(860,1060)); A,B=a[box],b[box]; m=abs(A-B).max(2)>24
    m[:, :40]=False; m[:, -40:]=False; ys,xs=np.where(m); la,lb=lum(A),lum(B); c=np.maximum((la+.05)/(lb+.05),(lb+.05)/(la+.05))[m]
    print(n,'pixels',m.sum(),'strongest60 %.1f mean %.1f'%(np.sort(c)[-60:].mean(),c.mean()))
    cx,cy=860+(xs.min()+xs.max())//2,460+(ys.min()+ys.max())//2; crops[v]=Image.fromarray(a.astype('uint8')).crop((cx-48,cy-27,cx+48,cy+27)).resize((480,270),Image.NEAREST)
f=sorted(p for p in glob.glob('/usr/share/fonts/**/*.ttf',recursive=True) if 'Bold' in p and 'Sans' in p)[0]; F=ImageFont.truetype(f,40)
for k,p in {'view1-in-flight':'v1s','view2-close':'v2s','view3-rival-before-rock':'v3s','view3-rival-before-sky':'v4s','view4-evening':'v1e','tam-with-lines':'v6s','tam-without-lines':'v5s'}.items(): Image.open(f'out/{p}.png').convert('RGB').save(f'{D}F-{k}.png')
W,H,B=1280,720,64; G=[[('Today','v1o'),('New look','v1s')],[('Today','v2o'),('New look','v2s')],[('Rival at 150 m, before rock','v3s'),('Rival at 150 m, before cloud','v4s')],[('Tam with thin lines','v6s'),('Tam without lines','v5s')],[('Evening','v1e'),('Evening','v3e')]]
o=Image.new('RGB',(W*2+20,(H+B)*len(G)),(24,26,30)); d=ImageDraw.Draw(o)
for r,row in enumerate(G):
    for c,(t,p) in enumerate(row):
        x,y=c*(W+20),r*(H+B); d.text((x+14,y+8),t,fill=(245,245,240),font=F); o.paste(Image.open(f'out/{p}.png').convert('RGB').resize((W,H),Image.LANCZOS),(x,y+B))
        if r==2:
            X,Y=x+W-500,y+B+20; o.paste(crops['34'[c]],(X,Y)); d.rectangle((X-2,Y-2,X+481,Y+271),outline='white',width=3); d.text((X+10,Y+6),'enlarged',fill='white',font=ImageFont.truetype(f,26),stroke_width=2,stroke_fill='black')
o.save(D+'sheet-F-new-look.png'); o.resize((1300,1960),Image.LANCZOS).save('t.png')
