# Sheets, film strip and the colour-blind check of the red.
import glob,os,sys
import numpy as np
from PIL import Image, ImageDraw
U='/tmp/claude-0/s/599889995537/scratchpad/ui/'
def sheet(files,out,cols,w):
    ims=[]
    for f in files:
        i=Image.open(f).convert('RGB'); i=i.resize((w,round(i.height*w/i.width)),Image.LANCZOS)
        ImageDraw.Draw(i).text((6,i.height-14),os.path.basename(f)[:-4],fill='yellow'); ims.append(i)
    if not ims: print('no pictures for',out); return
    rows=[ims[i:i+cols] for i in range(0,len(ims),cols)]; h=[max(i.height for i in r) for r in rows]
    s=Image.new('RGB',(w*cols,sum(h)))
    y=0
    for r,t in zip(rows,h):
        for x,i in enumerate(r): s.paste(i,(x*w,y))
        y+=t
    s.save(out,quality=88); print(os.path.basename(out),s.size,len(ims),'pictures')
for n in ('hd','hd150','w','s10','s43','s43big'):
    sheet(sorted(glob.glob(U+'dispshot/%s_*.png'%n)),U+'see_%s.jpg'%n,4 if n!='w' else 3,640)
sheet([U+'dispfilm/film_%d.png'%i for i in range(8) if os.path.exists(U+'dispfilm/film_%d.png'%i)],U+'see_film.jpg',4,800)
# Machado 2009, full strength, on linear light
M={'protan':[[.152286,1.052583,-.204868],[.114503,.786281,.099216],[-.003882,-.048116,1.051998]],
'deutan':[[.367322,.860646,-.227968],[.280085,.672501,.047413],[-.011820,.042940,.968881]],
'tritan':[[1.255528,-.076749,-.178779],[-.078411,.930809,.147602],[.004733,.691367,.303900]]}
lin=lambda c:np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
srgb=lambda c:np.where(c<=.0031308,c*12.92,1.055*np.clip(c,0,1)**(1/2.4)-.055)
lum=lambda c:c@np.array([.2126,.7152,.0722])
con=lambda a,b:(max(a,b)+.05)/(min(a,b)+.05)
red=None; cream=lin(np.array([0xf0,0xe6,0xcc])/255); blue=lin(np.array([0x21,0x35,0x54])/255); night=lin(np.array([0x10,0x1a,0x2c])/255)
seen=[]
for name in ('hd_right','hd_right_dusk','hd_right_night'):
    f=U+'dispshot/%s.png'%name
    if not os.path.exists(f): continue
    im=np.asarray(Image.open(f).convert('RGB'))/255.; L=lin(im)
    paint=np.array([0xb4,0x2c,0x2a] if 'night' in name else [0x9a,0x20,0x20])/255; red=lin(paint)
    d=np.abs(im-paint).sum(2)<.25
    from PIL import ImageFilter
    near=np.asarray(Image.fromarray((d*255).astype('uint8')).resize((480,270)).filter(ImageFilter.MaxFilter(15)).resize((im.shape[1],im.shape[0])))>127
    round_=near&~d
    if 'night' in name:
        wide=np.asarray(Image.fromarray((d*255).astype('uint8')).filter(ImageFilter.MaxFilter(9)))>127; rim=wide&~d
        light=rim&(lum(L)>.35); print('night edge: %d%% of the rim is light, light edge against the sky %.1f'%(100*light.sum()/max(rim.sum(),1),con(np.median(lum(L[light])) if light.any() else 0,np.median(lum(L[round_])))))
    for eye,m in [('normal',np.eye(3).tolist())]+list(M.items()):
        m=np.array(m); t=lambda c:np.clip(c@m.T,0,1)
        bg=np.median(lum(t(L[round_])))if round_.any() else 0
        print('%-15s %-7s word on red %.1f, red against what is round it %.1f, against blue paint %.1f'%(name,eye,con(lum(t(cream)),lum(t(red))),con(bg,lum(t(red))),con(lum(t(night if 'night' in name else blue)),lum(t(red)))))
        if eye!='normal': seen.append(Image.fromarray((srgb(t(L))*255).astype('uint8')).resize((640,round(640*im.shape[0]/im.shape[1]))))
if seen:
    s=Image.new('RGB',(1920,seen[0].height*(len(seen)//3)))
    for i,x in enumerate(seen): s.paste(x,(i%3*640,i//3*x.height))
    s.save(U+'see_colour_blind.jpg',quality=88)
