import sys,subprocess,os,html
from glyph import word
H='/tmp/claude-0/s/599889995537/scratchpad/ui/design'
FACE='/home/user/game-studio/kitewake/faces/'
def wm(style,x,y,h,fill,gap=16,wide=19,rot=0,extra='',sw=5,spread=''):
    ls,w=word('KITEWAKE',style,gap,wide); s=h/100
    at=f'fill="none" stroke="{fill}" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"' if style=='B' else f'fill="{fill}"'
    b=''.join(f'<path d="{d}" {at}/>' for d in ls)
    return f'<g transform="translate({x} {y}) rotate({rot}) scale({s})" {extra}>{b}</g>', w*s
def svg(body,defs=''): return f'<svg class=full viewBox="0 0 1920 1080" xmlns="http://www.w3.org/2000/svg"><defs>{defs}</defs>{body}</svg>'
CSS='''*{margin:0;box-sizing:border-box}body{width:1920px;height:1080px;overflow:hidden;position:relative;font-family:"OS","Open Sans","Carlito",sans-serif}
.full{position:absolute;left:0;top:0;width:1920px;height:1080px}.p{position:absolute;white-space:nowrap}img.p{display:block}'''
def page(name,back,body,css='',size=(1920,1080)):
    f=f'{H}/html/{name}.html'; open(f,'w').write(f'<meta charset=utf8><style>{CSS}{css}</style><body><img class=full src="{H}/backs/{back}.png">{body}')
    subprocess.run(['google-chrome','--headless=new','--no-sandbox','--hide-scrollbars','--allow-file-access-from-files',f'--window-size={size[0]},{size[1]}',f'--screenshot={H}/out/{name}.png','file://'+f],stderr=subprocess.DEVNULL,stdout=subprocess.DEVNULL,timeout=60)
def img(n,x,y,extra=''): return f'<img class=p src="{H}/parts/{n}.png" style="left:{x}px;top:{y}px;{extra}">'
def t(x,y,s,txt,col,w=600,extra='',cls=''): return f'<div class="p {cls}" style="left:{x}px;top:{y}px;font-size:{s}px;color:{col};font-weight:{w};line-height:1.2;{extra}">{txt}</div>'
def face(who,x,y,d,extra='',pos='50% 4%',zoom=190): return f'<div class=p style="left:{x}px;top:{y}px;width:{d}px;height:{d}px;border-radius:50%;background:#9fc6cf url({FACE}{who}.png) no-repeat {pos}/{zoom}%;{extra}"></div>'
def key(x,y,txt,h=40,dark='#23405a',light='#fffaf0'): return f'<div class=p style="left:{x}px;top:{y}px;height:{h}px;min-width:{h}px;padding:0 {h*.3}px;border-radius:{h*.28}px;background:{light};color:{dark};font-weight:700;font-size:{h*.62}px;line-height:{h}px;text-align:center;box-shadow:0 2px 0 rgba(30,40,70,.35)">{txt}</div>'
def slipkeys(x,y,dark='#23405a'):
    r=key(x,y+4,'Shift',50,dark)
    for i,(k,cx,cy) in enumerate((('W',31,-1),('A',0,30),('S',31,30),('D',62,30))): r+=f'<div class=p style="left:{x+112+cx}px;top:{y+cy}px;width:28px;height:28px;border-radius:7px;background:#fffaf0;color:{dark};font-weight:800;font-size:21px;line-height:28px;text-align:center;box-shadow:0 2px 0 rgba(30,40,70,.35)">{k}</div>'
    return r
NAVY='#223d58'
only=sys.argv[1:]
def want(n): return not only or n in only
# ---------------------------------------------------------------- A
def a_title():
    m,w=wm('A',112,176,130,NAVY,gap=16,wide=21,rot=2.6)
    b=svg('<path d="M1168 78 Q1540 120 1930 -40" stroke="#5d4a3c" stroke-width="10" fill="none"/><path d="M1168 76 Q1540 118 1930 -42" stroke="#cda878" stroke-width="6" fill="none" stroke-dasharray="9 4"/>')
    b+=img('a_title',0,0)+svg(m)+img('a_pick',46,424)
    b+=t(126,466,64,'Fly on',NAVY,700,'transform:rotate(-1deg)')+t(356,472,29,"Flight 3<br>First Whistle",NAVY,700,'line-height:1.2;transform:rotate(-1deg)')
    for i,x in enumerate(['Practise flying','Choose a flight','Settings','Leave the game']): b+=t(122,640+i*72,37,x,NAVY,600)
    page('A_title','title',b)
def bar(x,y,w,v,col,back='rgba(34,61,88,.28)',h=10): return f'<div class=p style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;border-radius:{h}px;background:{back}"></div><div class=p style="left:{x}px;top:{y}px;width:{w*v}px;height:{h}px;border-radius:{h}px;background:{col}"></div>'
def bolts(x,y,n,of,col,off,w=7,h=34,gap=9):
    r=''
    for i in range(of): r+=f'<path d="M{x+i*(w+gap)} {y+h} v{-h+8} l{w/2} -8 l{w/2} 8 v{h-8} z" fill="{col if i<n else "none"}" stroke="{col if i<n else off}" stroke-width="1.6"/>'
    return svg(r)
