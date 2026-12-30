"""The lamps on the mirror's rim: waiting, answered, lost. 96 pixels a cell for 24 units. Cut like the bolts."""
from PIL import Image, ImageDraw; import math, sys
N,Q=96,8; im=Image.new('RGBA',(3*N*Q,N*Q)); d=ImageDraw.Draw(im)
INK=(26,30,44,255); BR=(222,160,58,255); BD=(168,108,34,255); CR=(255,246,214,255)
def disc(c,r,col,dx=0,dy=0): x=(c+.5)*N+dx; y=N/2+dy; d.ellipse([(x-r)*Q,(y-r)*Q,(x+r)*Q,(y+r)*Q],fill=col)
def ray(c,a,r0,r1,w,col):
    x,y=(c+.5)*N,N/2; u=(math.cos(a),math.sin(a)); n=(-u[1],u[0])
    d.polygon([((x+u[0]*r+n[0]*s)*Q,(y+u[1]*r+n[1]*s)*Q) for r,s in ((r0,w),(r1,w*.35),(r1,-w*.35),(r0,-w))],fill=col)
disc(0,17,INK); disc(0,13,BD); disc(0,13,INK,2,2); disc(0,8.5,(60,66,84,255))                          # waiting: a small dark glass
for k in range(8): ray(1,k*math.pi/4+.39,30,47.5,6.6,INK)
for k in range(8): ray(1,k*math.pi/4+.39,32.5,44.5,3.8,(255,214,96,255))
disc(1,25,INK); disc(1,21,(255,196,62,255)); disc(1,16,(255,232,140,255),-2,-2); disc(1,9,(255,255,246,255),-4,-4)   # answered: full, with rays
disc(2,29,INK); disc(2,24.5,CR); disc(2,17.5,INK); disc(2,13.5,(44,52,74,255))                          # lost: an empty ring
im.resize((3*N,N),Image.LANCZOS).save(sys.argv[1])
i=Image.open(sys.argv[1]); V=Image.new('RGB',(900,320))
for x,bg in ((0,(150,200,222)),(300,(214,184,160)),(600,(28,46,96))):
    V.paste(bg,(x,0,x+300,320)); V.paste(i,(x+6,5),i); D=ImageDraw.Draw(V); D.ellipse([x+60,125,x+240,305],outline=BR,width=14)
    for k in range(12):
        a=k*math.pi/6-math.pi/2; c=0 if k>8 else (2 if k in(3,7) else 1); s=i.crop((c*N,0,c*N+N,N)).resize((36,36),Image.LANCZOS); V.paste(s,(int(x+150+83*math.cos(a)-18),int(215+83*math.sin(a)-18)),s)
V.save('brush/out/see_lamps.png')
