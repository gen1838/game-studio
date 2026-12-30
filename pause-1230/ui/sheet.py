from PIL import Image, ImageDraw, ImageFont
P='/home/user/game-studio/project/kitewake/ui/'; F='/usr/share/fonts/truetype/crosextra/Caladea-'
f=lambda n,i=0:ImageFont.truetype(F+('Italic' if i else 'Regular')+'.ttf',n); BG=(24,34,52); C=(240,230,204); w,h,g=960,540,24
def text(d,x,y,t,n=30,i=0): d.text((x,y),t,font=f(n,i),fill=C)
def still(n): return Image.open(n+'.png').convert('RGB')
W=3*w+4*g; V=Image.new('RGB',(W,1010+3*(h+g)+100),BG); d=ImageDraw.Draw(V)
p=Image.open(P+'paintings/2A-1.jpeg').convert('RGB').resize((1636,920),Image.LANCZOS); V.paste(p,(g,70)); text(d,g,20,'The painting you chose')
text(d,1636+3*g,20,'The same in the game, today')
for k,n in enumerate(('talk_day','slip_day')): V.paste(still(n).resize((808,454),Image.LANCZOS),(1636+3*g,70+k*466))
y=1010+20
for c,t in enumerate(('Calm flight','Talk','Attack from behind, right')): text(d,g+c*(w+g),y,t)
for r,(t,k) in enumerate((('bright cloud','day'),('dusk','dusk'),('night','night'))):
    for c,n in enumerate(('calm','talk','slip')): V.paste(still(f'{n}_{k}').resize((w,h),Image.LANCZOS),(g+c*(w+g),y+50+r*(h+g)))
V.save(P+'brush-stills.jpg',quality=90)
V=Image.new('RGB',(2*w+3*g,2*(h+70)+g),BG); d=ImageDraw.Draw(V)
for i,(n,t) in enumerate((('left_day','Attack from behind, left'),('behind_day','Attack from straight behind'),('ahead_day','Attack from ahead'),('hurt_day','The kite is hurt'))):
    x,y=g+i%2*(w+g),15+i//2*(h+70); text(d,x,y,t); V.paste(still(n).resize((w,h),Image.LANCZOS),(x,y+45))
V.save(P+'brush-stills-more.jpg',quality=90)
