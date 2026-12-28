# The harbour house in the new look: every part of ../hero.py with its edges rounded, new colours, and new round straw roofs.
import math, numpy as np
from soft import *
import soft, hero, houses, parts
from hero import W,L,XR,E,ORIGIN,top
IRON=('#8d8a86',9); LIGHT=('#e9dcae',9)
NEW={parts.WALL:WALL,parts.STAIN:WALL,parts.ROOF:STRAW,parts.TRIM:BLUE,parts.DOOR:BLUE,parts.STONE:STONE,parts.STEP:STONE,parts.WOOD:WOOD,parts.WOODL:WOOD2,parts.ROPE:ROPE,parts.IRON:IRON,parts.GLASS:GLASS,parts.WEIGHT:GREY,'paint:#b9b7a6':LIGHT}
def bend(p): # up to 5 cm, nothing under the roof
    q=1-min(1,max(0,p[2])/E); m=min(1,q*3); return V(p[0]+m*.03*math.sin(.8*p[1]+1.1*p[2]+1),p[1]+m*.03*math.sin(.9*p[0]+1.2*p[2]+3),p[2])
BOXES=[((-W,0,-9),(0,L,6.9)),((-7.98,.12,-9),(-W+.2,5.9,2.95)),((-W,0,6.9),(0,L,6.9))]
def hidden(p): return any(all(a[i]+.02<p[i]<b[i]-.02 for i in range(3)) for a,b in BOXES) or (0<p[1]<L and .02<9.7-.99*abs(p[0]-XR)-p[2] and p[2]>6 and .02<p[1]<L-.02)
def turn(h,o,far,size): # one solid of the old house
    bm=bmesh.new(); tag=bm.faces.layers.int.new('tag'); vs=[bm.verts.new(p) for p in o['v']]; cols=sorted(set(o['c'])); wall=cols[-1]==parts.WALL and any(c==parts.WALL for c in o['c']); n=0
    for f,c in zip(o['f'],o['c']):
        if len(set(f))<3: continue
        try: bm.faces.new([vs[i] for i in f])[tag]=cols.index(c)
        except ValueError: n+=1
    bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=1e-4); big=wall and len(o['v'])>20
    if not big and not all(hidden(w.co) for w in bm.verts): bmesh.ops.delete(bm,geom=[q for q in bm.faces if all(hidden(w.co) for w in q.verts)],context='FACES')
    if not bm.faces: bm.free(); return
    bmesh.ops.dissolve_limit(bm,angle_limit=.06,verts=bm.verts[:],edges=bm.edges[:],delimit={'MATERIAL'}) if not big and len(cols)==1 else None
    bm.normal_update(); short=min(e.calc_length() for e in bm.edges)
    if not far:
        big_box=len(o['v'])<=8; w=.035 if big else min(.045,.24*short) if big_box else min(.04,.22*max(short,.12))
        ok=lambda e:e.is_convex and (not big or not all(abs(q.co.z-e.verts[0].co.z)<1e-3 for q in e.verts) or True)
        if o['n'] in ('tube','round') or callable(o['n']) and o['q'] is None and len(o['v'])>12 and not wall and STONE!=NEW[cols[0]]: w=0
        flat=NEW[cols[0]]==STONE and len(o['v'])>8 and max(p[1] for p in o['v'])-min(p[1] for p in o['v'])<2
        if flat and any(e.is_boundary for e in bm.edges): # stones in the wall: their face drawn in, as many triangles as before
            F=[q for q in bm.verts if not q.is_boundary]; m=sum((q.co for q in F),Vector())/max(1,len(F))
            for q in F: d=m-q.co; q.co+=d*min(.22,.045/max(d.length,.01))
        elif w>=size: h.round(bm,w,1,ok,42)
    if big:
        for z in (0,.75,2.4,4.6): bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],dist=1e-4,plane_co=(0,0,z),plane_no=(0,0,1))
    bmesh.ops.delete(bm,geom=[q for q in bm.faces if all(v.co.z<-.8 for v in q.verts)],context='FACES')
    c=[NEW[k] for k in cols]; h.add(bm,lambda q:c[q[tag]],True,(lambda p:h.foot(p[2])) if wall else None)
def side_straw(h,far): # over the store: a slab with round edges
    s_=V(-1,0,-.65)/math.hypot(.65,1); n=V(-.65,0,1)/math.hypot(.65,1); t0=V(-W+.02,0,4.93); y0,y1=-.35,6.32; R=[]
    for y,e in (((y0,1),(y0+.18,0),(y1-.18,0),(y1,1)) if far else ((y0,1),(y0+.05,.42),(y0+.2,0),(1.6,0),(3.9,0),(y1-.2,0),(y1-.05,.42),(y1,1))):
        q=.10*e; w=0 if far else .03*math.sin(1.7*y); S=((0,-q),(3.30-q,.02-q),(3.66-q,-.22),(3.46-q,-.56+q),(0,-.5+q)) if far else ((0,-q),(1.2,w-q),(2.4,.02-w-q),(3.25-q,.03-q),(3.55-q,-.07-q*.6),(3.68-q,-.27),(3.62-q,-.46+w),(3.42-q,-.58+q),(3.1,-.5+q),(0,-.5+q)); R.append([t0+s_*t+n*l+V(0,y,0) for t,l in S])
    h.grid(R,lambda f:ENDS if f.normal.z<-.2 or abs(f.normal.y)>.8 else STRAW)
