# python-with-bpy build.py [-x] [name ...]   builds Halfloaf in the new look from the old models: granary (../loaf.py), row houses (../loaf_row.py), windmill and sails (../mill.py),
# bell tower (../tower.py: shape, sizes and marks unchanged). -x writes the glb files here.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); UP=os.path.dirname(HERE); sys.path[:0]=[HERE,UP]+[os.path.join(UP,'..',x) for x in ('harbour-house','harbour-house/new-look','shrug-house','sunday-house','ladle-house','goat-house')]
import bpy,copy; from turn import *; import plaster,loaf,loaf_row,mill,tower
OCHRE=('#e6bd82',CLAY); STONE_=('#cbb99c',5); OAK=('#94744f',4); DOOR=('#a07d5a',4)
OWN={'paint:#707c82':GLASS,'paint:#6b655f':GLASS,'paint:#7d7468':GLASS,'paint:#6b6a66':GLASS,'paint:#5f5e5a':('#6f706c',9),'paint:#6a6866':('#6f706c',9),'paint:#5b4535':('#7f644b',4),'paint:#7a6654':('#8b7360',5),'paint:#5a3a2c':('#8a5a46',CLAY),'paint:#96543c':('#a8694e',CLAY),
 'paint:#7a6048':DOOR,'paint:#94836e':('#b3a187',5),'paint:#b7a690':STONE_,'paint:#8f7f6c':STONE_,'paint:#bb9f7f':('#d6b488',CLAY),'paint:#5f5449':('#75604c',5),'paint:#4a382b':('#7a6048',4),'paint:#a08c74':('#c2a47c',CLAY),'paint:#b3a187':('#cdb185',CLAY),'paint:#b9a78c':STONE_,'paint:#6f7d4a':('#8f9a5c',6),'paint:#8a7a68':('#a08c74',5)}
STONES='sill arch,stone,step,quoin,skylight,pier,plinth,rim,base,capital'.replace('sill arch','arch stone').split(',')
LOOK=Look('#e6bd82','#d6805f','clay','clay',own=OWN,part={**{n:'stone' for n in STONES+['arch stone']},'ivy':'leaf','cloth':'cloth','ridge bed':'stone','strip':'metal'},foot='#cda16b',frame='wall:#ffffff@t',lint=None,
 tags={'wt':OAK,'wp':OCHRE,'wh':OCHRE,'wm':('#e4d0aa',CLAY),'wu':('#dfbb86',CLAY),'wr':('#94806a',5),'wc':('#a08562',4),'wf':('#d9bd92',CLAY),('quoin','f'):STONE_,('arch stone','f'):STONE_,('door','f'):DOOR,('cap','f'):('#a08562',4),
  ('pier','f'):STONE_,('plinth','f'):STONE_,('rim','f'):STONE_,('base','f'):STONE_,('capital','f'):STONE_,('floor','f'):('#a07d5a',4),('ivy','f'):('#87965a',6),('boards','f'):('#8d7055',4)})
