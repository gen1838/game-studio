"""Poses for Tam: numbers only. R,T of every bone; skin() moves the parts."""
import numpy as np
from shape import J,PAR,nrm
def ax(v,a): v=nrm(np.asarray(v,float));a=np.radians(a);K=np.array([[0,-v[2],v[1]],[v[2],0,-v[0]],[-v[1],v[0],0]]);return np.eye(3)+np.sin(a)*K+(1-np.cos(a))*K@K
rx=lambda a:ax((1,0,0),a);ry=lambda a:ax((0,1,0),a);rz=lambda a:ax((0,0,1),a)
def between(a,b):
    a,b=nrm(a),nrm(b);c=np.cross(a,b);s=np.linalg.norm(c);return np.eye(3) if s<1e-8 else ax(c,np.degrees(np.arctan2(s,a@b)))
ORD=[]
while len(ORD)<len(PAR): ORD+=[b for b in PAR if b not in ORD and (PAR[b] is None or PAR[b] in ORD)]
def fk(D,A={},root=(0,0,0)):
    R,T={},{}
    for b in ORD:
        p=PAR[b];Rp,Tp=(R[p],T[p]) if p else (np.eye(3),np.asarray(root,float)+0*J[b]);pos=Rp@J[b]+Tp;Rb=A[b] if b in A else Rp@D.get(b,np.eye(3));R[b]=Rb;T[b]=pos-Rb@J[b]
    return R,T
def limb(D,A,root,up,lo,end,target,pole):
    R,T=fk(D,A,root);a=R[up]@J[up]+T[up];L1=np.linalg.norm(J[lo]-J[up]);L2=np.linalg.norm(J[end]-J[lo]);d=np.asarray(target,float)-a;q=min(np.linalg.norm(d),(L1+L2)*.998);d=nrm(d);x=(L1*L1-L2*L2+q*q)/(2*q);h=np.sqrt(max(L1*L1-x*x,0));pole=np.asarray(pole,float);pole=nrm(pole-d*(pole@d));e=a+d*x+pole*h;w=a+d*q
    A[up]=between(R[up]@(J[lo]-J[up]),e-a)@R[up];A[lo]=between(A[up]@(J[end]-J[lo]),w-e)@A[up]
def frame(f,n): f=nrm(f);n=np.asarray(n,float);n=nrm(n-f*(n@f));return np.stack([f,n,np.cross(f,n)],1)
def hand(A,s,fingers,palm):
    """fingers: direction of the fingers, palm: direction the palm looks"""
    f=nrm(J[s+'Fingers1']-J[s+'Hand']);p=np.cross(f,[0,1.,0]);p=p if p[2]<0 else -p;A[s+'Hand']=frame(fingers,palm)@frame(f,p).T
def curl(D,s,a1,a2,t1=15,t2=20):
    f=nrm(J[s+'Fingers1']-J[s+'Hand']);p=np.cross(f,[0,1.,0]);p=nrm(p if p[2]<0 else -p);x=np.cross(f,p);D[s+'Fingers1']=ax(x,a1);D[s+'Fingers2']=ax(x,a2)
    t=nrm(J[s+'Thumb2']-J[s+'Thumb1']);y=np.cross(t,p+ .6*nrm(np.cross(p,x)) if False else p*.8+f*.3);D[s+'Thumb1']=ax(y,t1);D[s+'Thumb2']=ax(y,t2)
def stand():
    """like the approved picture"""
    D={'Hips':ry(3)@rz(3),'Spine':ry(-2)@rx(-1),'Chest':ry(-2)@rx(-3)@rz(-2),'UpperChest':ry(-1.5),'Neck':rx(6),'Head':rx(-5)@ry(-2)@rz(2),'LeftShoulder':ry(6),'RightShoulder':ry(-6)};A={};root=np.array([-.012,0,-.006])
    A['LeftFoot']=rz(20);A['RightFoot']=rz(-24);A['LeftToes']=A['LeftFoot'];A['RightToes']=A['RightFoot']
    limb(D,A,root,'RightUpperLeg','RightLowerLeg','RightFoot',(-.122,.030,.105),(-.25,-1,0));limb(D,A,root,'LeftUpperLeg','LeftLowerLeg','LeftFoot',(.150,-.060,.105),(.30,-1,0))
    limb(D,A,root,'RightUpperArm','RightLowerArm','RightHand',(-.262,-.030,.828),(-.6,1,.1));limb(D,A,root,'LeftUpperArm','LeftLowerArm','LeftHand',(.135,-.205,.945),(1,.35,-.45))
    hand(A,'Right',(.08,-.22,-1),(1,.1,.1));hand(A,'Left',(-.78,-.50,-.32),(.25,.25,-1));curl(D,'Right',14,22,6,10);curl(D,'Left',28,40,4,8);return D,A,root
