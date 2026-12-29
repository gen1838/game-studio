# Turns a house of the old look (parts.House: closed, named solids) into one of the new look: edges rounded, windows and doors set back into
# the wall, walls slightly bent, finished colours in the corners. Used by <island>-house/new-look/build.py. Places, sizes and marks stay.
import bpy,bmesh,math,os,numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from soft import *
CLAY=12
rgb=lambda h:V(*(int(h[i:i+2],16)/255 for i in (1,3,5)))
hx=lambda c:'#%02x%02x%02x'%tuple(int(round(min(1,max(0,x))*255)) for x in c)
def lift(h,k=.14): c=rgb(h); g=c.mean(); return hx((c*.92+g*.08)*(1-k)+k) # old colours were chosen for ink and dark pictures
KINDS=dict(rubble=14,blocks=15,leaf=6,wood=4,stone=5,clay=CLAY,metal=9,cloth=0,plaster=8,glass=9)
PART={**{n:'wood' for n in ('boards','verge','eave board','rafter','purlin','door','window','shutter','lintel','chimney boards')},**{n:'stone' for n in ('sill','step','arch stone','jamb','cap','flashing','bare stone','bench','ridge slate','slate','floor')},
 **{n:'clay' for n in ('tile','eave tiles','ridge tile','ridge bed','pot','chimney tile')},**{n:'metal' for n in ('iron','gutter','down pipe','copper pipe','white pipe','pipe clip','clip','grille','tap')}}
class Look: # less: parts of which only the front edges are rounded. vary: {part name: f(solid, colours, random) -> colours}. one island. wall, roof: its colours; kinds of wall and roof; own: {old colour: new colour}; part: {name: kind}
    def __init__(s,wall,roof,wallkind='plaster',roofkind='clay',own={},part={},foot=None,round_={},flat=(),k=.14,frame='paint:#a5825f',lint='paint:#a5825f',sill='paint:#cdb698',panes=(GLASS,),tags={},vary={},less=()): s.less=less; s.tags,s.vary=tags,vary; s.frame,s.lint,s.sill,s.panes=frame,lint,sill,panes; s.wall,s.roof,s.wk,s.rk,s.own,s.part,s.round,s.flat,s.k=wall,roof,wallkind,roofkind,own,{**PART,**part},round_,flat,k; s.foot=foot or hx(rgb(wall)*.80+.02)
    def colour(s,c,name):
        t=c.split('@')[1][:1] if '@' in c else ''; c=c.split('@')[0]; m,h=c.split(':'); part=s.part.get(name,'wood')
        q=s.tags.get((name,t)) or s.tags.get(m[0]+t) if t else None # houses whose wall picture held several materials say which by a tag
        if q: return (hx(rgb(q[0])*(.45+.55*rgb(h))),q[1])
        if c in s.own: q=s.own[c]; return q if isinstance(q,tuple) else (q,KINDS[part])
        if m=='wall': return (hx(rgb(s.wall)*(.5+.5*rgb(h).mean())),KINDS[s.wk])
        if m=='roof': return (hx(rgb(s.roof)*(.35+.65*rgb(h))),KINDS[s.rk])
        if m=='lamp': return ('#'+h.lstrip('#'),13) # shines by itself
        if m=='worn' and isinstance(s.own.get('worn'),tuple): return s.own['worn']
        if m=='worn': return (s.own.get('worn') or s.wall,KINDS[s.wk if name in ('wall','bench') else part])
        return (lift(h,s.k),KINDS[part])
def polymesh(o,look,name):
    bm=bmesh.new(); tag=bm.faces.layers.int.new('tag'); vs=[bm.verts.new(p) for p in o['v']]; C=[look.colour(c,name) for c in o['c']]; U=sorted(set(C))
    for f,c in zip(o['f'],C):
        if len(set(f))<3: continue
        try: bm.faces.new([vs[i] for i in f])[tag]=U.index(c)
        except ValueError: pass
    bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=2e-4); return bm,tag,U
