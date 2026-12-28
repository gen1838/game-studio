"""the head alone from the drawing's angle and from all sides"""
import sys,os;sys.path.insert(1,'../barnaby');sys.path.insert(1,'../tam');import numpy as np,vform as B,vhead as H
from PIL import Image
import toon as T
def render(parts,R,c,span,W,Ht,face):
    P=[]
    for p in parts:
        q=dict(p);q['V']=(p['V']-c)@R.T;q['NV']=None if p.get('NV') is None else p['NV']@R.T;q.setdefault('A',np.zeros(len(p['V'])));q.setdefault('S',[]);q.setdefault('UV',None);q['obj']='head';P.append(q)
    M=T.merge(P);return T.view(M,0,0,np.zeros(3),span,W,Ht,face=face)
def Rz(a): a=np.radians(a);c,s=np.cos(a),np.sin(a);return np.array([[c,-s,0],[s,c,0],[0,0,1.]])
CAMR=np.stack([B.ROWU/B.s_,B.VIEW,-B.ROWV/B.s_])
if __name__=='__main__':
    P=H.head();f=Image.open(sys.argv[1] if len(sys.argv)>1 else 'vesna_face_calm.png');n=sum(len(q)-2 for p in P for q in p['F']);print('triangles',n)
    for p in P:
        d=[(q[i],q[(i+1)%len(q)]) for q in p['F'] for i in range(len(q))];s=set(d);b=[k for k in d if (k[1],k[0]) not in s]
        if b or not np.isfinite(p['V']).all(): print('open',p['name'],len(b))
    c=B.ray(np.array([[575,650.]]))[0];im=render(P,CAMR,c,1300/B.s_,900,1017,f).crop((0,0,900,990));d=Image.open('calm_head.png').convert('RGB').resize((900,1017)).crop((0,0,900,990));o=Image.new('RGB',(2700,1890),'white');o.paste(d,(0,0));o.paste(im,(900,0));o.paste(Image.blend(d,im.convert('RGB'),.5),(1800,0))
    for i,a in enumerate((0,50,90,135,180,-135)): o.paste(render(P,Rz(-a) if 1 else 0,np.array([0,0,.165]),.40,450,450,f).resize((450,450)),(450*i,990))
    for i,a in enumerate((-120,-90,0,180)):
        R=Rz(-a);t=np.radians(35);R=np.array([[1,0,0],[0,np.cos(t),-np.sin(t)],[0,np.sin(t),np.cos(t)]])@R;o.paste(render(P,R if i>1 else Rz(-a),np.array([0,0,.165]),.40,450,450,f),(450*i,1440))
    o.save('v.png')
