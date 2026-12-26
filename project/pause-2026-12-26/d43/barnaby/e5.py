s=open('barnaby.py').read()
def rep(a,b,n=1):
    global s
    assert a in s,a[:70]; s=s.replace(a,b,n)
rep("import shape as S,headshape as H,facepaint as F","sys.path.insert(1,os.path.join(HERE,'..'))\nimport shape as S,headshape as H,facepaint as F,crewhair")
rep("KX,KY,KZ=1.25,1.17,1.25","KX,KY,KZ=1.24,1.17,1.17");rep("P0(np.asarray(p,float)/[KX,KZ])","P0(np.asarray(p,float)/[KX,1.25])")
rep("wide=1+.16*np.exp(-((v[:,2]-.028)/.040)**2)","wide=1+.22*np.exp(-((v[:,2]-.022)/.050)**2)")
a=s.index("    H.CC[:]=");b=s.index("def build():")
s=s[:a]+'''    sk=S.parts[n0];h=crewhair.Hair(sk['V']-S.HEAD,sk['F'],[(0,50),(22,51),(42,56),(56,66),(68,82),(82,86),(100,92),(116,112),(135,128),(180,134)],.016,top=.012,back=.010,dark=H.HAIR2);h.scalp();L=h.lock
    # the back and the crown: broad locks like roof tiles, falling back and down
    for ph,st,n,ln,w,li in((112,20,5,30,.062,.012),(88,0,6,36,.070,.016),(62,20,6,40,.078,.014),(34,0,5,44,.084,.010)):
        for i in range(n): t=180+(i-(n-1)/2)*(178 if ph>40 else 190)/n;x=np.sign(t-180) if abs(t-180)>1 else 0;L([(t,ph-6),(t+3*x,ph+ln*.45),(t-6*x,ph+ln)],w,.009,li,curl=.012*(-1)**i)
    # sides: from the temple back over the ear
    for x in(-1,1): L([(x*62,60),(x*84,66),(x*108,80),(x*122,96)],.056,.009,.020,curl=-x*.012);L([(x*50,54),(x*74,54),(x*100,64),(x*120,80)],.064,.010,.026,curl=-x*.010);L([(x*62,70),(x*78,78),(x*96,84)],.036,.007,.012)
    # the top: from the forehead up and over to his left, as drawn
    L([(-46,53),(-58,38),(-88,38),(-112,50)],.074,.012,.030);L([(-34,52),(-40,28),(-130,14),(-170,34)],.080,.014,.024)
    L([(-20,51),(-14,26),(90,10),(130,34)],.084,.016,.028);L([(-4,51),(6,30),(62,24),(100,44)],.080,.017,.034,curl=.010);L([(14,51),(24,36),(58,36),(88,54)],.072,.014,.034,curl=.010);L([(32,53),(42,44),(68,50),(94,66)],.058,.011,.030)
    # two strands fall on the forehead
    L([(-2,43),(-8,52),(-20,62),(-31,70)],.034,.010,.010,curl=.006,k=8);L([(4,44),(8,53),(15,61),(14,69)],.026,.009,.010,k=8)
    # sideburns: on the skin, from the temple in front of the ear down the jaw, narrowing to a point on the cheek
    for x in(-1,1): L([(x*64,68),(x*70,92),(x*62,118),(x*46,132)],.058,.007,.004,on='skin',root=.55,full=.5,tip=.12);L([(x*76,84),(x*76,108),(x*70,128)],.040,.006,.007,on='skin',k=7);L([(x*58,96),(x*56,112),(x*44,122)],.034,.006,.005,on='skin',k=7)
'''+s[b:]
# collar: lower, open, points lying on the waistcoat
rep("1.466+.026*(1+np.cos(t+np.pi))/2],1);nn=np.stack([np.sin(t),-np.cos(t),np.full(17,.55)],1)","1.452+.020*(1+np.cos(t+np.pi))/2-.020*np.abs(np.linspace(-1,1,17))**3],1);nn=np.stack([np.sin(t),-np.cos(t),np.full(17,.95)],1)")
rep("t=np.radians(np.linspace(28,332,17))","t=np.radians(np.linspace(36,324,17))")
rep("(1.395,.206,.120,.120),(1.428,.165,.094,.100)","(1.395,.198,.120,.118),(1.428,.150,.094,.096)")
open('barnaby.py','w').write(s)