def tree_of(L): v=[];f=[]; [(f.extend([[i+len(v) for i in q] for q in o['f']]),v.extend(tuple(p) for p in o['v'])) for o in L]; return BVHTree.FromPolygons(v,f)
def planes_of(o,least=3): # the upright sides of a wall body: (origin, along, outwards), u0, u1, top
    out={}
    for f in o['f']:
        p=o['v'][f]; n=sum(np.cross(p[i],p[(i+1)%len(p)]) for i in range(len(p))); a=np.linalg.norm(n)/2
        if a<1e-6: continue
        n=n/(2*a)
        if abs(n[2])>.05: continue
        k=(round(n[0],2)+0.,round(n[1],2)+0.,round(float(n@p.mean(0)),1)+0.); q=out.setdefault(k,[0,[],n]); q[0]+=a; q[1]+=list(p)
    R=[]
    for a,P,n in out.values():
        if a<least: continue
        P=np.array(P); U=V(-n[1],n[0],0); O=n*(n@P.mean(0)); O=V(O[0],O[1],0); u=P@U; R.append(((O,U,n),(u-O@U).min(),(u-O@U).max(),P[:,2].max()))
    return R
class Turned:
    def __init__(s,old,look,far=False,seed=1,amp=.03,extra=None,cut=True,E=None,marks=True,wallnames=('wall',),w=.035,setback=.13):
        s.look=look; s.old=old; amp=0 if far else amp # far walls stay flat, so that doors and windows lie on them
        walls=[o for o in old.solids if o['name'] in wallnames] or [old.solids[0]]; s.body=walls[0]; s.planes=[q for q in planes_of(s.body) if q[0][0]@q[0][2]>(s.body['v']@q[0][2]).max()-.08]; main=[p for p in s.planes]
        s.E=E or min(p[3] for p in main); lo=min(o['v'][:,2].min() for o in walls); r=np.random.default_rng(seed).uniform(0,6,4); EE=s.E
        def bend(p):
            q=1-min(1,max(0,p[2])/EE); m=min(1,q*3)*amp; return V(p[0]+m*math.sin(.8*p[1]+1.1*p[2]+r[0]),p[1]+m*math.sin(.9*p[0]+1.2*p[2]+r[1]),p[2])
        s.count={}; h=s.h=Soft(seed,bend); h.footc=look.foot; s.far=far; s.wt=tree_of(walls); s.shift={}
        if cut and not far: s.openings(walls[0],setback)
        s.framed=set(); far and s.farwindows()
        for o in old.solids:
            if o['name'] in look.flat and not far: continue
            k=len(h.f); s.one(o,any(o is q for q in walls),w); s.count[o['name']]=s.count.get(o['name'],0)+len(h.f)-k
            if o is walls[0]: s.tree=h.tree(k)
        if marks:
            for n,p,yaw in old.empties: h.mark(n,p,yaw)
    def inside(s,p,d=.015):
        q=s.wt.find_nearest(Vector(p)); return q[0] is not None and (Vector(p)-q[0]).dot(q[1])<-d
    def side(s,p,reach=.45): # the wall plane that a part belongs to
        B=[(abs((p-O)@N),i) for i,((O,U,N),u0,u1,t) in enumerate(s.planes) if u0-.6<(p-O)@U<u1+.6 and -.5<(p-O)@N<reach]; return min(B)[1] if B else None
    def openings(s,body,back):
        """rows of glued-on windows and doors get a hole, and move back into it"""
        G={}
        order=sorted(range(len(s.old.solids)),key=lambda j:s.old.solids[j]['name'] in ('iron','bars'))
        for j in order:
            o=s.old.solids[j]
            if o['name'] not in ('window','door','grille','pane','bars','iron'): continue
            i=s.side(o['v'].mean(0)); 
            if i is None: continue
            (O,U,N),*_=s.planes[i]; q=o['v']-O; b=[(q@U).min(),(q@U).max(),o['v'][:,2].min(),o['v'][:,2].max()]
            for g in G.setdefault(i,[]):
                if b[0]<g[0][1]+.04 and b[1]>g[0][0]-.04 and b[2]<g[0][3]-.02 and b[3]>g[0][2]+.02: g[0]=[min(b[0],g[0][0]),max(b[1],g[0][1]),min(b[2],g[0][2]),max(b[3],g[0][3])]; g[1].append(j); break
            else:
                if o['name'] not in ('iron','bars'): G[i].append([b,[j]])
        cuts=[]; h=s.old
        for i,L in G.items():
            (O,U,N),*_=s.planes[i]
            for b,J in L:
                big=max((h.solids[j] for j in J if h.solids[j]['name'] not in ('iron','bars')),key=lambda o:np.ptp((o['v']-O)@U)*np.ptp(o['v'][:,2])); q=(big['v']-O); front=big['v'][q@N>(q@N).max()-.004]; P=[(float((p-O)@U),float(p[2])) for p in front]; c=np.mean(P,0); P.sort(key=lambda p:math.atan2(p[1]-c[1],p[0]-c[0]))
                if max(p[0] for p in P)-min(p[0] for p in P)<.8*(b[1]-b[0]): P=[(b[0],b[2]),(b[1],b[2]),(b[1],b[3]),(b[0],b[3])] # a double door
                m=len(P)
                v=[O+U*a+N*n+V(0,0,z) for n in (-back-.02,.4) for a,z in P]; f=[tuple(range(m))[::-1],tuple(range(m,2*m))]+[(k,(k+1)%m,m+(k+1)%m,m+k) for k in range(m)]; k=h.solid(v,f,body['c'][0]); h._volume(k); k['name']='cut'; cuts.append(k)
                for j in J: s.shift[id(h.solids[j])]=-N*back
                door=any(h.solids[j]['name']=='door' for j in J); s.rings=getattr(s,'rings',[]); door or s.rings.append((s.planes[i][0],[min(p[0] for p in P),max(p[0] for p in P),min(p[1] for p in P),max(p[1] for p in P)],back))
        if cuts: n=body['name']; h.carve(body,cuts); body['name']=n; s.wt=tree_of([body])
        for pl,(a,b,z0,z1),back in getattr(s,'rings',[]):
            O,U,N=pl; at=lambda e,n:[O+U*x+N*n+V(0,0,z) for x,z in ((a+e,z0+e),(b-e,z0+e),(b-e,z1-e),(a+e,z1-e))]; s.h.grid([at(-.01,-.045),at(.065,-.045),at(.085,-.07),at(.085,-back)],s.look.colour(s.look.frame,'window'),False,True)
    def farwindows(s):
        """far panes become a frame with a smaller pane, a lintel and a sill: flat faces, 6 triangles each"""
        L=s.look; fr=L.colour(L.frame,'window')
        for o in s.old.solids:
            C=[L.colour(c,o['name']) for c in o['c']]
            if not any(c in L.panes for c in C): continue
            i=s.side(o['v'].mean(0))
            if i is None: continue
            s.framed.add(id(o)); (O,U,N),*_=s.planes[i]; q=o['v']-O; a,b,n,z0,z1=(q@U).min(),(q@U).max(),(q@N).max(),o['v'][:,2].min(),o['v'][:,2].max(); e=min(.10,.16*(b-a)); X=[(a+e,b-e,z0+e,z1-e,n+.03,next(c for c in C if c in L.panes))]
            if L.lint: X+=[(a-.17,b+.17,z1,z1+.20,n+.02,L.colour(L.lint,'lintel')),(a-.06,b+.06,z0-.15,z0,n+.025,L.colour(L.sill,'sill'))]
            for u0,u1,w0,w1,m,c in X: bm=bmesh.new(); bm.faces.new([bm.verts.new(O+U*u+N*m+V(0,0,z)) for u,z in ((u0,w0),(u1,w0),(u1,w1),(u0,w1))]); s.h.add(bm,c,False)
    def one(s,o,wall,w):
        L,name=s.look,o['name']; bm,tag,U=polymesh(o,L,name); h=s.h
        if id(o) in s.framed: U=[L.colour(L.frame,'window') if c in L.panes else c for c in U]
        if id(o) in s.shift: bmesh.ops.translate(bm,vec=Vector(s.shift[id(o)]),verts=bm.verts[:])
        if wall:
            bmesh.ops.dissolve_limit(bm,angle_limit=.012,verts=bm.verts[:],edges=bm.edges[:]); bm.normal_update()
            if not s.far:
                h.round(bm,w,1,lambda e:e.is_convex and e.verts[0].co.z<s.E+3 and not (abs(e.link_faces[0].normal.z)>.3 and abs(e.link_faces[1].normal.z)>.3) and min(q.co.z for q in e.verts)<s.E+2,60)
                if s.E>3.6: zs=(0,.75,s.E*.36,s.E*.68)
                else: zs=(0,.75,s.E*.6)
            else: zs=(0,.75)
            low=min(q.co.z for q in bm.verts)
            for z in zs: bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],dist=1e-4,plane_co=(0,0,z),plane_no=(0,0,1))
            bm.normal_update(); bmesh.ops.delete(bm,geom=[q for q in bm.faces if q.normal.z<-.9 and q.calc_center_median().z<low+.05],context='FACES')
            base=lambda c:U[c]; h.add(bm,lambda q:U[q[tag]],True,lambda p:h.foot(p[2])); return
        if name in L.vary: U=L.vary[name](o,U,h.r)
        hid={v:s.inside(v.co) for v in bm.verts}
        if any(hid.values()) and not all(hid.values()) and name not in ('tile','eave tiles','slate'): bmesh.ops.delete(bm,geom=[f for f in bm.faces if all(hid[v] for v in f.verts)],context='FACES')
        if name in ('tile','slate','ridge tile','shingle') and not s.far: bm.normal_update(); bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.normal.z<-.2 or f.calc_area()<2e-4],context='FACES') # undersides that lie on the boards
        if s.far or not bm.faces: 
            if bm.faces: h.add(bm,lambda q:U[q[tag]],True)
            return
        r=L.round.get(name,{'lintel':.045,'sill':.045,'shutter':.022,'step':.05,'arch stone':.04,'door':.022,'verge':.03,'eave board':.025,'purlin':.045,'rafter':.04,'jamb':.03,'cap':.05,'chimney':.05,'pot':0,'bench':.06,'bare stone':.03,'flashing':.02,'post':.04,'tie':.04,'brace':.03,'frame':.03,'stilt':.05,'beam':.04,'rail post':.03,'rail':.02,'pole':.04,'landing':.03,'timber':.035,'quoin':.045,'belt':.04}.get(name,0))
        if r:
            if len(U)==1: bmesh.ops.dissolve_limit(bm,angle_limit=.05,verts=bm.verts[:],edges=bm.edges[:])
            bm.normal_update(); short=min(e.calc_length() for e in bm.edges); h.round(bm,r if name in L.round else min(r,max(.24*short,.012)),1,lambda e:e.is_convex and not (any if name in L.less else all)(s.inside(v.co) for v in e.verts),28 if name in L.round else 42) # edges inside the wall stay sharp: nobody sees them
        h.add(bm,lambda q:U[q[tag]],True)
    # ---- wear and relief, only where the wall is bare: rays from outside must meet the wall itself
    def everything(s): s.all=BVHTree.FromPolygons([tuple(p) for p in s.h.v],s.h.f)
    def free(s,pl,P,tol=.05):
        O,U,N=pl
        for u,z in P:
            p=s.h.bend(O+U*u+V(0,0,z)); q=s.all.ray_cast(Vector(p+N*1.3),Vector(-N),2.)
            if q[0] is None or abs((V(*q[0])-p)@N)>tol: return False
        return True
    def spots(s,n,a,b,z0=1.,z1=None,gap=.3,area=True):
        """n bare places (plane, u, z), a wide and b high each side, spread over the walls by their size"""
        r=s.h.r; out=[]; A=np.array([(u1-u0)*min(t,z1 or t) for _,u0,u1,t in s.planes]); A=A/A.sum()
        for _ in range(n*30):
            if len(out)>=n: break
            i=int(r.choice(len(A),p=A)); pl,u0,u1,t=s.planes[i]; u=r.uniform(u0+a+.1,u1-a-.1) if u1-u0>2*a+.3 else 0; z=r.uniform(z0,(z1 or t)-b)
            if any(j==i and abs(u-x)<2*a+gap and abs(z-y)<2*b+gap for j,_,x,y in out): continue
            if s.free(pl,[(u+x*a,z+y*b) for x in (-1,0,1) for y in (-1,0,1)]): out.append((i,pl,u,z))
        return [q[1:] for q in out]
    def wear(s,n=4,size=(.7,.42),k=.42,cracks=2):
        c=s.look.colour('wall:#ffffff','wall')
        for pl,u,z in s.spots(n,size[0],size[1]): s.h.worn(pl,s.tree,[(u,z,size[0]*s.h.u(.8,1.1),size[1]*s.h.u(.8,1.1),k)],(),c)
        for pl,u,z in s.spots(cracks,.16,.45): g=1 if s.h.u(0,1)<.5 else -1; s.h.worn(pl,s.tree,(),[[(u,z+.4,.003),(u+.10*g,z+.18,.011),(u+.02*g,z,.013),(u+.13*g,z-.22,.010),(u+.08*g,z-.40,.002)]],c)
    def stone(s,pl,u,z,a,b,c,out=.035,k=6): # a rounded stone, half in the wall
        r=s.h.r; at=s.h.onwall(pl,s.tree); P=[((1 if i in (0,1,5) else -1)*a*x,y*b) for i,(x,y) in enumerate(((1,-.62),(1,.55),(.72,1),(1,.60),(1,-.6),(.0,-1)))] if k==6 else [(a,-b),(a,b),(-a,b),(-a,-b)]
        P=[(x*r.uniform(.86,1.05),y*r.uniform(.86,1.05)) for x,y in P]; P.sort(key=lambda p:math.atan2(p[1],p[0])); n=len(P); e=min(.05,.35*b); f=lambda x,y:(x*(1-e/a),y*(1-e/b)); bm=bmesh.new(); R=[[bm.verts.new(at(u+x,z+y,-.01)) for x,y in P],[bm.verts.new(at(u+f(x,y)[0],z+f(x,y)[1],out)) for x,y in P]]
        bm.faces.new(R[1]); [bm.faces.new((R[0][i],R[0][(i+1)%n],R[1][(i+1)%n],R[1][i])) for i in range(n)]; s.h.add(bm,c,False)
    # ---- raised stones for the rubble walls
    def tone(s,k,name='wall'): c,kind=s.look.colour('wall:#ffffff',name); kind=CLAY if kind in (14,15) else kind; return (hx(rgb(c)*k),kind)
    def quoins(s,top=None,a=(.52,.34),high=.40,out=.03,colour=None,back=True):
        """corner stones round the outer corners of the wall body, long and short by turns"""
        P=s.body['v']; X=(P[:,0].min(),P[:,0].max()); Y=(P[:,1].min(),P[:,1].max()); top=top or s.E-.12; r=s.h.r
        for i,x in enumerate(X):
            for j,y in enumerate(Y):
                if j and not back: continue
                z=-.06; k=(i+j)%2; sx,sy=(1 if i else -1),(1 if j else -1)
                while z<top-.2:
                    t=min(top,z+high*r.uniform(.88,1.12)); lx,ly=(a[k%2]*r.uniform(.9,1.1),a[(k+1)%2]*r.uniform(.9,1.1)); x0,y0=x-sx*lx,y-sy*ly
                    pts=[(u,v,w) for u in (x0,x+sx*out) for v in (y0,y+sy*out) for w in (z+.012,t-.012)]
                    hid=lambda p,x0=x0,y0=y0:abs(p[0]-x0)<1e-6 or abs(p[1]-y0)<1e-6
                    c=colour or s.tone(r.uniform(1.0,1.09)); s.h.hull(pts,c,.035,1,True,hid); z=t; k+=1
    def rubble(s,n,a=(.20,.38),high=.36,z0=0.,z1=None,out=.03,colour=None,k=4):
        """n raised stones in courses, only on the bare wall"""
        r=s.h.r; L=s.planes; A=np.array([(q[2]-q[1])*min(q[3],z1 or 99) for q in L]); A=A/A.sum(); done=[]
        for _ in range(n*14):
            if len(done)>=n: break
            i=int(r.choice(len(L),p=A)); pl,u0,u1,t=L[i]; m=int((min(t,z1 or 99)-z0-.1)/high)
            if m<1: continue
            j=int(r.integers(m)); x=r.uniform(*a); y=high/2-.02; z=z0+.04+high*(j+.5); u=r.uniform(u0+x+.05,u1-x-.05)
            if any(q==i and c==j and abs(u-v)<x+w+.025 for q,c,v,w in done) or not s.free(pl,[(u+e*(x+.02),z+f*y) for e in (-1,-.4,.4,1) for f in (-1,1)]): continue
            done.append((i,j,u,x)); s.stone(pl,u,z,x,y,(lambda k_:(hx(rgb(colour[0])*k_),colour[1]) if colour else s.tone(k_))(r.uniform(.90,1.10)),out,k)
        return len(done)
    # ---- boards and blocks laid on a wall, where the old look had them in a picture
    def rects(s,O,U,N,names,reach=.2,e=.0):
        out=[]
        for o in s.old.solids:
            if o['name'] not in names: continue
            q=o['v']-O; n=q@N
            if n.max()<-.3 or n.min()>reach or n.max()>.6: continue
            u=q@U; out.append((u.min()-e,u.max()+e,o['v'][:,2].min()-e,o['v'][:,2].max()+e))
        return out
    def spans(s,a,b,z0,z1,R):
        """the parts of a..b that no rectangle of R covers between z0 and z1"""
        L=[(a,b)]
        for u0,u1,w0,w1 in R:
            if w1<=z0+.02 or w0>=z1-.02: continue
            L=[q for x,y in L for q in ((x,min(y,u0)),(max(x,u1),y)) if q[1]-q[0]>.06]
        return L
    def clad(s,o,way,w,colour,out=.028,without=('door','pane'),least=1.,only=None,own=False,odd=None):
        """o: solid whose upright sides get it. way: 'lying' boards, one over the other; 'standing' boards; 'blocks' in courses. w: width of a board; blocks (length, height)"""
        r=s.h.r; tn=lambda k:(hx(rgb(colour[0])*k),colour[1]); o={**o,'v':o['v']+s.shift[id(o)]} if id(o) in s.shift else o; v=o['v']; count=0
        for pl,u0,u1,top in planes_of(o,least):
            O,U,N=pl
            if only is not None and N@V(*only)<.9: continue
            on=[p for p in v if abs((p-O)@N)<.03]; lo=min(p[2] for p in on); R=[] if own else s.rects(O,U,N,without); tr=tree_of([o])
            P=sorted({(round(float((p-O)@U),3),round(float(p[2]),3)) for p in on if p[2]>lo+.05}); line={}
            for u,z in P: line[u]=max(z,line.get(u,-99))
            for e in (u0,u1): # the low tips of a gable count too, or its last boards stick up through the roof
                if not any(abs(e-x)<.03 for x in line): line[float(e)]=float(max(p[2] for p in on if abs((p-O)@U-e)<.03))
            X=sorted(line); high=lambda u:float(np.interp(u,X,[line[x] for x in X])) # upper edge of the wall
            at=lambda u,z,n:O+U*u+N*n+V(0,0,z)
            backed=lambda u,z:(lambda q:q[0] is not None and abs((V(*q[0])-O)@N)<.03)(tr.ray_cast(Vector(at(u,z,1.)),Vector(-N),2.))
            def skin(Q,c): # Q: quads and triangles, turned outwards from the middle of the part
                bm=bmesh.new(); m=np.mean([p for q in Q for p in q],0)-N*.05; [bm.faces.new([bm.verts.new(p) for p in q]) for q in Q]; bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=1e-4); bm.normal_update()
                bmesh.ops.reverse_faces(bm,faces=[f for f in bm.faces if (V(*f.calc_center_median())-m)@V(*f.normal)<0]); s.h.add(bm,c,True)
            if way=='lying':
                flat=min(line.values()); n=max(1,round((flat-lo)/w)); b=(flat-lo)/n
                for i in range(n):
                    z=lo+b*i
                    for a,e in s.spans(u0,u1,z,z+b,R):
                        A,B,C,D=at(a,z,out),at(e,z,out),at(e,z+b,.006),at(a,z+b,.006); skin([(A,B,C,D),(at(a,z,0),at(e,z,0),B,A),(at(a,z,0),A,D),(at(e,z,0),C,B)],tn(r.uniform(.93,1.06))); count+=1
            elif way=='standing':
                n=max(1,round((u1-u0)/w)); b=(u1-u0)/n; g=.010
                for i in range(n):
                    a,e=u0+b*i+g,u0+b*(i+1)-g; cuts=sorted((q[2],q[3]) for q in R if q[1]>a+.02 and q[0]<e-.02); z=lo; k=tn(r.uniform(.92,1.06)); t0,t1=high(a),high(e)
                    for c0,c1 in cuts+[(99,99)]:
                        x,y=min(c0,t0),min(c0,t1)
                        if min(x,y)-z>.05: T=[at(a,z,out),at(e,z,out),at(e,y,out),at(a,x,out)]; skin([tuple(T),(at(a,z,0),T[0],T[3],at(a,x,0)),(at(e,z,0),at(e,y,0),T[2],T[1]),(at(a,z,0),at(e,z,0),T[1],T[0])],k); count+=1
                        z=max(z,c1)
            else: # odd: colour of a few single blocks
                l,hh=w; n=max(1,round((min(line.values())-lo)/hh)); b=(min(line.values())-lo)/n
                for i in range(n):
                    for a,e in s.spans(u0,u1,lo+b*i,lo+b*(i+1),R):
                        m=max(1,round((e-a)/l+(.5 if i%2 and e-a>l else 0))); cut=[a]+[a+(e-a)*(j+(r.uniform(-.14,.14)) -(.25 if i%2 else 0))/m for j in range(1,m)]+[e]
                        for x,y in zip(cut,cut[1:]):
                            z0,z1=lo+b*i+.012,lo+b*(i+1)-.012; x0,x1=x+.012,y-.012
                            if x1-x0<.08 or not (backed(x0+.03,(z0+z1)/2) and backed(x1-.03,(z0+z1)/2)): continue
                            f=.05; t=out*r.uniform(.85,1.2); F=[at(x0+f,z0+f,t),at(x1-f,z0+f,t),at(x1-f,z1-f,t),at(x0+f,z1-f,t)]; G=[at(x0,z0,.002),at(x1,z0,.002),at(x1,z1,.002),at(x0,z1,.002)]
                            skin([tuple(F)]+[(G[j],G[(j+1)%4],F[(j+1)%4],F[j]) for j in range(4)],odd if odd and r.uniform()<.025 else tn(r.uniform(.90,1.10))); count+=1
        return count
