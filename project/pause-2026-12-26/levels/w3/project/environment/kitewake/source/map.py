# x east, z along the lane, as in kitewake/flights/map.json. Doorstep, Shrug, Sunday, Long Breath: from that file. The rest proposed.
I=[("Doorstep",-135,0,148,"honey",0,"M-26 0 L-16 -22 L-6 -44 L4 -46 L16 -20 L26 0 L10 16 L2 30 L-8 14Z"),
("Shrug",-70,700,150,"clay",0,"M-36 0 Q-34 -20 -20 -19 Q-8 -18 -4 -9 L3 -12 Q8 -23 21 -23 Q36 -21 37 0 Q34 10 28 24 Q21 8 14 6 L-14 6 Q-20 10 -24 30 Q-34 10 -36 0Z"),
("Sunday",70,1930,165,"dye, once",0,"M-38 -2 L-20 -2 L-20 -8 L-2 -8 L-2 -2 L6 -2 L6 -18 L9 -18 L9 -2 L15 -2 L15 -18 L18 -18 L18 -2 L24 -2 L24 -18 L27 -18 L27 -2 L38 -2 L38 5 L28 5 L28 12 L18 12 L18 19 L-14 19 L-14 12 L-26 12 L-26 5 L-38 5Z"),
("Long Breath",0,4000,210,"timber",0,"M-14 0 L-8 -2 L-6 -24 L-9 -24 L-9 -28 L-4 -28 L0 -66 L4 -28 L10 -28 L10 -24 L7 -24 L9 -2 L14 0 L6 20 L1 38 L-7 18Z"),
("Ladle",1450,1150,150,"bells",1,"M-34 0 L4 0 L20 -6 Q32 -18 33 -32 L38 -36 L41 -30 Q40 -10 24 2 L8 8 Q2 24 -14 24 Q-32 22 -34 0Z"),
("Halfloaf",1650,2500,155,"grain",1,"M-46 0 Q-42 -32 0 -34 Q42 -32 46 0 L30 14 L4 26 L-26 14Z"),
("Mind the Goat",-1150,2900,190,"wool, cheese",1,"M-12 0 Q-16 -20 -34 -26 L-36 -30 Q-14 -32 -2 -8 Q10 -40 40 -46 L41 -41 Q22 -34 14 0 L6 22 L0 38 L-6 20Z")]
X=lambda x,z:150+z*0.243
Y=lambda x:430-x*0.142
ink,paper="#1c2433","#f4e7cc"
s=[f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1280 960" font-family="Trebuchet MS, Verdana, sans-serif"><rect width="1280" height="960" fill="{paper}"/><rect y="700" width="1280" height="260" fill="#cfe2ec"/>']
t=lambda x,y,a,z=22,c=ink,w="normal",an="middle",halo=paper:s.append(f'<text x="{x}" y="{y}" font-size="{z}" fill="{c}" font-weight="{w}" text-anchor="{an}" paint-order="stroke" stroke="{halo}" stroke-width="7" stroke-linejoin="round">{a}</text>')
t(40,52,"The islands from above",30,w="bold",an="start"); t(40,80,"Solid line: the lane of the story, 4 km, about two minutes. Dotted: other lanes. Dashed outline: place proposed here.",18,an="start")
P={n:(X(x,z),Y(x)) for n,x,z,*_ in I}
def line(a,b,d): s.append(f'<path d="M{P[a][0]} {P[a][1]} L{P[b][0]} {P[b][1]}" stroke="{"#c0421d" if not d else "#6d7486"}" stroke-width="{7 if not d else 3}" {"stroke-dasharray=&quot;3 10&quot;".replace("&quot;",chr(34)) if d else ""} stroke-linecap="round"/>')
for a,b in [("Doorstep","Ladle"),("Shrug","Ladle"),("Ladle","Halfloaf"),("Halfloaf","Sunday"),("Halfloaf","Long Breath"),("Mind the Goat","Sunday"),("Mind the Goat","Long Breath")]: line(a,b,1)
for a,b in [("Doorstep","Shrug"),("Shrug","Sunday"),("Sunday","Long Breath")]: line(a,b,0)
fill={"Doorstep":"#d8b07c","Shrug":"#cc734d","Sunday":"#8d7c93","Long Breath":"#6a6d84","Ladle":"#a8adad","Halfloaf":"#dca84c","Mind the Goat":"#d06a40"}
for n,x,z,h,m,p,d in I:
    a,b=P[n]; s.append(f'<g transform="translate({a} {b}) scale(1.35)"><path d="{d}" fill="{fill[n]}" stroke="{ink}" stroke-width="2.4" stroke-linejoin="round" {"stroke-dasharray=" + chr(34)+"6 4"+chr(34) if p else ""}/></g>')
    t(a,b+(66 if n not in("Long Breath","Mind the Goat") else 76),n,22,w="bold"); t(a,b+(88 if n not in("Long Breath","Mind the Goat") else 98),m,18)
s.append(f'<path d="M1050 620 h243" stroke="none"/><path d="M970 628 h243 m0 -8 v16 m-243 -16 v16" stroke="{ink}" stroke-width="3" fill="none"/>'); t(1091,658,"1 km, 29 seconds level",18)
s.append(f'<path d="M1200 90 v-60 m-10 16 l10 -16 l10 16" stroke="{ink}" stroke-width="4" fill="none"/>'); t(1184,67,"wind (proposed)",20,an="end")
t(40,738,"The same islands from the side: heights are stretched two and a half times",20,w="bold",an="start",halo="none")
H=lambda m:925-m*0.6*1.0
C=[(0,"at the start"),(40,"from flight 8"),(80,"from flight 15"),(120,"from flight 24")]
for c,l in C: s.append(f'<rect x="0" y="{H(c)}" width="1280" height="{960-H(c)}" fill="#ffffff" opacity="0.38"/>')
for c,l in C: t(500,H(c)+16,f"cloud at {c} m {l}",16,an="start",halo="none")
for n,x,z,h,m,p,d in I:
    k=0.62; s.append(f'<g transform="translate({X(x,z)} {H(h)}) scale({k})"><path d="{d}" fill="{ink}" opacity="0.9"/></g>'); 
s.append('</svg>'); open(__import__('os').path.join(__import__('os').path.dirname(__import__('os').path.abspath(__file__)),'..','map.svg'),'w').write("".join(s))