def afraid():
    """shrinks back: shoulders up, arms drawn in, knees soft"""
    D={'Hips':rx(6),'Spine':rx(7),'Chest':rx(7),'UpperChest':rx(3),'Neck':rx(-4),'Head':rx(-12)@rz(-6),'LeftShoulder':ry(-14)@rz(6),'RightShoulder':ry(14)@rz(-6)};A={};root=np.array([0,.045,-.045])
    A['LeftFoot']=rz(8);A['RightFoot']=rz(-20);A['LeftToes']=A['LeftFoot'];A['RightToes']=A['RightFoot']
    limb(D,A,root,'RightUpperLeg','RightLowerLeg','RightFoot',(-.115,.100,.105),(-.1,-1,0));limb(D,A,root,'LeftUpperLeg','LeftLowerLeg','LeftFoot',(.092,-.070,.105),(-.1,-1,0))
    limb(D,A,root,'RightUpperArm','RightLowerArm','RightHand',(-.085,-.265,1.165),(-1,.1,-.9));limb(D,A,root,'LeftUpperArm','LeftLowerArm','LeftHand',(.080,-.285,1.130),(1,.1,-.9))
    hand(A,'Right',(.42,-.12,.9),(.55,1,.0));hand(A,'Left',(-.42,-.12,.9),(-.55,1,.0));curl(D,'Right',45,60,20,20);curl(D,'Left',50,62,20,20);return D,A,root
DROP=(.285,-.100)   # her shoulders: behind the wrists, above them
GRIP=.325   # half the distance between the hands on the bar
def hang():
    """lies almost level under the kite: arms reach forward to the bar, back a little arched, head up, legs straight out behind. (posing_1m.py: the steeper pose with hands 1 m apart)"""
    D={'Hips':rx(80),'Spine':rx(-6),'Chest':rx(-8),'UpperChest':rx(-7),'Neck':rx(-24),'Head':rx(-27),'LeftShoulder':rz(8)@ry(-10),'RightShoulder':rz(-8)@ry(10),'Satchel':rx(-66)};A={};root=np.zeros(3)
    R,T=fk(D,A,root);h=R['Hips']@J['Hips']+T['Hips']
    for s,x in(('Left',1),('Right',-1)):
        sh=R[s+'UpperArm']@J[s+'UpperArm']+T[s+'UpperArm'];limb(D,A,root,s+'UpperArm',s+'LowerArm',s+'Hand',(x*(GRIP+.0045),sh[1]-DROP[0],sh[2]+DROP[1]),(x*1.,.25,-.55))
        hand(A,s,(x*-.05,-1,.10),(0,-.10,-1));curl(D,s,72,78,30,30)
        limb(D,A,root,s+'UpperLeg',s+'LowerLeg',s+'Foot',(x*(.140+.02*(x>0)),h[1]+(.710 if x<0 else .682),h[2]+(.022 if x<0 else .070)),(x*.22,-.1,-1));A[s+'Foot']=A[s+'LowerLeg']@rx(40);A[s+'Toes']=A[s+'Foot']@rx(6)
    return D,A,root
def bones(p): D,A,root=p;return fk(D,A,root)
def skin(p,R,T,V=None):
    V=p['V'] if V is None else V;o=np.zeros_like(V)
    for b,w in p['W'].items(): o+=w[:,None]*(V@R[b].T+T[b])
    return o
def moved(parts,R,T):
    out=[]
    for p in parts:
        q=dict(p);q['V']=skin(p,R,T)
        if p.get('NV') is not None: n=np.zeros_like(p['NV']);[n.__iadd__(w[:,None]*(p['NV']@R[b].T)) for b,w in p['W'].items()];q['NV']=nrm(n)
        out.append(q)
    return out
def wave(p,at,path,widths=None):
    """preview only: lays the straight scarf along a path"""
    from shape import SCARF0
    V=p['V']-SCARF0;path=np.asarray(path,float);s=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(path,axis=0),axis=1))]);f=lambda t:np.stack([np.interp(t,s,path[:,k]) for k in range(3)],1);y=V[:,1];c=f(y);t=nrm(f(y+.02)-f(y-.02));up=np.array([0,0,1.]);tw=np.radians(55+38*np.sin(y*2.6+.4));w=nrm(up-t*(t@up)[:,None]);n=np.cross(t,w);wd=w*np.sin(tw)[:,None]+n*np.cos(tw)[:,None];nn=np.cross(wd,t);q=dict(p);q['V']=at+c+wd*V[:,:1]+nn*V[:,2:];return q
