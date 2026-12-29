import sys
from PIL import Image,ImageDraw,ImageFont
F=lambda s,b=1:ImageFont.truetype('/usr/share/fonts/truetype/crosextra/Carlito-%s.ttf'%('Bold' if b else 'Regular'),s)
def grid(out,cells,cols,w,title,sub='',gap=24,head=150,cap=54):
    h=w*9//16; rows=(len(cells)+cols-1)//cols
    W=Image.new('RGB',(cols*w+(cols+1)*gap,head+rows*(h+cap+gap)+gap),(238,241,240)); d=ImageDraw.Draw(W)
    d.text((gap,22),title,font=F(58),fill=(30,50,72)); d.text((gap,94),sub,font=F(32,0),fill=(60,75,90))
    for i,(p,c) in enumerate(cells):
        x=gap+(i%cols)*(w+gap); y=head+(i//cols)*(h+cap+gap)
        if p: W.paste(Image.open(p).convert('RGB').resize((w,h),Image.LANCZOS),(x,y))
        d.text((x+4,y+h+8),c,font=F(32),fill=(30,50,72))
    W.save(out)
if __name__=='__main__':
    grid('out/first_look.png',[(f'out/{l}_{s}.png',f'{n}: {c}') for l,n in (('A','A Sailcloth'),('B','B Clear sky'),('C','C Harbour things')) for s,c in (('title','title'),('fight','a fight'))],2,1200,'Kitewake, three directions: first look','Real pictures of the new look behind them, some still at half size. Sharp ones are on their way.')