def bell_straw(h):
    d=V(0,-.80,-.60); n=V(0,-.60,.80); t0=V(0,.0,8.06); R=[]
    for x,e in ((-3.44,1),(-3.38,.4),(-3.26,0),(-2.63,0),(-2.0,0),(-1.88,.4),(-1.82,1)): q=.06*e; w=.02*math.sin(4*x); R.append([t0+d*t+n*l+V(x,0,0) for t,l in ((0,-q),(.62,w-q),(1.12-q,-q),(1.24-q,-.10),(1.18-q,-.25+q),(.95,-.25+q),(0,-.25+q))])
    h.grid(R,lambda f:ENDS if f.normal.z<-.2 or abs(f.normal.x)>.8 else STRAW)
def main(h,far): houses.straw(h,XR,top,3.5,.80,-.60,L+.58,(.5,.17,-.17,-.5),far,(.22,.6,1.5,2.4),1.7)
def make(far=False,size=.03):
    hero.main_roof=lambda *a,**k:None; o=hero.far() if far else hero.hero(); h=Soft(5,bend); k0=None; first=o.solids[0]
    for s in o.solids:
        if 'ink' in s or (far and parts.ROOF in s['c'] and max(p[1] for p in s['v'])>4): continue
        k=len(h.f); turn(h,s,far,size)
        if s is first: tree=h.tree(k)
    main(h,far); side_straw(h,far)
    if far: # small frames, timbers, corner stones and ropes, so that the change to the near model does not show
        def quad(pts,c): bm=bmesh.new(); bm.faces.new([bm.verts.new(p) for p in pts]); h.add(bm,c)
        def flat(pl,u0,u1,z0,z1,n,c): quad([hero.at(pl,u,n,z) for u,z in ((u0,z0),(u1,z0),(u1,z1),(u0,z1))],c)
        for pl,u0,u1,z0,z1 in (('g',-1.52,-.86,4.78,5.68),('s',8.52,9.28,4.84,5.78),('r',-6.92,-6.24,1.60,2.44)): flat(pl,u0,u1,z0,z1,.045,FRAME); flat(pl,u0-.1,u1+.1,z1,z1+.21,.09,WOOD); flat(pl,u0-.1,u1+.1,z0-.18,z0,.09,STONE)
        for a,b,z0,z1 in ((.40,.45,3.98,4.40),(.80,.66,3.49,3.95),(.52,.46,.94,1.28)): flat('g',-a,.03,z0,z1,.04,STONE); flat('s',-.03,b,z0,z1,.04,STONE)
        for a,z0,z1 in ((.66,2.80,3.14),(.62,5.92,6.32)): flat('g',-W-.03,-W+a,z0,z1,.04,STONE)
        for yr,ye,lf in ((2.05,.48,1.80),(4.2,2.97,5.28),(8.65,7.46,7.50),(10.5,9.43,10.62)):
            for g,y in ((1,ye),(-1,lf)): quad([(XR+g*.42,yr-.05,top(.42)+.07),(XR+g*.42,yr+.05,top(.42)+.07),(XR+g*3.2,y+.05,top(3.2)+.07),(XR+g*3.2,y-.05,top(3.2)+.07)],ROPE)
    if not far:
        bell_straw(h); PL=hero.PL
        h.worn(PL['g'],tree,[(-2.0,3.6,.8,.42,.6),(-4.7,4.0,.5,.4,.55),(-.9,6.4,.6,.35,.5)],[houses.crack(-.6,4.2,-1),houses.crack(-2.6,3.3,1)]*houses.CRACKS)
        h.worn(PL['s'],tree,[(4.0,3.9,.6,.4,.55),(7.9,6.1,.7,.3,.5)],[houses.crack(7.6,5.4,1)]*houses.CRACKS); h.worn(PL['b'],tree,[(-1.6,3.9,.8,.5,.6),(-4.4,6.0,.7,.5,.55)],[houses.crack(-2.5,6.4,1)]*houses.CRACKS); h.worn(PL['l'],tree,[(7.4,3.4,.9,.5,.6),(10.7,4.3,.5,.5,.5)],[houses.crack(6.9,5.6,1)]*houses.CRACKS)
    h.v=[p-V(*ORIGIN) for p in h.v]
    for n,p,yaw in o.empties: h.mark(n,p-V(*ORIGIN),yaw)
    return h
