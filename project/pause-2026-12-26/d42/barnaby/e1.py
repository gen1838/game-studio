s=open('barnaby.py').read()
def rep(a,b,n=1):
    global s
    assert a in s,a[:70]; s=s.replace(a,b,n)
rep("KX,KY,KZ=1.17,1.16,1.30","KX,KY,KZ=1.18,1.16,1.25")
rep("vr=8      # row 8","vr=10     # row 10");rep("if y<0 and abs(x)<.13:","if y<0 and abs(x)<.118:")
rep("c.append(C['shirt'] if i>=vr and x[1]<0 and abs(x[0])<.125 else","c.append(C['shirt'] if i>=vr else")
rep("R[0,j,2]-=.036*np.exp(-((abs(x)-.062)/.045)**2);R[0,j,1]-=.004","g_=np.exp(-((abs(x)-.066)/.046)**2);R[0,j,2]-=.062*g_;R[0,j,1]-=.012;R[1,j,2]-=.030*g_;R[1,j,1]-=.006")
rep("VEST=[(.978,.226,.170,.150),(1.000,.228,.176,.152)","VEST=[(.972,.236,.178,.156),(1.000,.234,.180,.156)")
rep("ring((0,.004,.934),X,Y,.236,.236,.176,.176,n,2.5)","ring((0,.004,.930),X,Y,.222,.222,.166,.150,n,2.5)");rep("y=.004-.176-.008","y=.004-.166-.008");s=s.replace("y,.934)","y,.926)").replace("y-.002,.934)","y-.002,.926)").replace("y+.001,.934)","y+.001,.926)")
a=s.index("    for th,ph,go,l,w,hk,e in((-4,50,176");b=s.index("    for x,k in((-1,0),(1,1)):\n        for th,ph,go,l,w,hk,e in((84")
s=s[:a]+'''    H.CC[2]=.184;H.RT=.139
    for th0,th1,w,hl,o in((-6,-10,.066,.060,.010),(-24,-38,.070,.056,.006),(15,24,.068,.058,.007),(-43,-68,.066,.056,.003),(36,58,.066,.056,.003)): L([(th0,66,-.022),(th0*.6+th1*.4,46,o),(th1,22,o+.002)],w,75,hl,.12,K0=6,K1=5)
    for x in(-1,1): L([(x*56,74,-.022),(x*74,62,.003),(x*96,56,.004)],.066,80,.056,x*.25,K0=6,K1=5);L([(x*72,86,-.022),(x*86,78,.003),(x*106,78,.004)],.058,80,.050,x*.25,K0=6,K1=5)
'''+s[b:]
rep("(150,60,10,.068,.048,80,10),(152,104,8,.064,.046,90,8),","(150,72,10,.068,.048,80,10),")
rep("L([(-10,40,-.018),(-20,56,.002),(-22,68,.000)]","L([(-12,52,-.018),(-24,64,.006),(-27,73,.004)]");rep("L([(16,40,-.018),(24,55,.002),(23,65,.000)]","L([(14,52,-.018),(22,63,.006),(22,71,.004)]")
rep("((-.030,.185,.052,.046,.014),(-.052,.140,.040,.040,.008),(-.004,.150,.070,.040,.020))","((-.030,.190,.050,.056,.022),(-.054,.130,.032,.046,.012),(-.004,.150,.062,.046,.032))")
rep("np.interp(z,[.03,.06,.10,.14,.19],[.074,.090,.099,.102,.103])","np.interp(z,[.03,.06,.10,.14,.19],[.078,.094,.101,.103,.104])")
open('barnaby.py','w').write(s)
b=open('../tam-game/build.py').read()
def r(a,c,n=1):
    global b
    assert a in b,a[:60]; b=b.replace(a,c,n)
b='"""Builds a person of the crew from parts.pkl: <name>.glb and .blend (rigged), <name>_pilot.glb (kite pose), or with --still two standing copies.\nRun: python <name>.py parts, then <python with bpy> build.py <output folder>"""\n'+b[b.index("import bpy"):]
r("FACE=HERE+'/tam_face_calm.png'","NAME=D['name'];OBJ=D['objects'];FACE=HERE+'/%s_face_calm.png'%NAME")
r("(('far_pilot','pilot',930),('far_head','head',470),('far_scarf','scarf',100)):","(('far_pilot','pilot',1000),('far_head','head',500)):")
a=b.index("    # the scarf runs straight back");c=b.index("    for s,n in(('Left','grip_l')");b=b[:a]+b[c:]
b=b.replace("'/tam_pilot.glb'","'/%s_pilot.glb'%NAME").replace("'TamRig'","'Rig'").replace("OUT+'/tam.glb'","OUT+'/%s.glb'%NAME").replace("OUT+'/tam.blend'","OUT+'/%s.blend'%NAME")
r("for n in('pilot','head','scarf','bell'):","for n in OBJ:")
r("'/tam_still.glb','stand','waves');still('/tam_turn.glb','rest','trail'","'/%s_still.glb'%NAME,'stand');still('/%s_turn.glb'%NAME,'rest'")
a=b.index("def still(");c=b.index("if '--still'");b=b[:a]+'''def still(name,pose):
    """no bones: only for looking at the person with the game's ink"""
    reset();mt=material('paint');mf=material('face',FACE)
    for n in OBJ: make(n,by(n),[mt,mf] if n=='head' else [mt],np.zeros(3),pose)
    export(OUT+name)
'''+b[c:]
open('build.py','w').write(b)
