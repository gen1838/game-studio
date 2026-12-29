import subprocess
from glyph import word
H='/tmp/claude-0/s/599889995537/scratchpad/ui/design'
def wm(x,y,h,fill,gap,wide):
    ls,w=word('KITEWAKE','C',gap,wide); s=h/100
    return f'<g transform="translate({x} {y}) scale({s})">'+''.join(f'<path d="{d}" fill="{fill}"/>' for d in ls)+'</g>',w*s
def board(name,w,h,body,bg):
    f=f'{H}/html/t_{name}.html'
    defs='''<filter id=cut x="-5%" y="-10%" width="110%" height="120%"><feGaussianBlur in="SourceAlpha" stdDeviation="2.2" result="b"/><feOffset in="b" dx="4" dy="5" result="o"/><feComposite in="SourceAlpha" in2="o" operator="out" result="in"/><feFlood flood-color="#2a1a10" flood-opacity=".75"/><feComposite in2="in" operator="in" result="dark"/><feOffset in="SourceAlpha" dx="3" dy="4" result="lo"/><feComposite in="lo" in2="SourceAlpha" operator="out" result="lip"/><feFlood flood-color="#ffe9c4" flood-opacity=".7"/><feComposite in2="lip" operator="in" result="light"/><feMerge><feMergeNode in="light"/><feMergeNode in="SourceGraphic"/><feMergeNode in="dark"/></feMerge></filter>
<filter id=soft><feDropShadow dx='2' dy='3' stdDeviation='0' flood-color='#ffd9a0' flood-opacity='.55'/></filter><filter id=worn><feTurbulence type="fractalNoise" baseFrequency=".008 .09" numOctaves="3" seed="4" result="n"/><feColorMatrix in="n" values="0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 -9 6.6" result="m"/><feComposite in="SourceGraphic" in2="m" operator="in"/></filter>'''
    open(f,'w').write(f'<meta charset=utf8><style>*{{margin:0}}</style><svg width={w} height={h} viewBox="0 0 {w} {h}" xmlns="http://www.w3.org/2000/svg" font-family="Carlito"><defs>{defs}</defs><rect width="{w}" height="{h}" fill="{bg}"/>{body}</svg>')
    subprocess.run(['google-chrome','--headless=new','--no-sandbox','--hide-scrollbars','--allow-file-access-from-files',f'--window-size={w},{h}',f'--screenshot={H}/parts/c_{name}.png','file://'+f],stderr=subprocess.DEVNULL,stdout=subprocess.DEVNULL,timeout=60)
WOOD='#7a5c40'; CREAM='#fff3dc'; DARK='#2f2a30'
g,w=wm(0,0,250,CREAM,17,17)
board('name',1840,400,f'<g transform="translate({(1840-w)/2} 75)" filter="url(#cut)">{g}</g>',WOOD)
def line(s,x,y,size,col,wt=700,f='cut'): return f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{wt}" fill="{col}" filter="url(#{f})">{s}</text>'
board('fly',1240,300,f'<rect width="1240" height="300" fill="#e27a2c" filter="url(#worn)"/>'+line('Fly on',90,160,160,DARK,700,'soft')+line('Flight 3, First Whistle',94,256,88,DARK,700,'soft'),'#a5835e')
for i,(n,s) in enumerate([('practise','Practise flying'),('choose','Choose a flight'),('settings','Settings'),('leave','Leave the game')]):
    board(n,960,190,line(s,56,132,112,CREAM),['#6b4f37','#70533a','#684c35','#6d5138'][i])

P='#f6ecd6'; INKK='#2b2a33'; RED='#a33a12'
def paper(name,w,h,body): board(name,w,h,f'<rect x="14" y="14" width="{w-28}" height="{h-28}" fill="none" stroke="#d8c6a2" stroke-width="3"/>'+body,P)
def tx(s,x,y,size,col=INKK,wt=700,a='start'): return f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{wt}" fill="{col}" text-anchor="{a}">{s}</text>'
S=H+'/scout/'
paper('note',900,1000,tx('Next, flight 3',60,96,52,RED)+tx('First Whistle',56,206,122)+tx('Fight Barnaby',60,292,66,INKK,400)+tx('for the lane book.',60,366,66,INKK,400)+f'<image href="file://{S}f1b.png" x="60" y="420" width="780" height="439"/>')
board('flyon',900,250,f'<rect width="900" height="250" fill="#e27a2c" filter="url(#worn)"/>'+tx('Fly on',70,176,160,DARK),'#a5835e')
board('book',620,800,f'<rect width="620" height="800" fill="#2f4a78"/><rect x="26" y="26" width="568" height="748" fill="none" stroke="#dcb566" stroke-width="7"/><rect x="0" width="52" height="800" fill="#22365c"/><rect x="100" y="150" width="430" height="230" rx="8" fill="{P}"/>'+tx('The',315,240,80,INKK,700,'middle')+tx('lane book',315,328,88,INKK,700,'middle')+'<path d="M120 640 q90 -40 180 0 t190 0" stroke="#dcb566" stroke-width="8" fill="none"/>','#2f4a78')
isl=lambda x,y,s:f'<g transform="translate({x} {y}) scale({s})"><path d="M-50 0 Q0 -90 50 0 Q30 60 0 90 Q-30 60 -50 0z" fill="#b99e78"/><path d="M-54 0 Q0 -26 54 0 Q0 18 -54 0z" fill="#93ad5c"/></g>'
paper('map',1000,700,'<path d="M150 540 C300 420 330 300 480 330 S760 420 860 190" stroke="#a33a12" stroke-width="8" stroke-dasharray="26 18" fill="none"/>'+isl(150,540,1.2)+isl(480,330,1.3)+isl(860,190,1.2)+isl(700,520,.8)+tx('Choose a flight',60,118,100))
for n,s_ in [('n_practise','Practise flying'),('n_settings','Settings'),('n_title','Title screen')]: board(n,900,190,line(s_,50,134,116,CREAM),'#6b4f37')
pics=['t5','t8','f1b','f4a','t6','f3a','t7']; names=['The Letter',"Pasco's Stairs",'First Whistle','Five in a Day','Ring for Ladle','Out of the Sun','Nine to Me']
for i,(p,n) in enumerate(zip(pics,names)):
    done=f'<g transform="translate(610 505) scale(3)"><circle cx="0" cy="0" r="17" fill="#fffaf0" stroke="#2b2a33" stroke-width="2.6"/><path d="M-8 0 l6 7 l11 -14" fill="none" stroke="#2b2a33" stroke-width="4.4" stroke-linecap="round"/></g>' if i<3 else ''
    img=f'<image href="file://{S}{p}.png" x="36" y="36" width="648" height="390" preserveAspectRatio="xMidYMid slice"/>'+('' if i<4 else f'<rect x="36" y="36" width="648" height="390" fill="{P}" opacity=".62"/>')
    paper(f'card{i}',720,600,img+tx(f'{i+1}',40,520,60,RED)+tx(n,96,520,72)+done)
paper('detail',900,520,tx('First Whistle',56,130,116)+tx('Fight Barnaby for the lane book.',60,214,56,INKK,400)+tx('Morning, over Shrug.',60,284,56,INKK,400)+tx('Flown',60,372,60,RED))
board('n_choose',1200,200,line('Choose a flight',60,142,124,CREAM),WOOD)
board('n_back',560,190,line('Back',56,134,116,CREAM),'#8d6c4c')