def a_fight():
    b=img('a_left',0,820)+t(28,908,29,'Speed',NAVY,600)+t(128,892,48,'36',NAVY,700)+t(28,984,29,'Height',NAVY,600)+t(128,968,48,'154',NAVY,700)
    b+=bar(222,926,124,.5,'#cf5f17')+bar(222,1002,124,.55,'#2f6f9e')
    b+=img('a_right',1450,820)+t(1586,908,29,'Kite',NAVY,600)+t(1586,984,29,'Shots',NAVY,600)
    for i in range(5): b+=svg(f'<path d="M{1672+i*46} 944 l5 -36 q17 -8 33 0 l3 36 q-20 -9 -41 0z" fill="{"#e8792b" if i<4 else "none"}" stroke="{NAVY}" stroke-width="2.4" {"" if i<4 else "stroke-dasharray=\'5 5\'"}/>')
    b+=bolts(1674,980,9,12,NAVY,'#5d6f80',9,40,9.5)
    b+=img('a_talk',0,0)+face('barnaby',30,18,124,'box-shadow:0 0 0 5px #e2b260,0 6px 14px rgba(40,40,70,.4)')
    b+=t(182,18,29,'Barnaby','#a33a12',700)+t(182,54,35,"I'm not losing!<br>My spring's stuck!",NAVY,600)
    b+=img('a_goal',0,752)+t(28,782,30,'Bring Barnaby down',NAVY,600)
    b+=img('a_warn',710,176)+svg('<path d="M890 176 l-10 24 M1030 176 l10 24" stroke="#c9a273" stroke-width="6"/>')
    b+=f'<div class=p style="left:876px;top:18px;width:168px;height:168px;border-radius:50%;background:url({H}/backs/mirror.png) center/cover;box-shadow:0 0 0 9px #dba84c,0 0 0 12px #8a6226,0 10px 22px rgba(30,40,80,.45),inset 0 6px 16px rgba(20,40,70,.5)"></div>'
    b+=t(786,212,84,'Slip!','#fffaf0',800,'letter-spacing:1px')+slipkeys(960,238)
    b+=TARGET('A'); page('A_fight','fight',b)
TX,TY=678,334
def TARGET(k):
    if k=='A': return svg(f'<g fill="none" stroke-linecap="round"><circle cx="{TX}" cy="{TY}" r="44" stroke="#fffaf0" stroke-width="9"/><circle cx="{TX}" cy="{TY}" r="44" stroke="{NAVY}" stroke-width="4"/></g><circle cx="{TX}" cy="{TY}" r="5" fill="{NAVY}" stroke="#fffaf0" stroke-width="3"/>')
    if k=='C': return svg(f'<g fill="none"><circle cx="{TX}" cy="{TY}" r="44" stroke="#fffaf0" stroke-width="10"/><circle cx="{TX}" cy="{TY}" r="44" stroke="#8a5a22" stroke-width="5"/><path d="M{TX} {TY-56}v22M{TX} {TY+56}v-22M{TX-56} {TY}h22M{TX+56} {TY}h-22" stroke="#fffaf0" stroke-width="9"/><path d="M{TX} {TY-56}v22M{TX} {TY+56}v-22M{TX-56} {TY}h22M{TX+56} {TY}h-22" stroke="#8a5a22" stroke-width="4"/></g>')
    if k=='B': return svg(f'<g fill="none" stroke-linecap="round"><g stroke="#fff" stroke-width="7" opacity=".95">{ARCS}</g><g stroke="{DEEP}" stroke-width="3">{ARCS}</g></g><circle cx="{TX}" cy="{TY}" r="4" fill="{DEEP}" stroke="#fff" stroke-width="3"/>')
    return ''
import math
ARCS=''.join(f'<path d="M{TX+46*math.cos(a-.5):.1f} {TY+46*math.sin(a-.5):.1f} A46 46 0 0 1 {TX+46*math.cos(a+.5):.1f} {TY+46*math.sin(a+.5):.1f}"/>' for a in (math.pi*.25,math.pi*.75,math.pi*1.25,math.pi*1.75))
# ---------------------------------------------------------------- B
DEEP='#12344f'
BC='''body{font-family:"Inter Display","Inter",sans-serif}.halo{text-shadow:0 0 10px #fff,0 0 22px #fff,0 0 34px rgba(255,255,255,.9)}
.mist{position:absolute;filter:blur(26px);background:rgba(244,250,252,.80);border-radius:50%}'''
def mist(x,y,w,h,o=.8,bl=26,r='50%'): return f'<div class=mist style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;opacity:{o};filter:blur({bl}px);border-radius:{r}"></div>'
def b_title():
    m,w=wm('C',130,150,130,DEEP,gap=38,wide=10.5)
    b='<div class=full style="background:linear-gradient(90deg,rgba(240,248,251,.86) 0,rgba(240,248,251,.74) 24%,rgba(240,248,251,.28) 44%,rgba(240,248,251,0) 60%)"></div>'
    b+=svg(m+f'<path d="M{124+w:.0f} 270 C{360+w:.0f} 272 {520+w:.0f} 304 1920 226 C{520+w:.0f} 312 {360+w:.0f} 284 {124+w:.0f} 281Z" fill="{DEEP}"/>')
    b+=t(196,452,82,'Fly on',DEEP,300)+t(200,556,32,'Flight 3, First Whistle',DEEP,600)
    b+=svg('<path d="M112 508 C132 492 150 520 176 503" stroke="#d9591a" stroke-width="7" fill="none" stroke-linecap="round"/>')
    for i,x in enumerate(['Practise flying','Choose a flight','Settings','Leave the game']): b+=t(200,682+i*66,36,x,DEEP,400)
    page('B_title','title',b,BC)
