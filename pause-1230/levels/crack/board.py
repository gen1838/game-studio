"""board.py <plan.png> <picture stem> <out.jpg> <words.json>: one sheet for the owner"""
import sys,json
from PIL import Image,ImageDraw,ImageFont
ft=lambda s,b=False: ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf'%('-Bold' if b else ''),s)
w=json.load(open(sys.argv[4])); ink=(40,42,50)
im=Image.new('RGB',(1920,1000),(245,243,238)); H=[]
def lines(D,t,f,width):
    out=[];cur=''
    for word in t.split():
        if D.textlength(cur+' '+word,font=f)>width: out.append(cur);cur=word
        else: cur=(cur+' '+word).strip()
    return out+[cur]
M=ImageDraw.Draw(im); f=ft(24)
text=[]
for head,t in w['text']: text.append((head,lines(M,t,f,1840)))
top=90; tall=sum(38+len(l)*33+14 for _,l in text)
board=Image.new('RGB',(1920,top+900+2*400+30+tall+20),(245,243,238)); D=ImageDraw.Draw(board)
D.text((30,24),w['title'],font=ft(40,True),fill=ink); board.paste(Image.open(sys.argv[1]),(0,top))
y=top+900
for i,(n,c) in enumerate(w['pictures']):
    a=Image.open(sys.argv[2]+n+'.png').convert('RGB').resize((632,356)); x=4+(i%3)*640; yy=y+(i//3)*400
    board.paste(a,(x,yy)); D.text((x+6,yy+362),c,font=ft(20,True),fill=ink)
y+=820
for head,l in text:
    D.text((30,y),head,font=ft(26,True),fill=ink); y+=38
    for t in l: D.text((30,y),t,font=f,fill=ink); y+=33
    y+=14
board.save(sys.argv[3],quality=90)
