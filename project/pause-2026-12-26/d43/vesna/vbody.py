"""the closed form of Vesna's combed hair (without bun and loose strands), fitted to the outline of the drawing -> vbody.npy: height, half width, front, back"""
import numpy as np,vform as B
I=np.interp;CY=.004;CX=-.004;EX=2.12;C=np.array([0,CY,.165])
OUT=np.array([(145,722),(125,690),(108,650),(100,610),(97,560),(100,500),(108,455),(125,420),(135,390),(160,345),(200,305),(240,278),(260,262),(300,230),(350,206),(400,193),(450,187),(510,183),(560,188),(620,205),(680,235),(740,285),(790,335),(830,390),(850,440),(862,475),(870,510),(875,550),(876,600),(873,650),(865,690),(850,735),(830,780)],float)
Z=np.array([.060,.085,.110,.135,.160,.185,.210,.232,.250,.264,.275,.283,.288])
P0=np.stack([Z,[.062,.084,.100,.109,.113,.114,.111,.103,.091,.075,.055,.032,.010],[.030,.055,.085,.100,.112,.119,.120,.113,.100,.083,.061,.035,.011],[.082,.100,.114,.122,.126,.127,.124,.115,.102,.084,.062,.036,.011]],1)
def pts(T,n=72,m=60):
    z=np.linspace(.07,T[-1,0],m);t=np.linspace(0,2*np.pi,n,endpoint=False);w,f,b=(I(z,T[:,0],T[:,k])[:,None] for k in(1,2,3));s,c=np.sin(t)[None],np.cos(t)[None];r=1/((abs(s)/w)**EX+(abs(c)/np.where(c>0,f,b))**EX)**(1/EX);return np.stack([CX+s*r,CY-c*r,np.repeat(z[:,None],n,1)],-1).reshape(-1,3)
c2=np.array([490.,470.]);ang=np.unwrap(np.arctan2(OUT[:,1]-c2[1],OUT[:,0]-c2[0]));rad=np.hypot(*(OUT-c2).T)
def miss(T):
    q=B.pic(pts(T))-c2;a=np.arctan2(q[:,1],q[:,0]);r=np.hypot(*q.T);o=[]
    for A,R in zip(ang,rad): d=(a-A+np.pi)%(2*np.pi)-np.pi;k=np.abs(d)<.12;o.append((r*np.cos(d*1.0))[k].max()-R)
    return np.array(o)
if __name__=='__main__':
    T=P0.copy();pass
    for it in range(14):
        def res(v): D=v.reshape(-1,3)*[1,.0,1];X=T0.copy();X[:,1:]=T0[:,1:]*np.exp(D);return np.concatenate([miss(X)/3.316,2.2*((np.log(X[:,1:]/P0[:,1:]))[1:]-(np.log(X[:,1:]/P0[:,1:]))[:-1]).ravel()*20,np.log(X[:,1:]/P0[:,1:]).ravel()*9])
        T0=T.copy();v=np.zeros(39);r=res(v);J=np.stack([(res(v+e)-r)/3e-3 for e in np.eye(39)*3e-3],1);v=-np.linalg.lstsq(np.vstack([J,.5*np.eye(39)]),np.r_[r,v],rcond=None)[0];T=T0.copy();T[:,1:]*=np.exp(np.clip(v,-.2,.2).reshape(-1,3)*[1,.0,1])
    d=miss(T)/3.316;print('hair outline, mm: largest %.1f mean %.1f'%(abs(d).max(),abs(d).mean()),np.round(d,1));print(np.round(T*1e3,1));np.save('vbody.npy',T)