def b_fight():
    b=mist(-120,800,800,400,.92,34)+mist(-60,870,700,240,.75,30)+t(70,888,96,'36',DEEP,400,'letter-spacing:-2px')+t(196,948,31,'speed',DEEP,600)+t(338,918,60,'154',DEEP,400)+t(462,948,31,'height',DEEP,600)
    b+=svg(f'<path d="M72 1022 H552" stroke="{DEEP}" stroke-opacity=".4" stroke-width="3"/><path d="M72 1022 H320" stroke="{DEEP}" stroke-width="8" stroke-linecap="round"/><path d="M116 1008 v28" stroke="#c0271b" stroke-width="6"/>')
    b+=mist(1330,850,680,320,.9,32)
    b+=svg(''.join(f'<path d="M{1530+i*66} {952-abs(i-2)*-5} q28 -16 56 0" stroke="{DEEP}" stroke-width="{9 if i<4 else 3}" fill="none" stroke-linecap="round" {"" if i<4 else "stroke-dasharray=\'2 9\'"}/>' for i in range(5)))
    b+=svg(''.join(f'<path d="M{1536+i*20} 1022 v-30" stroke="{DEEP}" stroke-width="{5 if i<9 else 2}" stroke-opacity="{1 if i<9 else .5}" stroke-linecap="round"/>' for i in range(12)))+t(1800,982,42,'9',DEEP,500)+t(1416,926,30,'kite',DEEP,600)+t(1416,988,30,'shots',DEEP,600)
    b+=mist(-80,-60,900,290,.86)+face('barnaby',64,44,112)
    b+=t(206,46,29,'Barnaby',DEEP,700)+t(206,86,40,"I'm not losing! My spring's stuck!",DEEP,500)
    b+=t(70,826,33,'Bring Barnaby down',DEEP,600)
    b+=f'<div class=p style="left:866px;top:26px;width:188px;height:188px;border-radius:50%;background:url({H}/backs/mirror.png) center/cover;box-shadow:0 0 0 4px #fff,0 0 0 12px #c0271b,0 0 40px 8px rgba(192,39,27,.45)"></div>'
    b+='<div class=p style="left:742px;top:232px;width:436px;height:104px;border-radius:52px;background:#c0271b;box-shadow:0 8px 30px rgba(120,20,20,.35)"></div>'+t(784,236,78,'Slip!','#fff',600)+slipkeys(950,256,DEEP)
    b+=TARGET('B'); page('B_fight','fight',b,BC)
# ---------------------------------------------------------------- C
WOODD='''<linearGradient id=br x1=0 y1=0 x2=.7 y2=1><stop offset=0 stop-color="#ffe9ac"/><stop offset=.3 stop-color="#e3b25a"/><stop offset=.62 stop-color="#a87433"/><stop offset=.85 stop-color="#d9a552"/><stop offset=1 stop-color="#8b5d2b"/></linearGradient>
<linearGradient id=bri x1=.2 y1=1 x2=.6 y2=0><stop offset=0 stop-color="#ffe3a0"/><stop offset=.5 stop-color="#c0873c"/><stop offset=1 stop-color="#7c5228"/></linearGradient>
<linearGradient id=wd x1=0 y1=0 x2=0 y2=1><stop offset=0 stop-color="#c39a6e"/><stop offset=.18 stop-color="#a77d55"/><stop offset=.8 stop-color="#8c6646"/><stop offset=1 stop-color="#64483a"/></linearGradient>
<radialGradient id=en cx=.4 cy=.32 r=.8><stop offset=0 stop-color="#fffaf0"/><stop offset=.7 stop-color="#f3e8d2"/><stop offset=1 stop-color="#cdbfb0"/></radialGradient>
<linearGradient id=gl x1=0 y1=0 x2=1 y2=0><stop offset=0 stop-color="#fff" stop-opacity=".75"/><stop offset=.35 stop-color="#fff" stop-opacity=".1"/><stop offset=1 stop-color="#fff" stop-opacity=".3"/></linearGradient>
<linearGradient id=red x1=0 y1=0 x2=.25 y2=1><stop offset=0 stop-color="#cf3426"/><stop offset=.45 stop-color="#bb271b"/><stop offset=1 stop-color="#8f1c1c"/></linearGradient>
<linearGradient id=clo x1=0 y1=0 x2=.3 y2=1><stop offset=0 stop-color="#fff8e8"/><stop offset=1 stop-color="#d9cdbf"/></linearGradient>
<filter id=sh x="-20%" y="-20%" width="150%" height="160%"><feDropShadow dx="5" dy="9" stdDeviation="8" flood-color="#1e2c4e" flood-opacity=".42"/></filter>
<filter id=grain x="0" y="0" width="1" height="1"><feTurbulence type="fractalNoise" baseFrequency=".006 .11" numOctaves="3" seed="8" result="n"/><feColorMatrix in="n" values="0 0 0 0 .2  0 0 0 0 .1  0 0 0 0 .06  0 0 0 -2.4 1.45" result="d"/><feComposite in="d" in2="SourceAlpha" operator="in" result="g"/><feMerge><feMergeNode in="SourceGraphic"/><feMergeNode in="g"/></feMerge></filter>'''
def pol(cx,cy,r,a): a=math.radians(a); return f'{cx+r*math.sin(a):.1f},{cy-r*math.cos(a):.1f}'
def arc(cx,cy,r,a,b): return f'M{pol(cx,cy,r,a)} A{r} {r} 0 {1 if b-a>180 else 0} 1 {pol(cx,cy,r,b)}'
def screw(x,y,r=8): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="url(#br)" stroke="#6b4522" stroke-width="1.5"/><path d="M{x-r*.6} {y+r*.4} L{x+r*.6} {y-r*.4}" stroke="#6b4522" stroke-width="2.4"/>'
def dial(cx,cy,R,ticks,labels,val,red=None):
    f=lambda v:-130+260*v
    b=f'<g filter="url(#sh)"><circle cx="{cx}" cy="{cy}" r="{R}" fill="url(#br)"/><circle cx="{cx}" cy="{cy}" r="{R-11}" fill="url(#bri)"/></g><circle cx="{cx}" cy="{cy}" r="{R-17}" fill="url(#en)"/><circle cx="{cx+3}" cy="{cy+5}" r="{R-17}" fill="none" stroke="#6a5a5a" stroke-opacity=".35" stroke-width="8" style="clip-path:circle()"/>'
    r=R-28
    if red: b+=f'<path d="{arc(cx,cy,r-4,f(red[0]),f(red[1]))}" fill="none" stroke="#c0271b" stroke-width="13" stroke-dasharray="7 4"/>'
    for i in range(ticks+1):
        a=f(i/ticks); big=i%5==0; b+=f'<path d="M{pol(cx,cy,r,a)} L{pol(cx,cy,r-(18 if big else 9),a)}" stroke="#33404f" stroke-width="{4 if big else 2}" stroke-linecap="round"/>'
    a=f(val); b+=f'<g filter="url(#sh)"><path d="M{pol(cx,cy,r-6,a)} L{pol(cx,cy,14,a+90)} L{pol(cx,cy,26,a+180)} L{pol(cx,cy,14,a-90)}Z" fill="#c4511b"/></g>'
    b+=f'<circle cx="{cx}" cy="{cy}" r="15" fill="url(#br)" stroke="#7a5228"/>'
    return b