LOOK.less=('quoin','arch stone','lintel','sill'); LOOK.round={'jamb':0,'timber':0,'quoin':0,'purlin':0,'rafter':0,'bars':0,'verge':0}
ROWS=copy.copy(LOOK); ROWS.round={**{k:v for k,v in LOOK.round.items() if k!='quoin'},'tile':.075,'ridge tile':.05}
# the small houses stand in rows of a hundred: a lighter, creamier wall than the granary's, so that the town stays one bright band from 300 m
CREAM=('#f0ddb8',CLAY); ROWS.wall=CREAM[0]; ROWS.foot='#dcc296'; ROWS.tags={**LOOK.tags,'wp':CREAM,'wh':CREAM,'wm':('#eedfc0',CLAY),'wu':('#ebd6ae',CLAY),'wf':('#e6d1a8',CLAY)}
ROWS.own={**LOOK.own,'paint:#bb9f7f':('#e4cfa8',CLAY),'paint:#a08c74':('#d6c19c',CLAY),'paint:#b3a187':('#dfcba6',CLAY)}; ROWS.round['quoin']=0
TOWER=copy.copy(LOOK); TOWER.round={'tile':0,'ridge tile':0,'ladder':0,'iron':0,'strip':0,'floor':.02,'pier':.07,'plinth':.08,'rim':.06,'base':0,'capital':0,'arch stone':.05,'eave bracket':0,'bracket':0,'beam':.04,'ivy':0,'boards':.05,'rail':.04}
# far models: the tiles' edges catch light in the near ones, so the plain far roof is lighter; the far tower's parts have no names, only colours
FROWS,FLOOK=copy.copy(ROWS),copy.copy(LOOK); FROWS.roof=FLOOK.roof='#f0a47e'; FLOOK.own={**LOOK.own,'paint:#c9b99e':STONE_,'paint:#c4b397':STONE_,'paint:#97785f':OAK,'paint:#bfae93':STONE_}
old_arch=plaster.whole_arch if hasattr(plaster,'whole_arch') else loaf.whole_arch
def whole_arch(h,*a,**k): o=old_arch(h,*a,**k); split_arch(h,o,['paint:#cbb798','paint:#bdaa8c','paint:#d3c1a4']); return o
loaf.whole_arch=whole_arch
def bare(t,n,high=.30): # the mill: bare stones in courses on the round wall, more of them low down, as in the drawing
    r=t.h.r; done=[]
    for _ in range(n*20):
        if len(done)>=n: break
        i=int(r.integers(mill.SEG)); j=int(r.uniform()**1.5*20); z=.18+high*(j+.5); pl=mill.plane(i*2*math.pi/mill.SEG,z); k=mill.rad(z)*math.tan(math.pi/mill.SEG); x=r.uniform(.18,.30); m=max(0,k-x-.03); u=r.uniform(-m,m)
        pl=(pl[0]*math.cos(math.pi/mill.SEG),*pl[1:]); y=high/2-.02
        if z>6.2 or any(q==i and abs(c-j)<1 for q,c in done) or not t.free(pl,[(u+e*(x+.03),z+g*(y+.02)) for e in (-1,-.4,.4,1) for g in (-1,1)]): continue
        done.append((i,j)); c=r.uniform(.88,1.06); t.stone(pl,u,z,x,y,(hx(rgb('#b9a688')*c),STONE_[1]),.035,4)
    print('bare stones on the mill',len(done))
SETS={**loaf.BUILD,**loaf_row.BUILD,**mill.BUILD,**tower.BUILD}
def make(name,i):
    near,farm,o=SETS[name]
    def f():
        old=near(); k=dict(seed=100+i)
        if name=='halfloaf_house': t=Turned(old,LOOK,cut=False,**k)
        elif name=='halfloaf_mill': t=Turned(old,LOOK,cut=False,E=6.72,**k)
        elif name=='halfloaf_sails': t=Turned(old,LOOK,cut=False,E=9.,amp=0,wallnames=(),**k)
        elif name=='halfloaf_belltower': t=Turned(old,TOWER,cut=False,E=18.,amp=0,**k)
        else: t=Turned(old,ROWS,**k)
        for q in old.solids:
            if q['name']=='door' and q['c'][0].endswith('@f'): t.clad(q,'standing',.21,DOOR,.014,least=.6,own=True,only=(0,-1,0))
        t.everything()
        if name=='halfloaf_house': t.rubble(40,colour=STONE_); t.wear(4)
        elif 'mill' in name: bare(t,44)
        elif 'sails' in name: pass
        elif name=='halfloaf_belltower': t.rubble(28,a=(.3,.5),high=.5,z1=4.2,colour=STONE_)
        else: t.rubble(18,colour=STONE_)
        print(name,'near parts',sorted(t.count.items(),key=lambda q:-q[1])[:9]); q=farm(); [ribs(s,5) for s in q.solids] if name!='halfloaf_belltower' else 0
        if name=='halfloaf_belltower': q.solids=[s for s in q.solids if s['c'][0]!='paint:#6f7d4a'] # two green boxes in the old look
        r=Turned(q,FROWS if name in loaf_row.BUILD else FLOOK,True,E=getattr(t,'E',6.),marks=False,wallnames=() if 'sails' in name else ('wall',),**k)
        if name=='halfloaf_belltower': # the near ivy's own ragged outline, flat
            d=tower.Tower(23); tower.ivy(d)
            for s in d.solids:
                if s['name']!='ivy' or not s['c'][0].startswith('worn'): continue
                v=s['v']; m=len(v)//2; g=[int(x) for x in range(m)]; out=v[m]-v[0]; P=[v[m+x] for x in g]; n=sum(np.cross(P[x],P[(x+1)%m]) for x in g); P=P if n@out>0 else P[::-1]; bm=bmesh.new(); bm.faces.new([bm.verts.new(p) for p in P]); bm.normal_update(); r.h.add(bm,('#87965a',6),False)
        return t.h,r.h,o
    return f
export(HERE,{n:make(n,i) for i,n in enumerate(SETS)},sys.argv[1:])
