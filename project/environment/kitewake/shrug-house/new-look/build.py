# python-with-bpy build.py [-x] [house ...]   builds the houses of Shrug in the new look from the old ones (../shrug.py, ../row.py). -x writes the glb files here.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); UP=os.path.dirname(HERE); sys.path[:0]=[HERE,UP,os.path.join(UP,'..','harbour-house'),os.path.join(UP,'..','harbour-house','new-look')]
import bpy,copy; from turn import *; import shrug
BRASS=('#b89c62',9)
LOOK=Look('#d98d68','#cc7a58','clay','clay',own={'paint:#5b4336':('#8a6350',CLAY),'paint:#4d5155':GLASS,'paint:#a8644a':BRASS,'worn':'#dcbf9f','paint:#8a6d51':('#a07d5a',4),'paint:#a5825f':('#b08c67',4),'paint:#6f5540':('#8b6a4e',4)},part={'chimney':'clay','step':'stone','arch stone':'clay','bare stone':'clay','sill':'stone','bench':'clay','ridge bed':'clay','cap':'clay'},foot='#bd7a5a')
ROWS=copy.copy(LOOK); ROWS.round={'tile':.075,'ridge tile':.05} # the few large tiles of the row houses are rounded here
def pale(t,n): # plaster has come off near the ground and at the corners
    for i,(pl,u0,u1,top) in enumerate(t.planes[:4]):
        if u1-u0>3: patch(t,pl,u0+.05,1,(.55,.95) if i%2 else (.42,.6)); patch(t,pl,u1-.05,-1,(.40,.7) if i%2 else (.62,1.05))
def patch(t,pl,u,g,size): # a broken edge, from the corner down to the ground
    r=t.h.r; at=t.h.onwall(pl,t.tree); a,b=size; P=[(0,.02),(0,b*r.uniform(.9,1.1))]
    for k,(x,y) in enumerate(((.22,1.02),(.40,.78),(.58,.80),(.62,.52),(.86,.40),(.80,.16),(1.,.02))): P.append((a*x*r.uniform(.9,1.1),max(.02,b*y*r.uniform(.88,1.1) if y>.1 else .02)))
    if not t.free(pl,[(u+g*(x*.9+.06),y*.9+.04) for x,y in P]): return
    bm=bmesh.new(); bm.faces.new([bm.verts.new(at(u+g*x,y)) for x,y in P]); bm.normal_update(); [f.normal_flip() for f in bm.faces if f.normal.dot(Vector(pl[2]))<0]; t.h.add(bm,BARE,False)
BARE=('#dcbf9f',CLAY)
def make(name,i):
    near,farm,o=shrug.BUILD[name]; big=name=='shrug_house'
    def f():
        t=Turned(near(),LOOK if big else ROWS,False,20+i,cut=not big); t.everything(); t.wear(6 if big else 4); pale(t,2 if big else 1)
        q=farm(); [ribs(s,8 if big else 4) for s in q.solids]; r=Turned(q,LOOK,True,20+i,marks=False); return t.h,r.h,o
    return f
export(HERE,{n:make(n,i) for i,n in enumerate(shrug.BUILD)},sys.argv[1:])