def rope(d): return f'<path d="{d}" stroke="#5d4a3c" stroke-width="11" fill="none"/><path d="{d}" stroke="#cda878" stroke-width="7" fill="none" stroke-dasharray="8 3"/>'
def c_fight():
    INK='#2b2a33'
    b='<g transform="translate(0 259.2) scale(.76)">'
    b+=f'<path d="M-20 956 H452 q22 0 22 22 v26 q0 22 -22 22 H-20z" fill="url(#wd)" filter="url(#sh)"/><path d="M-20 956 H452 q22 0 22 22 v26 q0 22 -22 22 H-20z" fill="url(#wd)" filter="url(#grain)"/>'+screw(262,992,9)+screw(450,992,9)
    b+=dial(140,934,124,30,None,.52,(0,.24))
    # height: a glass with a float, cloud at the foot
    b+=f'<g filter="url(#sh)"><rect x="300" y="826" width="58" height="222" rx="29" fill="url(#br)"/></g><rect x="309" y="837" width="40" height="200" rx="20" fill="#dfeef3"/><path d="M309 990 q7 -14 16 -6 q8 -14 17 0 q7 -2 7 8 v25 a20 20 0 0 1 -40 0z" fill="#fff"/><path d="M309 990 q7 -14 16 -6 q8 -14 17 0 q7 -2 7 8" fill="none" stroke="#7f9db3" stroke-width="3"/>'
    for i in range(7): b+=f'<path d="M334 {858+i*20} h14" stroke="#33404f" stroke-width="2.5"/>'
    b+=f'<path d="M312 922 l17 -15 17 15 -17 9z" fill="#c4511b" stroke="#7a2f12" stroke-width="2"/><rect x="309" y="837" width="40" height="200" rx="20" fill="url(#gl)"/>'
    b+='</g>'
    pl=lambda x,y,w,h:f'<g filter="url(#sh)"><rect x="{x}" y="{y}" width="{w}" height="{h}" rx="10" fill="url(#br)"/></g><rect x="{x+5}" y="{y+5}" width="{w-10}" height="{h-10}" rx="7" fill="#fbf4e6"/>'
    b+=pl(66,1014,82,50)+pl(284,918,112,86)+pl(1436,884,100,86)+pl(1436,984,100,86)
    b+='<g transform="translate(460.8 259.2) scale(.76)">'
    # right: the kite's five sails in their frame, bolts in a rack
    b+=f'<path d="M1940 956 H1470 q-22 0 -22 22 v26 q0 22 22 22 H1940z" fill="url(#wd)" filter="url(#sh)"/><path d="M1940 956 H1470 q-22 0 -22 22 v26 q0 22 22 22 H1940z" fill="url(#wd)" filter="url(#grain)"/>'+screw(1472,992,9)
    xs=[1530,1602,1682,1766,1848]; ws=[66,74,82,82,60]
    b+='<g filter="url(#sh)">'
    for i,(x,w) in enumerate(zip(xs,ws)):
        col='url(#clo)' if 0<i<4 else '#e8792b'
        if i<4: b+=f'<path d="M{x} {862-10*math.sin(i*.8)} h{w} l-4 70 q-{w/2-4} -26 -{w-8} 0z" fill="{col}"/>'
        else: b+=f'<path d="M{x} 868 h{w} l-9 24 -12 -8 -8 22 -14 -14 -9 12z" fill="#e8792b"/>'
    b+='<path d="M1522 866 Q1600 836 1700 846 Q1820 842 1914 870" fill="none" stroke="#7d5a3b" stroke-width="11" stroke-linecap="round"/><path d="M1522 864 Q1600 834 1700 844 Q1820 840 1914 868" fill="none" stroke="#c89c6b" stroke-width="4" stroke-linecap="round"/>'
    for i,x in enumerate([1532,1600,1680,1766,1848,1906]): b+=f'<path d="M{x} {862-8*math.sin(i*.7)} L{x-2} {940-6*(i in(0,5))*6}" stroke="#8d6644" stroke-width="5" stroke-linecap="round"/>'
    b+='</g>'
    for i in range(12):
        x=1520+i*31
        b+=f'<ellipse cx="{x}" cy="982" rx="9" ry="5" fill="#3f2c22"/>'
        if i<9: b+=f'<g filter="url(#sh)"><path d="M{x-4.5} 1030 v-62 h9 v62z" fill="#d9b483"/><path d="M{x-8} 970 l8 -24 8 24z" fill="url(#br)"/><path d="M{x-4.5} 1032 l-7 16 v-22z M{x+4.5} 1032 l7 16 v-22z" fill="#c4511b"/></g>'
    b+='<path d="M1862 902 l34 34 m0 -34 l-34 34" stroke="#fffaf0" stroke-width="15" stroke-linecap="round"/><path d="M1862 902 l34 34 m0 -34 l-34 34" stroke="#b3261b" stroke-width="8" stroke-linecap="round"/></g>'
    # talk: a paper slip under a brass locket
    b+=f'<g filter="url(#sh)"><path d="M120 40 H742 l14 10 -8 16 8 18 -10 20 8 24 -12 14 H120z" fill="#fbf2de"/></g><path d="M196 142 H742" stroke="#c9b592" stroke-width="2" opacity=".0"/>'
    b+=f'<g filter="url(#sh)"><circle cx="112" cy="104" r="82" fill="url(#br)"/><rect x="96" y="6" width="32" height="26" rx="8" fill="url(#br)"/></g><circle cx="112" cy="104" r="72" fill="url(#bri)"/>'
    # goal: a luggage label on a string
    b+=f'<g filter="url(#sh)"><path d="M-10 736 H372 l28 27 -28 27 H-10z" fill="#fbf2de"/></g><circle cx="376" cy="763" r="8" fill="#6f8ea0" stroke="#a87433" stroke-width="4"/>'
    # mirror with the works of a clock, and the signal arm that falls
    teeth=''.join(f'<path d="M{pol(960,112,96,a-4)} L{pol(960,112,108,a-2.6)} L{pol(960,112,108,a+2.6)} L{pol(960,112,96,a+4)}Z" fill="url(#br)"/>' for a in range(0,360,15))
    b+=f'<g filter="url(#sh)">{teeth}<circle cx="960" cy="112" r="99" fill="url(#br)"/></g><circle cx="960" cy="112" r="88" fill="url(#bri)"/>'
    b+=f'<g filter="url(#sh)"><rect x="838" y="196" width="12" height="38" fill="url(#br)"/><rect x="1070" y="196" width="12" height="38" fill="url(#br)"/><path d="M718 226 H1202 L1170 284 L1202 342 H718 L750 284Z" fill="#fff3df"/><path d="M734 236 H1186 L1160 284 L1186 332 H734 L761 284Z" fill="url(#red)"/></g>'
    b=svg(b,WOODD)
    b+=f'<div class=p style="left:876px;top:28px;width:168px;height:168px;border-radius:50%;background:url({H}/backs/mirror.png) center/cover;box-shadow:inset 0 8px 18px rgba(20,40,70,.55)"></div>'
    b+=face('barnaby',44,36,136)
    b+=t(214,48,30,'Barnaby','#a33a12',700)+t(214,88,36,"I'm not losing! My spring's stuck!",INK,600)
    b+=t(28,744,31,'Bring Barnaby down',INK,600)
    T=lambda x,y,s,q:t(x,y,s,q,INK,700,'width:200px;text-align:center')
    b+=T(7,1014,40,'36')+T(6,978,28.5,'Speed')+T(240,922,28.5,'Height')+T(240,952,40,'154')+T(1386,888,28.5,'Kite')+T(1386,918,40,'80')+T(1386,988,28.5,'Shots')+T(1386,1018,40,'9')
    b+=t(786,240,74,'Slip!','#fffaf0',800)+slipkeys(944,256,'#2b2a33')
    b+=TARGET('C'); page('C_fight','fight',b)
