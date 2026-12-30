from brush import *
# letters 100 high; each a list of brush movements, as a sign painter would make them
A={'S':(62,[[(56,14),(40,2),(16,8),(12,28),(34,46),(54,62),(50,88),(26,99),(4,86)]]),
 'L':(52,[[(14,0),(11,50),(9,94)],[(6,93),(30,95),(52,90)]]),
 'I':(20,[[(12,0),(10,50),(8,99)]]),
 'P':(58,[[(13,3),(10,50),(8,100)],[(8,8),(34,1),(54,16),(48,42),(26,52),(12,50)]]),
 '!':(20,[[(15,0),(12,34),(9,68)],[(6,90),(7,97)]]),
 'W':(92,[[(4,0),(14,52),(24,97)],[(24,97),(36,58),(46,22)],[(46,22),(56,60),(66,97)],[(66,97),(78,50),(90,0)]]),
 'H':(64,[[(12,0),(10,50),(8,99)],[(56,0),(54,50),(53,99)],[(10,51),(32,49),(54,48)]]),
 'T':(62,[[(2,8),(32,5),(62,2)],[(33,5),(31,50),(29,99)]]),
 'E':(52,[[(13,2),(10,50),(8,98)],[(12,7),(32,5),(50,2)],[(10,50),(28,48),(44,46)],[(8,95),(30,95),(51,91)]])}
def word(w,path,seed,h=150,wide=28,lean=-.16):
    z=h/100; gap=15; tot=sum(A[c][0]+gap for c in w)*z; s=Sheet(int(tot+90),int(h+90),seed); j=s.rng.uniform; x=52; n=sum(len(A[c][1]) for c in w); i=0
    for c in w:
        ww,ps=A[c]; dy=j(-4,4)
        for p in ps:
            q=[(x+(a+j(-1.2,1.2))*z+(b-50)*z*lean,44+dy+(b+j(-1.2,1.2))*z) for a,b in p]; dot=len(p)==2
            s.curve(q,wide*(1.05 if dot else j(.92,1.08)),start=i/n*.8,end=(i+1)/n*.8+.15,load=3.4,dry=1.7,lift=.80,rough=.55,tone=j(-.03,.06)); i+=1
        x+=(ww+gap)*z
    return s.save(path)
def bolts(path):   # five hands of the same bolt, then the same five spent: short and thick, a solid head, two stubby feathers
    s=Sheet(5*64,2*104,5); j=s.rng.uniform; F=dict(load=3.8,dry=.2,lift=1.3,rough=.18)
    for i in range(5):
        x,y=i*64+32,53; l=.20+j(-.03,.03); o=lambda a,b:(x+a-b*l,y+b)
        s.curve([o(0,36),o(j(-1,1),4),o(0,-18)],10.5,load=3.6,dry=.9,lift=1.0,rough=.35)
        for a in (-7,-3.5,0,3.5,7): s.curve([o(a*.1,-43+abs(a)*.5),o(a*.65,-31),o(a,-19)],7,**F)          # the head, filled
        for m in (-1,1): s.curve([o(m*5,16),o(m*9,26),o(m*10,j(39,43))],7,load=3.5,dry=.8,lift=1.05,rough=.4)
        y+=104; s.curve([o(0,32),o(0,0),o(0,-34)],6,load=2.5,dry=1.0,lift=.85,rough=.9)
    return s.save(path)
if __name__=='__main__':
    W=Image.new('RGB',(1500,760),(34,53,84)); y=10
    def put(p,x,y,bg=None):
        im=np.asarray(Image.open(p)).astype(float); t=im[...,:1]/255; rgb=np.array([214,196,160])*(1-t)+np.array([255,250,234])*t
        o=Image.fromarray(np.dstack([rgb,im[...,3]]).astype('uint8'),'RGBA')
        if bg: W.paste(bg,(x-5,y-5,x+o.width+5,y+o.height+5))
        W.paste(o,(x,y),o); return o
    word('SLIP!','out/slip.png',11); word('WHISTLE!','out/whistle.png',4); bolts('out/bolts.png')
    put('out/slip.png',10,10,(150,32,32)); put('out/whistle.png',10,260,(150,32,32)); b=put('out/bolts.png',10,500)
    W.paste(b.resize((b.width*3//8,b.height*3//8),Image.LANCZOS),(500,600),b.resize((b.width*3//8,b.height*3//8),Image.LANCZOS))
    W.save('out/see_marks.png')
