import importlib.util,sys,math
src=open('boards.py').read(); src=src[:src.index("g,w=wm(0,0,250")]; exec(src)
def line(s,x,y,size,col,wt=700,f='cut'): return f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{wt}" fill="{col}" filter="url(#{f})">{s}</text>'
P='#f3e7cd'; INKK='#2b2a33'; RED='#a33a12'; S=H+'/scout/'
def tx(s,x,y,size,col=INKK,wt=700,a='start'): return f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{wt}" fill="{col}" text-anchor="{a}">{s}</text>'
AGE='<filter id="age" x="0" y="0" width="1" height="1"><feTurbulence type="fractalNoise" baseFrequency=".004 .006" numOctaves="4" seed="5"/><feColorMatrix values="0 0 0 0 .72 0 0 0 0 .52 0 0 0 0 .28 0 0 0 1.5 -.62"/></filter><radialGradient id="vg" cx=".5" cy=".5" r=".75"><stop offset=".6" stop-color="#b98a4a" stop-opacity="0"/><stop offset="1" stop-color="#b98a4a" stop-opacity=".45"/></radialGradient><filter id="wc"><feTurbulence type="fractalNoise" baseFrequency=".03" numOctaves="3" seed="2" result="n"/><feDisplacementMap in="SourceGraphic" in2="n" scale="14"/></filter>'
# ---- the chart: Doorstep, Shrug, Ladle and Sunday where flights/map.json has them. x to the right is the way along the lane
W0,H0=2300,1150
X=lambda z:330+z*.72; Y=lambda x:500+x*.36
def isle(z,x,r,col,name,dy=0,known=True):
    cx,cy=X(z),Y(x); R=r*.72*.95+18
    b=f'<g filter="url(#wc)"><ellipse cx="{cx+10}" cy="{cy+18}" rx="{R*1.06}" ry="{R*.80}" fill="#7f9fb0" opacity=".45"/><ellipse cx="{cx}" cy="{cy}" rx="{R}" ry="{R*.74}" fill="{col[0]}"/><ellipse cx="{cx-R*.1}" cy="{cy-R*.12}" rx="{R*.7}" ry="{R*.46}" fill="{col[1]}"/></g>'
    if known:
        b+=f'<g stroke="#4c4436" stroke-width="5" fill="none" stroke-linejoin="round" opacity=".85"><path d="M{cx-R*.5} {cy+R*.12} L{cx-R*.2} {cy-R*.5} L{cx} {cy-R*.1} L{cx+R*.22} {cy-R*.42} L{cx+R*.5} {cy+R*.14}"/></g>'
        b+=tx(name,cx,cy+R*.74+74+dy,78,INKK,700,'middle')
    else: b+=tx('?',cx,cy+30,96,'#f3e7cd',700,'middle')
    return b
waves=''.join(f'<path d="M{x} {y} q30 -26 60 0 q30 -26 60 0" stroke="#93b3bd" stroke-width="5" fill="none" opacity=".8"/>' for x,y in [(140,190),(620,170),(980,980),(1500,220),(1980,330),(1960,900),(640,930),(260,980),(1450,1010)])
route=f'M{X(0)} {Y(-135)} C{X(300)} {Y(-300)} {X(700)} {Y(-260)} {X(1130)} {Y(40)}'
body=f'<defs>{AGE}</defs><rect width="{W0}" height="{H0}" fill="#e4ecdf"/><rect width="{W0}" height="{H0}" filter="url(#age)" opacity=".7"/>'+waves
body+=f'<path d="M{X(0)} {Y(-135)} L{X(1130)} {Y(40)} L{X(2000)} {Y(70)} L2260 {Y(100)}" stroke="#8f7a55" stroke-width="7" stroke-dasharray="4 22" stroke-linecap="round" fill="none"/>'
body+=isle(0,-135,125,('#b9a07a','#9db665'),'Doorstep')+isle(1130,40,215,('#b9714a','#a4b562'),'Shrug',34)+isle(1200,1000,150,('#a89c86','#8fae6d'),'Ladle',-10)+isle(2000,70,130,('#6d6a70','#57545c'),'',0,False)
body+=f'<ellipse cx="{X(1130)}" cy="{Y(40)+6}" rx="214" ry="168" stroke="#a33a12" stroke-width="13" stroke-dasharray="34 20" fill="none" stroke-linecap="round"/>'
body+=f'<g transform="translate(2120 150)" stroke="#6b5a3f" fill="none" stroke-width="5"><circle r="74"/><path d="M0 -96 L16 0 0 96 -16 0Z" fill="#6b5a3f"/><path d="M-96 0 L0 -12 96 0 0 12Z" fill="#d8c69c"/></g>'
body+=f'<rect x="26" y="26" width="{W0-52}" height="{H0-52}" fill="none" stroke="#8f7a55" stroke-width="6"/><rect x="40" y="40" width="{W0-80}" height="{H0-80}" fill="none" stroke="#8f7a55" stroke-width="2"/><rect width="{W0}" height="{H0}" fill="url(#vg)"/><path d="M766 0V{H0} M1533 0V{H0}" stroke="#b79b6b" stroke-width="5" opacity=".45"/>'
board('chart',W0,H0,body,'#e4ecdf')

def paper(name,w,h,b): board(name,w,h,f'<defs>{AGE}</defs><rect width="{w}" height="{h}" filter="url(#age)" opacity=".45"/>'+b+f'<rect width="{w}" height="{h}" fill="url(#vg)" opacity=".7"/>',P)
paper('task',860,1160,tx('Flight 3',60,112,66,RED)+tx('First Whistle',56,228,122)+'<path d="M60 262 H800" stroke="#a33a12" stroke-width="5"/>'+tx('Fight Barnaby',60,358,74,INKK,400)+tx('for the lane book.',60,442,74,INKK,400)+tx('Morning, over Shrug.',60,546,66,INKK,400)+f'<g transform="translate(92 622) scale(3)"><circle r="13" fill="none" stroke="{INKK}" stroke-width="2.4"/><path d="M-6 0 l5 5 l8 -11" fill="none" stroke="{INKK}" stroke-width="3.6" stroke-linecap="round"/></g>'+tx('Flown',150,646,66)+tx('Best time 4:12',60,742,66,INKK,400))
board('go',900,230,f'<rect width="900" height="230" fill="#e27a2c" filter="url(#worn)"/>'+tx('Fly',70,166,160,INKK),'#a5835e')
pics=['t5','t8','f1b','f4a','t6','f3a']; names=['The Letter',"Pasco's Stairs",'First Whistle','Five in a Day','Ring for Ladle','Out of the Sun']
for i,(p,n) in enumerate(zip(pics,names)):
    done=f'<g transform="translate(500 90) scale(3.2)"><circle r="15" fill="#fffaf0" stroke="{INKK}" stroke-width="2.6"/><path d="M-7 0 l5 6 l9 -12" fill="none" stroke="{INKK}" stroke-width="4" stroke-linecap="round"/></g>' if i<3 else ''
    img=f'<image href="file://{S}{p}.png" x="26" y="26" width="528" height="330" preserveAspectRatio="xMidYMid slice"/>'+('' if i<4 else f'<rect x="26" y="26" width="528" height="330" fill="{P}" opacity=".6"/>')
    paper(f'flight{i}',580,500,img+tx(str(i+1),30,448,72,RED)+tx(n,86,448,68)+done)
board('cover',640,860,'<rect width="640" height="860" fill="#2f4a78"/><rect x="60" y="26" width="554" height="808" fill="none" stroke="#dcb566" stroke-width="8"/><rect width="44" height="860" fill="#22365c"/><rect x="120" y="200" width="420" height="250" rx="10" fill="#f3e7cd"/>'+tx('The',330,300,92,INKK,700,'middle')+tx('lane book',330,396,96,INKK,700,'middle')+'<path d="M150 650 q90 -44 180 0 t190 0" stroke="#dcb566" stroke-width="9" fill="none"/>','#2f4a78')
board('n_back',560,190,line('Back',56,134,116,CREAM),'#7a5c40')
# ---- faces for the instruments on the kite
def pol(r,a): a=math.radians(a); return f'{256+r*math.sin(a):.1f} {256-r*math.cos(a):.1f}'
def arc(r,a,b): return f'M{pol(r,a)} A{r} {r} 0 {1 if b-a>180 else 0} 1 {pol(r,b)}'
f=lambda v:-135+270*v
board('dial',512,512,f'<rect width="512" height="512" fill="#fbf4e6"/><path d="{arc(212,f(0),f(1))}" stroke="#cdbfa6" stroke-width="40" fill="none"/><path d="{arc(212,f(0),f(.52))}" stroke="#c4511b" stroke-width="40" fill="none"/><path d="{arc(212,f(0),f(.24))}" stroke="#2b2a33" stroke-width="40" fill="none" stroke-dasharray="14 14"/><path d="M{pol(150,f(.52)-9)} L{pol(236,f(.52))} L{pol(150,f(.52)+9)}Z" fill="{INKK}"/>'+tx('36',256,344,236,INKK,700,'middle')+f'<path d="M196 420 h90 q26 0 26 -20 M176 452 h130" stroke="{INKK}" stroke-width="13" fill="none" stroke-linecap="round"/>','#fbf4e6')
board('high',512,512,f'<rect width="512" height="512" fill="#dfeef3"/><path d="M0 420 q50 -70 110 -26 q46 -72 116 -8 q60 -60 122 4 q60 -50 100 0 q40 -20 64 20 V512 H0z" fill="#fff"/><path d="M0 420 q50 -70 110 -26 q46 -72 116 -8 q60 -60 122 4 q60 -50 100 0 q40 -20 64 20" fill="none" stroke="#6f8ea0" stroke-width="10"/><path d="M210 92 l46 -56 l46 56z" fill="#c4511b"/>'+tx('154',256,314,226,INKK,700,'middle'),'#dfeef3')