def c_title(): page('C_title','ctitle' if os.path.exists(H+'/backs/ctitle.png') else 'title','')
# ---------------------------------------------------------------- other screens
FL=['The Letter',"Pasco's Stairs",'First Whistle','Five in a Day','Ring for Ladle','Out of the Sun','Nine to Me']
CTRL=[('Steer','Mouse'),('Spread wings','Space'),('Slip aside','Shift'),('Shoot','Left button'),('Ring the bell','Q'),('Throw the line','E')]
def tick(x,y,c,w=5): return f'<path d="M{x} {y+13} l9 10 l17 -23" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'
def a_harbour():
    b=svg('<path d="M892 120 Q1380 210 1930 10" stroke="#5d4a3c" stroke-width="10" fill="none"/><path d="M892 118 Q1380 208 1930 8" stroke="#cda878" stroke-width="6" fill="none" stroke-dasharray="9 4"/>')+img('a_side',0,0)
    b+=t(84,96,30,'Next, flight 3','#a33a12',700)+t(82,138,74,'First Whistle',NAVY,800)+t(84,244,37,'Fight Barnaby for<br>the lane book.',NAVY,600,'line-height:1.3')
    b+=img('a_pick2',44,378)+t(110,416,60,'Fly on',NAVY,700,'transform:rotate(-1deg)')+key(410,430,'Enter',50)
    for i,x in enumerate(['The lane book','Choose a flight','Practise flying','Settings','Title screen']): b+=t(100,626+i*72,37,x,NAVY,600)
    page('A_harbour','harbour',b)
def a_choose():
    b=img('a_side',0,0)+svg('<path d="M892 120 Q1380 210 1930 10" stroke="#5d4a3c" stroke-width="10" fill="none"/><path d="M892 118 Q1380 208 1930 8" stroke="#cda878" stroke-width="6" fill="none" stroke-dasharray="9 4"/>')
    b+=t(82,86,62,'Choose a flight',NAVY,800)
    r=''
    for i,n in enumerate(FL[:3]+FL[3:]):
        y=214+i*88
        if i==2: b+=f'<div class=p style="left:44px;top:{y-30}px">'+'</div>'+f'<img class=p src="{H}/parts/a_pick2.png" style="left:34px;top:{y-32}px;width:640px;height:136px">'
        b+=t(92,y+(4 if i!=2 else -2),30,str(i+1),NAVY if i==2 else '#5c4a3a',700)+t(142,y if i!=2 else y-7,37 if i!=2 else 46,n,NAVY if i<4 else '#5b6674',700 if i==2 else 600)
        if i<3: r+=tick(560-(i==2)*0,y+8,NAVY)
    b+=svg(r)+t(100,890,33,'Back',NAVY,600)
    b+=img('a_talk',1190,870,'transform:scaleX(-1)')+t(1330,892,30,'Flown, 4 minutes 12',"#a33a12",700)+t(1330,934,36,'Fight Barnaby for the lane book.<br>Morning, over Shrug.',NAVY,600)
    page('A_choose','shrug',b)
def a_pause():
    b='<div class=full style="background:linear-gradient(90deg,rgba(22,40,66,.50),rgba(22,40,66,.34))"></div>'
    b+=svg('<path d="M892 120 Q1380 210 1930 10" stroke="#5d4a3c" stroke-width="10" fill="none"/><path d="M892 118 Q1380 208 1930 8" stroke="#cda878" stroke-width="6" fill="none" stroke-dasharray="9 4"/>')+img('a_side',0,0)
    b+=t(82,96,74,'Paused',NAVY,800)+t(84,206,36,'Bring Barnaby down.<br>Slip aside when he whistles.',NAVY,600,'line-height:1.3')
    b+=img('a_pick2',44,378)+t(110,416,60,'Fly on',NAVY,700,'transform:rotate(-1deg)')+key(410,430,'Esc',50)
    for i,x in enumerate(['Start this flight again','Settings','Stop and go to the harbour']): b+=t(100,632+i*78,37,x,NAVY,600)
    b+=svg(f'<path d="M1240 196 L1892 160 L1880 836 L1262 800Z" fill="#f1e7d3" filter="url(#sf)"/>','<filter id=sf><feDropShadow dx="6" dy="14" stdDeviation="14" flood-color="#1a2745" flood-opacity=".5"/></filter>') if 0 else ''
    for i,(n,k) in enumerate(CTRL): b+=t(1330,300+i*76,34,n,'#fffaf0',600,'text-shadow:0 2px 10px rgba(10,20,40,.7)')+key(1610,296+i*76,k,48)
    page('A_pause','fight',b)
