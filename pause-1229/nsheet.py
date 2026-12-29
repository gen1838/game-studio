"""the owner's picture of Vesna in the new look"""
import json,glob;from PIL import Image,ImageDraw,ImageFont
F=ImageFont.truetype(sorted(p for p in glob.glob('/usr/share/fonts/**/*.ttf',recursive=True) if 'Sans' in p and not any(q in p for q in('Bold','Oblique','Mono')))[0],34)
f=json.load(open('fit.json'));BG=(233,241,244);K=lambda n:Image.open('sf/keep/%s.png'%n).convert('RGB')
def laid(path,k):
    d=Image.open(path).convert('RGB');_,s,x,y=f[k];c=Image.new('RGB',(1400,1400),BG);c.paste(d.resize((round(d.width*s),round(d.height*s)),3),(int(x),int(y)));return c
o=Image.new('RGB',(3000,3900),BG);D=ImageDraw.Draw(o)
def put(im,box,x,y,w,label): im=im.crop(box);h=round(w*im.height/im.width);o.paste(im.resize((w,h),3),(x,y+54));D.text((x+14,y+6),label,fill=(40,34,30),font=F);return h
H=(296,196,1179,1194);d=laid('vh/calm_head.png','head');m=K('n_head')
for i,(im,t) in enumerate(((d,'Approved drawing'),(m,'Game model in the new look'),(Image.blend(d,m,.5),'Drawing laid over the model'))): put(im,H,1000*i,0,1000,t)
y=1200;d=laid('/home/user/game-studio/project/kitewake/new-designs/vesna-gemini.png','body')
for i,(im,t,c) in enumerate(((d,'Approved drawing',690),(K('n_draw'),'Model, same angle',690),(K('n_front'),'Front',700),(K('n_side'),'Side',700),(K('n_back'),'Back',700))): put(im,(c-290,50,c+290,1390),600*i,y,600,t)
y=2660;put(K('n_hside'),(290,190,1180,1190),0,y,1000,'Side, close');put(K('n_hback'),(255,190,1145,1190),1000,y,1000,'Back, close')
put(K('n_fb'),(180,220,1380,790),2000,y,1000,'Flying');put(K('n_fa'),(120,340,1320,910),2000,y+590,1000,'Flying, as the player follows her')
o.save('nsheet.png');print(o.size)
