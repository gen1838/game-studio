s=open('barnaby.py').read()
def rep(a,b,n=1):
    global s
    assert a in s,a[:70]; s=s.replace(a,b,n)
# waistcoat: the hem turns in, so nothing black shows under its points
rep("    V,F0=loft(R);c=[]\n    for i in range(m-1):","    inn=R[0]*[.86,.86,0]+[0,0,1.012];R=np.concatenate([inn[None],R]);V,F0=loft(R);c=[C['jacketB']]*n;F1=F0[n:]\n    for i in range(m-1):")
rep("x=V[list(F0[i*n+j])].mean(0)","x=V[list(F1[i*n+j])].mean(0)")
rep("S.torsow(V),S=rowedges(0,n))\n    disc","S.torsow(V),S=rowedges(1,n))\n    disc")
# rosettes: pleats on the face
rep("p=flat('rosette',q,r,.010,C[a],20);p['C']=[C[a] if (i%20)%2 else DK[a] for i in range(len(p['F']))]","p=pleats(q,r,a)")
rep("v=p['V'];cc=np.array(q);k=np.arange(len(v))%2;p['V']=cc+(v-cc)*(1-.05*k)[:,None];","")
rep("def medals():",'''def pleats(q,r,a,k=24):
    q=np.array(q,float);n=nrm(np.array([q[0]*2.2,-1,(q[2]-1.2)*.5]));u=nrm(np.cross(Z,n));v=np.cross(n,u);t=np.arange(k)*2*np.pi/k;w=1-.07*(np.arange(k)%2);R=[q+n*h+np.outer(np.cos(t)*w*f*r,u)+np.outer(np.sin(t)*w*f*r,v) for h,f in((-.006,.97),(.004,1.),(.010,.50))];V,F_=loft(np.array(R));return part('pilot','rosette',V,F_,[C[a] if i>=2*k or (i%k)//2%2 else DK[a] for i in range(len(F_))],S.torsow(V),A=np.zeros(len(V)))
def medals():''')
rep("(-.098,1.258,","(-.112,1.222,");rep("(.080,1.266,","(.092,1.236,");rep("(-.122,1.150,('blue'","(-.120,1.134,('blue'");rep("(-.142,1.296,.038","(-.150,1.308,.038");rep("(.138,1.292,.044","(.150,1.302,.044");rep("(.148,1.146,","(.152,1.150,")
# collar above the waistcoat, neckerchief as a roll in front of the shirt
rep("if k<75: y=min(y,float(torso_y(x,z,True))-.010)","if k<80: y=min(y,float(torso_y(x,z,True))-.018);i[1]=min(i[1],float(torso_y(i[0],i[2],True))-.012)")
rep("-np.cos(q)*.006,.010])","-np.cos(q)*.012,.012])")
rep("P=np.stack([np.sin(a)*(.096-.016*(np.cos(a)<.3)),.004-np.cos(a)*(.098-.030*(np.cos(a)<0)+.020*(np.cos(a)>0)*np.cos(a))","P=np.stack([np.sin(a)*(.096-.016*(np.cos(a)<.3)),.004-np.cos(a)*(.098-.030*(np.cos(a)<0)+.034*(np.cos(a)>0)*np.cos(a))")
# pointed ends with straight edges
rep("t=np.linspace(0,1,8);xx=x*(.008+.066*t**.75)","t=np.array([0,.12,.25,.40,.55,.72,.88,1]);xx=x*(.008+.054*t**.8)")
rep("np.interp(t,[0,.2,.5,.72,.88,1],[.022,.046,.064,.054,.028,.004])","np.interp(t,[0,.2,.55,1],[.022,.042,.066,.003])")
rep("goldB='#b98b34'","goldB='#a57f3a'")
open('barnaby.py','w').write(s)