VEIL='<div class=full style="background:linear-gradient(90deg,rgba(240,248,251,.90) 0,rgba(240,248,251,.80) 26%,rgba(240,248,251,.30) 46%,rgba(240,248,251,0) 62%)"></div>'
WAVE=lambda x,y:svg(f'<path d="M{x} {y} C{x+20} {y-16} {x+38} {y+12} {x+64} {y-5}" stroke="#d9591a" stroke-width="7" fill="none" stroke-linecap="round"/>')
def b_harbour():
    b=VEIL+t(200,170,30,'Next, flight 3',DEEP,600)+t(194,212,104,'First Whistle',DEEP,200,'letter-spacing:-1px')+t(200,350,38,'Fight Barnaby for the lane book.',DEEP,400)
    b+=WAVE(112,512)+t(196,456,82,'Fly on',DEEP,300)
    for i,x in enumerate(['The lane book','Choose a flight','Practise flying','Settings','Title screen']): b+=t(200,632+i*66,36,x,DEEP,400)
    page('B_harbour','harbour',b,BC)
def b_choose():
    b='<div class=full style="background:linear-gradient(0deg,rgba(240,248,251,.94) 0,rgba(240,248,251,.84) 30%,rgba(240,248,251,.25) 48%,rgba(240,248,251,0) 60%)"></div>'
    y=900; r=f'<path d="M-10 {y+6} C300 {y-26} 560 {y+20} 900 {y} S1500 {y-24} 1930 {y+10}" fill="none" stroke="{DEEP}" stroke-width="3"/>'
    for i in range(16):
        x=760+(i-2)*200 if i<2 else 760+(i-2)*200
        x=560+(i-2)*230
        if not -20<x<1940: continue
        yy=y-3
        if i==2: r+=f'<circle cx="{x}" cy="{yy}" r="24" fill="#fff" stroke="#d9591a" stroke-width="7"/>'+tick(x-13,yy-12,DEEP)
        elif i<2: r+=f'<circle cx="{x}" cy="{yy}" r="19" fill="#fff" stroke="{DEEP}" stroke-width="3"/>'+f'<g transform="translate({x-9.5} {yy-9}) scale(.75)">'+tick(0,0,DEEP)+'</g>'
        elif i==3: r+=f'<circle cx="{x}" cy="{yy}" r="12" fill="{DEEP}"/>'
        else: r+=f'<circle cx="{x}" cy="{yy}" r="7" fill="#fff" stroke="{DEEP}" stroke-width="3"/>'
        if i<4: b+=t(x-110,y+44,30,FL[i] if i!=2 else '',DEEP,500,'width:220px;text-align:center')
    b+=svg(r)+t(536,y+40,30,'3',DEEP,700,'width:48px;text-align:center')
    b+=t(532,606,100,'First Whistle',DEEP,200,'letter-spacing:-1px')+t(540,738,37,'Fight Barnaby for the lane book. Morning, over Shrug.',DEEP,400)+t(540,794,31,'Flown in 4 minutes 12',DEEP,600)
    b+=mist(-60,-40,460,170,.8)+t(70,40,34,'Choose a flight',DEEP,500)+t(1770,1010,31,'Back',DEEP,500)+key(1690,1006,'Esc',44,DEEP,'#fff')
    page('B_choose','shrug',b,BC)
def b_pause():
    b='<div class=full style="backdrop-filter:blur(9px);background:linear-gradient(90deg,rgba(240,248,251,.90),rgba(240,248,251,.74) 50%,rgba(240,248,251,.80))"></div>'
    b+=t(200,170,30,'Paused',DEEP,600)+t(196,212,68,'Bring Barnaby down',DEEP,200)+t(200,306,37,'Slip aside when he whistles.',DEEP,400)
    b+=WAVE(112,512)+t(196,456,82,'Fly on',DEEP,300)
    for i,x in enumerate(['Start this flight again','Settings','Stop and go to the harbour']): b+=t(200,632+i*66,36,x,DEEP,400)
    for i,(n,k) in enumerate(CTRL): b+=t(1290,446+i*74,34,n,DEEP,400)+key(1580,441+i*74,k,48,DEEP,'#fff')
    page('B_pause','fight',b,BC)
