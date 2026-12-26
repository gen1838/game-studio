s=open('barnaby.py').read()
def rep(a,b,n=1):
    global s
    assert a in s,a[:70]; s=s.replace(a,b,n)
# brows and forehead
rep("q=[(s*15,181+h),(s*30,181+h),(s*49,172+h*.6),(s*70,159+h*.3)]","q=[(s*13,191+h),(s*27,187+h),(s*47,174+h*.6),(s*71,156+h*.3)]")
rep("st(d,[(s*9,182+h),(s*11,172+h)],[.4,1.4],LINE)","st(d,[(s*6,188+h),(s*8,177+h),(s*7,170+h)],[.4,1.6,.5],LINE);st(d,[(s*8,203+h),(s*18,206+h),(s*28,203+h)],[.4,1.3,.4],LINE)")
# striped ribbons
rep("def medals():",'''def striped(c,dx,L,w,cols,off=.004,notch=0.):
    """a hanging ribbon with painted stripes; notch: swallow tail"""
    x,z=c;m=len(cols);u=np.linspace(-1,1,m+1);R=[]
    for t in(0,.5,1):
        cx,cz=x+dx*t,z-L*t;P=[]
        for v in u: a=cx+v*w/2;b=cz+(notch*(1-abs(v))*1.6 if t==1 else 0);P.append((a,float(torso_y(a,b,True))-off,b))
        P+=[(a,y+off+.003,b) for a,y,b in P[::-1]];R.append(P)
    V,F_=loft(np.array(R));k=2*(m+1);C_=[C[cols[i%k]] if i<2*k and i%k<m else C[cols[0]] for i in range(len(F_))]
    part('pilot','ribbon',V,F_,C_,S.torsow(V),S=[(i*k+j,(i+1)*k+j) for i in(0,1) for j in(0,m)]+[(2*k+j,2*k+j+1) for j in range(m)],A=None)
def medals():''')
rep("for x,z,r,a,b in((-.142,1.300,.036,'blue','blue'),(.138,1.292,.038,'red','red'),(.088,1.140,.033,'yellow','yellow')):","for x,z,r,a,b in((-.142,1.296,.038,'blue',('blue',)),(.138,1.292,.044,'red',('red','yellow','red')),(.088,1.140,.035,'yellow',('yellow','gold','yellow'))):")
rep("for dx in(-.017,.017): strip((x+dx*.5,z-r*.6),dx,.085,.020,C[b])","for dx in(-.017,.017): striped((x+dx*.6,z-r*.6),dx,.088,.024,b,notch=.012)")
rep("q=(x,float(torso_y(x,z,True))-.004,z);p=flat('rosette',q,r,.010,C[a],16)" if "C[a],16)" in s else "q=(x,float(torso_y(x,z,True))-.004,z);p=flat('rosette',q,r,.010,C[a],20)","q=(x,float(torso_y(x,z,True))-.004,z);p=flat('rosette',q,r,.010,C[a],20);p['C']=[C[a] if (i%20)%2 else DK[a] for i in range(len(p['F']))]")
rep("def strip(c,dx","DK=dict(blue='#2f4c82',red='#932a22',yellow='#bd9230')\ndef strip(c,dx")
rep("for x,z,a in((-.098,1.262,'red'),(.082,1.268,'blue'),(-.122,1.150,'yellow'),(.148,1.150,'red')):","for x,z,a in((-.098,1.258,('red','yellow','red')),(.080,1.266,('blue','white','red','white','blue')),(-.122,1.150,('blue','yellow','blue')),(.148,1.146,('red','white','red','white','red'))):")
rep("strip((x,z-.004),0,.030,.022,C[a],.004)","striped((x,z-.004),0,.032,.028,a)")
# collar with long points
a=s.index("    t=np.radians(np.linspace(36,324,17))");b=s.index("    # red neckerchief: ring")
s=s[:a]+'''    d=np.array([33,40,48,58,72,90,115,145,180.]);d=np.concatenate([d,360-d[-2::-1]]);t=np.radians(d);e=np.minimum(d,360-d);R=[]
    for q,k in zip(t,e):
        i=np.array([np.sin(q)*.092,.010-np.cos(q)*(.092 if k<90 else .088),np.interp(k,[33,60,100,180],[1.424,1.450,1.474,1.492])]);r=np.interp(k,[33,40,48,60,90,180],[.205,.196,.178,.160,.142,.132]);z=np.interp(k,[33,40,48,58,72,90,180],[1.338,1.366,1.398,1.432,1.458,1.462,1.456])
        x=np.sin(q)*r;y=.010-np.cos(q)*np.interp(k,[33,90,180],[.12,.13,.128])
        if k<75: y=min(y,float(torso_y(x,z,True))-.010)
        o=np.array([x,y,z]);m=(i+o)/2+np.array([np.sin(q)*.006,-np.cos(q)*.006,.010]);u=np.array([0,0,-.008]);R.append([i,m,o,o+u*.8+[0,.004*np.cos(q),0],m+u,i+u])
    V,F_=loft(np.array(R));k=6;part('pilot','collar',V,F_,C['shirt'],{'UpperChest':np.full(len(V),.85),'Neck':np.full(len(V),.15)},S=[(i*k+2,(i+1)*k+2) for i in range(len(R)-1)]+[(a_,b_) for r_ in(0,len(R)-1) for a_,b_ in((r_*k,r_*k+1),(r_*k+1,r_*k+2))])
'''+s[b:]
# neckerchief: folds, wrapped knot, broad ends
a=s.index("    k=P[0]+[0,-.022,-.012];");b=s.index("def watch():")
s=s[:a]+'''    ribbon('fold',P[[1,2,3,4]]+nrm(nn[[1,2,3,4]])*.012+[0,0,-.006],nn[[1,2,3,4]],[.006,.012,.014,.004],.006,C['redB'],W,sharp=False);ribbon('fold',P[[-1,-2,-3,-4]]+nrm(nn[[-1,-2,-3,-4]])*.012+[0,0,.004],nn[[-1,-2,-3,-4]],[.006,.012,.014,.004],.006,C['redB'],W,sharp=False)
    k=P[0]+[0,-.022,-.014];R=[ring(k+Z*q+X*q*.12,X,Y,r,r,r*.80,r*.80,10,2.5) for q,r in((-.031,.012),(-.022,.022),(-.004,.026),(.014,.024),(.027,.014))];V,F_=loft(R);part('pilot','knot',V,F_,[C['red'] if i%10 not in(1,2,8) else C['redB'] for i in range(len(F_))],{'UpperChest':1.},A=np.zeros(len(V)))
    v=np.linspace(-1,1,7);a_=v*1.25;q=np.stack([k[0]+np.sin(a_)*.027,k[1]-np.cos(a_)*.0215,k[2]+.004+.013*v],1);ribbon('wrap',q,np.stack([np.sin(a_),-np.cos(a_),0*v],1),[.020,.026,.029,.030,.029,.025,.018],.006,C['red'],W)
    for x,L_ in((-1,.150),(1,.168)):
        t=np.linspace(0,1,8);xx=x*(.008+.066*t**.75);zz=k[2]-.014-L_*t;yy=np.minimum(torso_y(xx,zz,True)-.012,k[1]+.006+.03*t);p=np.stack([xx,yy,zz],1);nx=[(x*.25,-1,.1)]*8;ribbon('end',p,nx,np.interp(t,[0,.2,.5,.72,.88,1],[.022,.046,.064,.054,.028,.004]),.011,C['red'],W,sharp=False)
        ribbon('fold',p[:5]+[x*.004,-.010,0],nx[:5],[.006,.013,.014,.009,.002],.005,C['redB'],W,sharp=False)
'''+s[b:]
# sideburns: tufts along the jaw
rep("def build():",'''def tufts(h):
    for x in(-1,1):
        for P,w,li,c in(([(66,98),(74,112),(84,120)],.030,.020,.010),([(63,108),(69,122),(78,131)],.030,.022,.010),([(56,114),(59,128),(66,140)],.028,.020,.010),([(46,118),(46,130),(50,140)],.024,.012,.008),([(70,86),(78,98),(87,104)],.022,.012,.006)): h.lock([(x*a,b) for a,b in P],w,.010,li,curl=x*c,on='skin',k=6,root=.8,full=.3)
def build():''')
i=s.index("    # sideburns: on the skin");j=s.index("def tufts(h):");s=s[:j].rstrip('\n')+"\n    tufts(h)\n"+s[j:]
open('barnaby.py','w').write(s)
