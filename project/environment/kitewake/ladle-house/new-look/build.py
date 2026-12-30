# python-with-bpy build.py [-x] [house ...]   builds the houses of Ladle in the new look from the old ones (../ladle.py, ../ladle_row.py). -x writes the glb files here.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); UP=os.path.dirname(HERE); sys.path[:0]=[HERE,UP]+[os.path.join(UP,'..',x) for x in ('harbour-house','harbour-house/new-look','shrug-house','sunday-house')]
import bpy,copy; from turn import *; import ladle
OWN={'paint:#806349':'#8d7055','paint:#97775a':'#a68564','paint:#5e4a3a':'#7f644b','paint:#74523f':('#7d5f4e',4),'paint:#6d5b50':('#7d5f4e',4),'paint:#5a3a2c':('#8a5a46',CLAY),'paint:#8a5a42':('#a87a5e',5),'worn:#fffffe':('#a87a5e',5),'worn:#878279':('#a39a8c',5),'paint:#d98d58':('#d28b5e',CLAY),'paint:#eaa468':('#dfa06c',CLAY),
 'paint:#807d77':('#6f706c',9),'paint:#4f4e49':('#6a6a66',9)}
OWN.update({'paint:#9a8f82':'#a3a19b','paint:#92887d':'#9a9893','paint:#a09485':'#aaa8a1','paint:#8c857d':'#94928e'})
LOOK=Look('#9a9890','#d6805f','blocks','clay',own=OWN,part={**{n:'clay' for n in ('arch stone','jamb','lintel','sill','cap')},'chimney':'blocks','ridge bed':'stone','chimney tile':'clay','floor':'clay'},foot='#8a897f',frame='paint:#807d77',lint='paint:#9a8f82',sill='paint:#92887d',panes=(('#7d5f4e',4),))
LOOK.less=('arch stone','lintel','sill'); LOOK.round={'jamb':0,'door':0,'rafter':0,'grille':0,'purlin':0}; ROWS=copy.copy(LOOK); ROWS.round={'jamb':0,'purlin':0,'verge':0,'tile':.075,'ridge tile':.05}
# the stones of the arch and the boards of the door were drawn in a picture: here each is a part of its own
old_arch,old_door=ladle.whole_arch,ladle.arch
def whole_arch(h,*a,**k):
    o=old_arch(h,*a,**k); split_arch(h,o,['paint:#9a8f82','paint:#92887d','paint:#a09485','paint:#8c857d']); return o
def arch(h,cuts):
    k=len(h.solids); old_door(h,cuts); leaf=[s for i,s in enumerate(h.solids) if i>=k and s['name']=='door'][0]; h.solids=[s for s in h.solids if s is not leaf]
    c,r,z=ladle.AC+.04,ladle.AR-.01,ladle.AZ; t=math.radians(80); pl=(V(c-r+.03,.33,0),V(math.cos(t),math.sin(t),0),V(math.sin(t),-math.cos(t),0)); top=lambda u:z+math.sqrt(max(0,(r-.03)**2-(r-.03-u)**2)); w=1.16/5
    for i in range(5):
        a,b=w*i+.007,w*(i+1)-.007; u=[a,(a+b)/2,b]; ladle.plate(h,pl,[(a,.07),(b,.07)]+[(x,top(x)) for x in u[::-1]],-.075,0.,('paint:#97775a','paint:#806349')[i%2],'door')
ladle.whole_arch,ladle.arch=whole_arch,arch
def jambs(h): # one slab lay behind each window: now a stone on each side of it
    P=[(o['v'].min(0),o['v'].max(0)) for o in h.solids if o['name']=='window']; L=[]
    for o in h.solids:
        a,b=o['v'].min(0),o['v'].max(0); W=[(p,q) for p,q in P if o['name']=='jamb' and np.abs((p+q)/2-(a+b)/2).max()<.12]
        if not W: L.append(o); continue
        p,q=W[0]; e=int(np.argmax((b-a)[:2]))
        for lo,hi in ((a[e],p[e]-.004),(q[e]+.004,b[e])): x,y=a.copy(),b.copy(); x[e],y[e]=lo,hi; n=1-e; g=1 if (a+b)[n]>0 else -1; (y if g>0 else x)[n]+=g*.03; k=h.box(x,y,o['c'][0]); h.solids.pop(); k['name']='jamb'; L.append(k)
    h.solids=L; return h