def c_pause():
    INK='#2b2a33'
    b='<div class=full style="backdrop-filter:blur(5px);background:rgba(26,42,66,.34)"></div>'
    pg='<linearGradient id=pl x1=0 x2=1><stop offset=0 stop-color="#f3e3c0"/><stop offset=.12 stop-color="#fbf1dc"/><stop offset=.86 stop-color="#f8ecd2"/><stop offset=1 stop-color="#c9b083"/></linearGradient><linearGradient id=pr x1=0 x2=1><stop offset=0 stop-color="#c2a87a"/><stop offset=.14 stop-color="#f6e9cd"/><stop offset=.8 stop-color="#fbf1dc"/><stop offset=1 stop-color="#ecd9b1"/></linearGradient><filter id=old x="0" y="0" width="1" height="1"><feTurbulence type="fractalNoise" baseFrequency=".005 .008" numOctaves="4" seed="4" result="n"/><feColorMatrix in="n" values="0 0 0 0 .70 0 0 0 0 .50 0 0 0 0 .26 0 0 0 1.4 -.66" result="d"/><feComposite in="d" in2="SourceAlpha" operator="in" result="g"/><feMerge><feMergeNode in="SourceGraphic"/><feMergeNode in="g"/></feMerge></filter>'
    s='<g filter="url(#sh)"><path d="M196 92 q0 -26 26 -26 H1698 q26 0 26 26 V1002 q0 26 -26 26 H222 q-26 0 -26 -26z" fill="#2f4a78"/></g><path d="M208 96 q0 -18 18 -18 H1694 q18 0 18 18 V998 q0 18 -18 18 H226 q-18 0 -18 -18z" fill="none" stroke="#dcb566" stroke-width="4"/>'
    for k in (14,9,4): s+=f'<path d="M{232-k} {86+k*.4} Q600 {70+k*.4} 960 {104} Q1320 {70+k*.4} {1688+k} {86+k*.4} V{992+k*.6} Q1320 {976+k*.6} 960 1012 Q600 {976+k*.6} {232-k} {992+k*.6}Z" fill="#e2cda0" stroke="#b99a63" stroke-width="1.5"/>'
    s+='<path d="M232 86 Q600 66 960 104 V1010 Q600 972 232 990Z" fill="url(#pl)" filter="url(#old)"/><path d="M1688 86 Q1320 66 960 104 V1010 Q1320 972 1688 990Z" fill="url(#pr)" filter="url(#old)"/><path d="M960 104 V1010" stroke="#8d7146" stroke-width="3" opacity=".7"/>'
    s+='<path d="M860 60 h46 V250 l-23 -20 -23 20z" fill="#e27a2c" filter="url(#sh)"/>'
    s+=''.join(f'<path d="M306 {724+i*88} H880" stroke="#cdb584" stroke-width="3"/>' for i in range(3))+''.join(f'<path d="M1046 {336+i*96} H1620" stroke="#cdb584" stroke-width="3"/>' for i in range(6))
    s+='<g filter="url(#sh)"><path d="M250 470 L858 462 L884 526 L860 594 L254 598Z" fill="#e8843a"/></g>'
    b+=svg(s,WOODD+pg)
    b+=t(306,136,82,'Paused',INK,800)+t(310,262,38,'Bring Barnaby down.<br>Slip aside when he whistles.',INK,400,'line-height:1.35')
    b+=t(300,490,66,'Fly on',INK,800)+key(730,504,'Esc',54)
    for i,x in enumerate(['Start this flight again','Settings','Stop and go to the harbour']): b+=t(310,664+i*88,41,x,INK,600)
    b+=t(1046,150,48,'Keys','#a33a12',800)
    for i,(n,k) in enumerate(CTRL): b+=t(1046,276+i*96,37,n,INK,600)+key(1374,268+i*96,k,54)
    page('C_pause','cfight',b)
def c_harbour(): page('C_harbour','charbour','')
def c_choose(): page('C_choose','cchoose','')
# ---------------------------------------------------------------- C1 and C2: after the references the owner approved (D52)
import json
POS=json.load(open(H+'/pos.json')) if os.path.exists(H+'/pos.json') else {}
INK='#2b2a33'
def at(n): global TX,TY; TX,TY=POS.get(n,[975,352])
def paper(x,y,w,h,seed=1):
    import random; r=random.Random(seed); n=9
    top=[(x+w*i/n,y+r.uniform(-2.5,2.5)) for i in range(n+1)]; bot=[(x+w*i/n,y+h+r.uniform(-3,3)) for i in range(n,-1,-1)]
    d='M'+' L'.join(f'{a:.1f} {b:.1f}' for a,b in top+[(x+w+5,y+h*.35),(x+w-3,y+h*.6)]+bot)+'Z'
    return f'<g filter="url(#sh)"><path d="{d}" fill="url(#pap)"/></g><path d="{d}" fill="none" stroke="#c9ac78" stroke-width="2" opacity=".8"/>'
PAP='<linearGradient id=pap x1=0 y1=0 x2=.4 y2=1><stop offset=0 stop-color="#fdf5e2"/><stop offset=.7 stop-color="#f6e9cd"/><stop offset=1 stop-color="#e6d2a8"/></linearGradient>'
def ring(cx,cy,R,face='url(#en)'):
    return f'<g filter="url(#sh)"><circle cx="{cx}" cy="{cy}" r="{R}" fill="url(#br)"/></g><circle cx="{cx}" cy="{cy}" r="{R-5}" fill="url(#bri)"/><circle cx="{cx}" cy="{cy}" r="{R-10}" fill="{face}"/>'
def bigkeys(x,y):
    k=lambda a,b,w,q:f'<div class=p style="left:{a}px;top:{b}px;width:{w}px;height:42px;border-radius:9px;background:#fffaf0;color:{INK};font-weight:800;font-size:30px;line-height:42px;text-align:center;box-shadow:0 2px 0 rgba(30,40,70,.4)">{q}</div>'
    return k(x,y+23,92,'Shift')+k(x+162,y,44,'W')+k(x+114,y+46,44,'A')+k(x+162,y+46,44,'S')+k(x+210,y+46,44,'D')
def warn(learn=False):
    w=0 if learn else -130
    """The mirror, and the red pennant beside it. Both sit at the very top, so that the rival ahead is never covered."""
    b=ring(754,104,88,'#9fc6cf')
    b+=f'<g filter="url(#sh)"><path d="M826 40 H{1376+w} L{1342+w} 104 L{1376+w} 168 H826 Q852 104 826 40Z" fill="#fff3df"/><path d="M842 51 H{1356+w} L{1327+w} 104 L{1356+w} 157 H842 Q862 104 842 51Z" fill="url(#red)"/></g>'
    o=f'<div class=p style="left:676px;top:26px;width:156px;height:156px;border-radius:50%;background:url({H}/backs/mirror.png) center/cover;box-shadow:inset 0 7px 16px rgba(20,40,70,.5)"></div>'
    o+=t(876,52,84,'Slip!','#fffaf0',800)+(bigkeys(1056,60) if learn else bigkeys(1056,60).split('</div>')[0]+'</div>')
    return b,o
def talk(y=944):
    b=paper(618,y,724,104,3)+ring(618,y+50,66,'#9fc6cf')
    return b,face('barnaby',562,y-6,112)+t(704,y+8,30,'Barnaby','#a33a12',700)+t(704,y+44,36,"I'm not losing! My spring's stuck!",INK,600)
