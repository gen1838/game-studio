import sys; from PIL import Image
D='/home/user/game-studio/project/kitewake/new-designs/'; out,*P=sys.argv[1:]; I=[Image.open(p if '/' in p or not p.startswith('house-') else D+p).convert('RGB') for p in P]
I=[i.crop((int(i.width*.12),0,int(i.width*.88),int(i.height*.72))) if p.startswith('house-') else i for i,p in zip(I,P)]; I=[i.resize((round(700*i.width/i.height),700)) for i in I]
o=Image.new('RGB',(sum(i.width for i in I)+10*len(I),700),'white'); x=0
for i in I: o.paste(i,(x,0)); x+=i.width+10
o.save(out)