def firelight(h,far=False): # the light of the hearth (it is in the left wall) on the walls one sees through the open half of the door; from afar a spot on the door
    tone={}; at={}; key=lambda p:tuple(round(float(q),3) for q in p); hot='#fe0113'
    def fan(mid,rings): # rings of (points, colour) round a middle; the colours run into each other
        bm=bmesh.new(); L=[[bm.verts.new(p) for p in P] for P,c in rings]; m=bm.verts.new(mid[0]); tone[key(mid[0])]=mid[1]
        for P,c in rings: tone.update({key(p):c for p in P})
        F=[bm.faces.new((m,a,b)) for a,b in zip(L[0],L[0][1:]+L[0][:1])]+[bm.faces.new(q) for A,B in zip(L,L[1:]) for q in zip(A,B,B[1:],A[1:])]; bm.normal_update()
        for q in F:
            n=q.normal; (n.y>.5 or n.x>.5) and q.normal_flip()
        k=len(h.v); h.add(bm,(hot,13),False); at.update({i:tone[key(h.v[i])] for i in range(k,len(h.v))})
    n=5 if far else 9; T=np.linspace(math.pi,0,n); arc=lambda x,w,t,y,z=.07:[(x+w*math.cos(a),y,z+t*math.sin(a)) for a in T]
    if far: x=ladle.AC; fan(((x,-.13,.35),'#ffc56a'),[(arc(x,.50,1.25,-.13),'#e8923f'),(arc(x,.92,2.1,-.105),'#8f6a4c')])
    else:
        x,y=-3.25,4.13; edge=[(-4.55,y,.07),(-4.55,y,1.2),(-4.55,y,2.2),(-4.1,y,3.05),(x,y,3.05),(-2.3,y,3.05),(-1.35,y,2.4),(-1.35,y,1.2),(-1.35,y,.07)]
        fan(((x,y,.85),'#ffd07a'),[(arc(x,.55,1.45,y),'#f2a24a'),(arc(x,1.0,2.25,y),'#c8733a'),(edge,'#7c4c32')])
        x=-1.36; fan(((x,2.6,1.2),'#c8733a'),[([(x,.4,.07),(x,.4,3.0),(x,y,3.0),(x,y,.07)],'#7c4c32')])
    plain=h.mesh
    def mesh(*a,**k):
        o=plain(*a,**k); me=o.data; C=me.color_attributes['Color'].data; want=rgb(hot)
        for p in me.polygons:
            if all(np.abs(np.array(C[i].color_srgb[:3])-want).max()<.01 for i in p.loop_indices):
                for i,j in zip(p.loop_indices,p.vertices): C[i].color_srgb=(*rgb(at[j]),1.)
        return o
    h.mesh=mesh
FAR=copy.copy(LOOK); FAR.roof='#f0a47e'; FAR.own={**OWN,'paint:#7d6757':('#7d5f4e',4),'paint:#85694f':('#8a6d53',4),'paint:#9a6e58':('#8d7055',4),'paint:#886450':('#7f644b',4)} # doors and shutters as brown as the near ones
def make(name,i):
    near,farm,o=ladle.BUILD[name]; big=name=='ladle_house'
    def f():
        t=Turned(near() if big else jambs(near()),LOOK if big else ROWS,False,60+i,cut=not big,**(dict(E=3.8) if big else {})); t.everything(); t.quoins(3.75 if big else None,high=.46 if big else .42,back=big); t.everything(); print(name,'near stones',t.rubble(24 if big else 14,high=.42),sorted(t.count.items(),key=lambda q:-q[1])[:9])
        q=farm(); [ribs(s,8 if big else 4) for s in q.solids]; r=Turned(q,FAR,True,60+i,marks=False); big and (firelight(t.h),firelight(r.h,True)); return t.h,r.h,o
    return f
export(HERE,{n:make(n,i) for i,n in enumerate(ladle.BUILD)},sys.argv[1:])