def task(x=0):
    return '<g transform="rotate(-1.2 0 70)">'+paper(-20,38,400,66,5)+'</g>',t(34,50,34,'Bring Barnaby down',INK,700,'transform:rotate(-1.2deg);transform-origin:0 0')
def speedo(cx,cy,R,v,word):
    f=lambda q:-135+270*q
    b=ring(cx,cy,R); r=R-21
    b+=f'<path d="{arc(cx,cy,r,f(0),f(1))}" stroke="#d6c8ae" stroke-width="13" fill="none"/><path d="{arc(cx,cy,r,f(0),f(v))}" stroke="#c4511b" stroke-width="13" fill="none"/><path d="{arc(cx,cy,r,f(0),f(.24))}" stroke="{INK}" stroke-width="13" fill="none" stroke-dasharray="5 5"/>'
    b+=f'<path d="M{pol(cx,cy,r-17,f(v)-9)} L{pol(cx,cy,r+9,f(v))} L{pol(cx,cy,r-17,f(v)+9)}Z" fill="{INK}"/>'
    b+=f'<g stroke="{INK}" stroke-width="4" fill="none" stroke-linecap="round"><path d="M{cx-21} {cy+37} h30 q9 0 9 -8"/><path d="M{cx-13} {cy+47} h32"/></g>'
    return b,t(cx-60,cy-29,50,word,INK,800,'width:120px;text-align:center')
def height(x,y):
    b=f'<g filter="url(#sh)"><rect x="{x}" y="{y}" width="124" height="66" rx="12" fill="url(#br)"/></g><rect x="{x+6}" y="{y+6}" width="112" height="54" rx="8" fill="#fffaf0"/>'
    b+=f'<path d="M{x+14} {y+48} q6 -12 14 -5 q6 -11 13 0 q6 -2 6 7z" fill="#6f8ea0"/><path d="M{x+22} {y+30} l9 -13 9 13z" fill="#c4511b"/>'
    return b,t(x+50,y+10,38,'154',INK,800)
def sails(x,y,s=1.0,torn=4):
    """The five sails of the kite. A torn one has a hole and a cross, so that the colour never speaks alone."""
    b=f'<g transform="translate({x} {y}) scale({s})" filter="url(#sh)">'
    P=[(0,20,46,0),(46,10,56,-10),(102,4,60,0),(162,4,56,6),(218,10,46,10)]
    xs=[0,46,104,166,222,268]; top=[24,10,8,8,10,24]; bot=[52,60,62,62,60,52]
    for i in range(5):
        c='#e27a2c' if i in(0,4) else 'url(#clo)'
        m=(xs[i]+xs[i+1])/2; mb=(bot[i]+bot[i+1])/2-14
        b+=f'<path d="M{xs[i]} {top[i]} L{xs[i+1]} {top[i+1]} L{xs[i+1]} {bot[i+1]} Q{m} {mb} {xs[i]} {bot[i]}Z" fill="{c}" stroke="#7d5a3b" stroke-width="3"/>'
    b+=f'<path d="M0 24 Q46 4 104 8 L166 8 Q222 4 268 24" fill="none" stroke="#7d5a3b" stroke-width="8" stroke-linecap="round"/>'
    b+='</g>'
    cx=x+s*(xs[torn]+xs[torn+1])/2; cy=y+s*40
    b+=f'<path d="M{cx-17} {cy-17} l34 34 m0 -34 l-34 34" stroke="#fffaf0" stroke-width="15" stroke-linecap="round"/><path d="M{cx-17} {cy-17} l34 34 m0 -34 l-34 34" stroke="{INK}" stroke-width="7" stroke-linecap="round"/>'
    return b
def rack(x,y,n=9,of=12,st=22):
    b=''
    for i in range(of):
        q=x+i*st
        if i<n: b+=f'<g filter="url(#shs)"><path d="M{q-3} {y+44} v-34 h6 v34z" fill="#f0cf9a" stroke="#6b4522" stroke-width="1.5"/><path d="M{q-7} {y+12} l7 -20 7 20z" fill="url(#br)" stroke="#6b4522" stroke-width="1.5"/><path d="M{q-3} {y+44} l-6 10 v-18z M{q+3} {y+44} l6 10 v-18z" fill="#c4511b" stroke="#6b4522" stroke-width="1"/></g>'
        else: b+=f'<circle cx="{q}" cy="{y+44}" r="6" fill="#fffaf0" stroke="{INK}" stroke-width="3"/>'
    return b
def plate(x,y,w,q):
    return f'<g filter="url(#sh)"><rect x="{x}" y="{y}" width="{w}" height="58" rx="11" fill="url(#br)"/></g><rect x="{x+5}" y="{y+5}" width="{w-10}" height="48" rx="8" fill="#fffaf0"/>',t(x,y+5,40,q,INK,800,f'width:{w}px;text-align:center')
SHS='<filter id=shs x="-60%" y="-20%" width="220%" height="150%"><feDropShadow dx="2" dy="3" stdDeviation="2" flood-color="#1e2c4e" flood-opacity=".5"/></filter>'
def put(name,back,parts,target=True,css=''):
    b=svg(''.join(p[0] for p in parts),WOODD+PAP+SHS)+''.join(p[1] for p in parts)
    if target: at(back); b+=TARGET('C')
    page(name,back,b,css)
def edge(): return [speedo(108,966,84,.52,'36'),height(206,984),(sails(1614,924),''),(rack(1520,1004),''),plate(1804,1004,84,'9')]
def c2_fight(): put('C2_fight','cfight',[warn(),talk()]+edge())
def c2_calm(): put('C2_calm','ccalm' if os.path.exists(H+'/backs/ccalm.png') else 'cfight',[],False)
def c2_first(): put('C2_first','cfight',[task(),warn(True),talk()]+edge())
def c1_fight(): put('C1_fight','cfight_kite',[warn(),talk()])
if __name__=='__main__':
    for n,f in list(globals().items()):
        if n[:2] in('a_','b_','c_','c1','c2') and callable(f) and want(n): f()
