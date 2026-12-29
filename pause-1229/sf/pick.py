import sys;from PIL import Image     # pic.py out.png cols size names...
c,s=int(sys.argv[2]),int(sys.argv[3]);n=sys.argv[4:];o=Image.new('RGB',(c*s,-(-len(n)//c)*s))
for i,k in enumerate(n): o.paste(Image.open('keep/%s.png'%k if '/' not in k else k).convert('RGB').resize((s,s),3),(i%c*s,i//c*s))
o.save(sys.argv[1])
