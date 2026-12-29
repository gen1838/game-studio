# python-with-bpy build.py [-x] [house ...]   builds the houses of Sunday in the new look from the old ones (../sunday.py, ../sunday_row.py). -x writes the glb files here.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); UP=os.path.dirname(HERE); sys.path[:0]=[HERE,UP,os.path.join(UP,'..','harbour-house'),os.path.join(UP,'..','harbour-house','new-look')]
import bpy; from turn import *; import sunday
from shrug import bx
OWN={'paint:#7d95a3':'#7f9fb4','paint:#758d9b':'#7797ad','paint:#647a87':'#6b8798','paint:#d0ba82':'#d9c284','paint:#c6af76':'#d0b878','paint:#a5946c':'#b3a071','paint:#cfa49c':'#d8a8a0','paint:#c69a92':'#cf9e96','paint:#a5807a':'#b58a83',
 'paint:#82735f':'#8d7860','paint:#978871':'#a58c6c','paint:#65584a':'#7f644b','paint:#4e5558':GLASS,'worn':('#a58c6c',4),'paint:#7f6a5c':('#8a6f5e',9),'paint:#7a6c5d':('#86715d',9),'paint:#d6cfc3':('#dcd7d0',8),'paint:#4b4a48':('#6b6660',5),'paint:#ae8a70':('#c08a68',CLAY)}
def slates(o,U,r): # every slate a grey of its own; moss only in small patches near the eaves and the edges
    x,y,z=o['v'].mean(0); m=.5+.25*math.sin(1.9*y+1.3*x)+.25*math.sin(3.1*y-2.*z+.7); edge=max(0,1-abs(z-3.2)/1.3); t=r.uniform(.91,1.09); w=r.uniform(-.015,.02)
    out=[(hx(rgb(c)*t*V(1+w,1,1-w)),k) for c,k in U]
    if m*(.55+.45*edge)+r.uniform(-.1,.1)>.72: out=[(hx(rgb(c)*.55+rgb('#a3a068')*.45),k) for c,k in out]
    return out
LOOK=Look('#999993','#96958a','rubble','clay',vary={'slate':slates,'ridge slate':slates},own=OWN,part={'chimney':'rubble','ridge slate':'clay','slate':'clay','sill':'clay','cap':'clay','step':'stone'},foot='#8a8a80',frame='paint:#978871',lint='paint:#978871',sill='paint:#8f908c')
# the boards of the three doors were drawn in a picture: here they are four real boards
old=sunday.door
def door(h,pl,a,b,z0,z1,cuts,lint,cols,side,which):
    k=len(h.solids); old(h,pl,a,b,z0,z1,cuts,lint,cols,side,which); f=.075; n=-sunday.DEEP
    h.solids=[o for i,o in enumerate(h.solids) if i<k or not (o['name']=='door' and o['c'][0].startswith('worn'))]
    w=(b-a-2*f)/4
    for i in range(4): u=a+f+w*i; bx(h,pl,u+.008,u+w-.008,n-.05,n+.035,z0-.03,z1-f+.01,cols[i%2],'door')
sunday.door=door
import copy; FAR=copy.copy(LOOK); FAR.roof='#a7a396' # the slates' thick edges make the near roof a little lighter
def patches(o,k): # a far roof keeps the tones of its slates: every large slope in three broad patches, grey, bluish and a little moss
    v=list(o['v']); F=[]; C=[]; j=k
    for f,c in zip(o['f'],o['c']):
        p=o['v'][f]
        if len(f)==4 and c.startswith('roof'):
            m=np.cross(p[1]-p[0],p[2]-p[0]); a=np.linalg.norm(m)
            if a>2.5 and m[2]/a>.3:
                q=int(np.argmin([abs(p[i][2]-p[(i+1)%4][2]) for i in range(4)])); A,B,D,E=(p[(q+i)%4] for i in range(4)); n=len(v); h=rgb(c[5:12]); j+=1
                for s,t in ((0,0),(.18,.50),(.84,.58),(1,1)): v+=[A*(1-s)+B*s,E*(1-t)+D*t]
                for i in range(3): F.append([n+2*i,n+2*i+2,n+2*i+3,n+2*i+1]); C.append('roof:'+hx(np.minimum(1,h*(V(.94,.96,.99),V(1.03,1.03,1.03),V(.99,.995,.93))[(i+j)%3])))
                continue
        F.append(f); C.append(c)
    o['v']=np.array(v); o['f']=F; o['c']=C
def make(name,i):
    near,farm,o=sunday.BUILD[name]; big=name=='sunday_house'
    def f():
        t=Turned(near(),LOOK,False,40+i,cut=not big); t.everything(); t.quoins(2.75 if big else None,back=big); t.everything(); print(name,'near stones',t.rubble(40 if big else 20),sorted(t.count.items(),key=lambda q:-q[1])[:9])
        q=farm(); [patches(s,i) for s in q.solids]; r=Turned(q,FAR,True,40+i,marks=False); return t.h,r.h,o
    return f
export(HERE,{n:make(n,i) for i,n in enumerate(sunday.BUILD)},sys.argv[1:])