def split_arch(h,o,tones,gap=.014):
    """an arch of the old look, one body with painted joints, becomes its 20 stones"""
    h.solids=[s for s in h.solids if s is not o]; n=len(o['v'])//2
    for i,f in enumerate(o['f'][:20]):
        P=o['v'][f]; m=P.mean(0); Q=[p+(m-p)*min(.25,gap/max(np.linalg.norm(p-m),.01)) for p in P]; B=[V(p[0],o['v'][g+n][1],p[2]) for p,g in zip(Q,f)]; c=len(f)
        s=h.solid(Q+B,[tuple(range(c)),tuple(range(c,2*c))[::-1]]+[((j+1)%c,j,c+j,c+(j+1)%c) for j in range(c)],tones[(i*3+i//10)%len(tones)]); h._volume(s); s['name']='arch stone'
def ribs(o,n=4,high=.09,least=2.5):
    """a far roof keeps the rows of its tiles: every large sloping face folded along the slope"""
    F=[];C=[];v=list(o['v'])
    for f,c in zip(o['f'],o['c']):
        p=o['v'][f]
        if len(f)==4 and c.startswith('roof'):
            m=np.cross(p[1]-p[0],p[2]-p[0]); a=np.linalg.norm(m); m=m/a
            if a>least and m[2]>.3:
                k=int(np.argmin([abs(p[i][2]-p[(i+1)%4][2])-(p[i][2]+p[(i+1)%4][2])*.01 for i in range(4)])); A,B,D,E=(p[(k+i)%4] for i in range(4)); ids=[]
                for i in range(2*n+1):
                    t=i/(2*n); q=m*high*(i%2); ids.append((len(v),len(v)+1)); v+=[A*(1-t)+B*t+q,E*(1-t)+D*t+q]
                for (a0,b0),(a1,b1) in zip(ids,ids[1:]): F.append([a0,a1,b1,b0]); C.append(c)
                continue
        F.append(f); C.append(c)
    o['v']=np.array(v); o['f']=F; o['c']=C
def export(HERE,BUILD,argv):
    """BUILD: {name: function -> (near Soft, far Soft, origin)}"""
    for name in [a for a in argv if a[0]!='-'] or list(BUILD):
        bpy.ops.wm.read_factory_settings(use_empty=True); h,f,O=BUILD[name](); O=V(*O)
        for q in (h,f): q.v=[p-O for p in q.v]
        a=h.mesh(name); b=f.mesh('far_'+name,40)
        for n,p,yaw in h.marks: e=bpy.data.objects.new(n,None); e.location=p-O; e.rotation_euler=(0,0,yaw); bpy.context.scene.collection.objects.link(e)
        co=np.array([v.co for v in a.data.vertices]); print('%s: near %d, far %d triangles, %d marks, size'%(name,len(a.data.polygons),len(b.data.polygons),len(h.marks)),co.min(0).round(2),co.max(0).round(2))
        if '-x' in argv: bpy.ops.export_scene.gltf(filepath=os.path.join(HERE,name+'.glb'),export_format='GLB',export_yup=True,export_apply=True,export_vertex_color='ACTIVE',export_normals=True)
