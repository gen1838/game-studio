import bpy
def sr(h):
    h=h.lstrip('#'); return tuple((x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4) for x in [int(h[i:i+2],16)/255 for i in (0,2,4)])+(1,)
class G:
    def __init__(s,name):
        s.mat=bpy.data.materials.new(name); s.mat.use_nodes=True; s.t=s.mat.node_tree; s.t.nodes.clear(); s.out=s.n('OutputMaterial')
        a=s.n('Attribute'); a.attribute_name='lc'; s.lc=a.outputs['Vector']; d=s.n('Attribute'); d.attribute_name='dat'; x=s.n('SeparateXYZ'); s.l(d.outputs['Vector'],x.inputs[0]); s.rnd,s.y,s.z=x.outputs
        g=s.n('NewGeometry'); s.pos=g.outputs['Position']; s.nor=g.outputs['Normal']
    def n(s,t): return s.t.nodes.new('ShaderNode'+t)
    def l(s,a,b): s.t.links.new(a,b)
    def put(s,inp,v):
        if hasattr(v,'is_output'): s.l(v,inp)
        elif isinstance(v,str): inp.default_value=sr(v)
        elif v is not None: inp.default_value=v
    def m(s,op,a,b=None,c=None,cl=False):
        n=s.n('Math'); n.operation=op; n.use_clamp=cl
        for i,v in enumerate((a,b,c)): s.put(n.inputs[i],v)
        return n.outputs[0]
    def add(s,a,b): return s.m('ADD',a,b)
    def mul(s,a,b): return s.m('MULTIPLY',a,b)
    def ss(s,x,lo,hi,a=0.,b=1.):
        n=s.n('MapRange'); n.interpolation_type='SMOOTHSTEP'; 
        for k,v in zip(('Value','From Min','From Max','To Min','To Max'),(x,lo,hi,a,b)): s.put(n.inputs[k],v)
        return n.outputs[0]
    def vm(s,op,a,b=None,sc=None):
        n=s.n('VectorMath'); n.operation=op; s.put(n.inputs[0],a)
        if b is not None: s.put(n.inputs[1],b)
        if sc is not None: s.put(n.inputs['Scale'],sc)
        return n.outputs['Value'] if op in('DOT_PRODUCT','LENGTH') else n.outputs[0]
    def noise(s,v,sc,d=3,r=.55,dist=0,col=False):
        n=s.n('TexNoise'); s.l(v,n.inputs['Vector']); n.inputs['Scale'].default_value=sc; n.inputs['Detail'].default_value=d; n.inputs['Roughness'].default_value=r; n.inputs['Distortion'].default_value=dist; return n.outputs['Color' if col else 0]
    def vor(s,v,sc,feat='F1'):
        n=s.n('TexVoronoi'); n.feature=feat; s.l(v,n.inputs['Vector']); n.inputs['Scale'].default_value=sc; return n
    def mix(s,f,a,b,bl='MIX'):
        n=s.n('Mix'); n.data_type='RGBA'; n.blend_type=bl; s.put(n.inputs[0],f); s.put(n.inputs[6],a); s.put(n.inputs[7],b); return n.outputs[2]
    def hsv(s,c,h=.5,sa=1.,v=1.):
        n=s.n('HueSaturation'); s.put(n.inputs['Hue'],h); s.put(n.inputs['Saturation'],sa); s.put(n.inputs['Value'],v); s.put(n.inputs['Color'],c); return n.outputs[0]
    def sep(s,v): n=s.n('SeparateXYZ'); s.l(v,n.inputs[0]); return n.outputs
    def off(s,k=37.): # per piece texture offset
        n=s.n('CombineXYZ'); a=s.mul(s.rnd,k); s.l(a,n.inputs[0]); s.l(a,n.inputs[1]); s.l(a,n.inputs[2]); return s.vm('ADD',s.lc,n.outputs[0])
    def ao(s,d=.3,n_=4): n=s.n('AmbientOcclusion'); n.samples=n_; n.inputs['Distance'].default_value=d; return n.outputs['AO']
    def bump(s,h,st,d,nrm=None):
        n=s.n('Bump'); s.l(h,n.inputs['Height']); n.inputs['Strength'].default_value=st; n.inputs['Distance'].default_value=d
        if nrm is not None: s.l(nrm,n.inputs['Normal'])
        return n.outputs[0]
    def fin(s,c,ro=.8,nrm=None,metal=0.,spec=.35,tr=0.,sheen=0.):
        b=s.n('BsdfPrincipled'); s.put(b.inputs['Base Color'],c); s.put(b.inputs['Roughness'],ro); s.put(b.inputs['Metallic'],metal); s.put(b.inputs['Specular IOR Level'],spec)
        if nrm is not None: s.l(nrm,b.inputs['Normal'])
        o=b.outputs[0]
        if tr:
            t=s.n('BsdfTranslucent'); s.put(t.inputs[0],c); x=s.n('MixShader'); x.inputs[0].default_value=tr; s.l(o,x.inputs[1]); s.l(t.outputs[0],x.inputs[2]); o=x.outputs[0]
        s.l(o,s.out.inputs[0]); return s.mat
    # paint: overlapping brush dabs. returns (value -.5...5, hue rnd, normal)
    def paint(s,v,size=.05,stretch=2.6,axis=0,nk=.35,warp=.35):
        w=s.vm('SCALE',s.vm('SUBTRACT',s.noise(v,1/(size*7),2,.5,0,True),(.5,.5,.5)),None,size*7*warp); v2=s.vm('ADD',v,w)
        res=[]
        for i,(rot,k) in enumerate(((.45,1.),(-.7,.62))):
            mp=s.n('Mapping'); mp.vector_type='TEXTURE'; s.l(v2,mp.inputs[0]); mp.inputs['Rotation'].default_value=(0,0,rot+(0 if axis==0 else 1.57)) if stretch<5 else (0,0,0 if axis==0 else 1.57); sc=size*k; mp.inputs['Scale'].default_value=(sc*stretch,sc,sc*1.5)
            vo=s.vor(mp.outputs[0],1.0); c=s.sep(vo.outputs['Color']); mp2=s.n('Mapping'); mp2.vector_type='TEXTURE'; s.l(s.vm('ADD',v2,vo.outputs['Color']),mp2.inputs[0]); mp2.inputs['Rotation'].default_value=mp.inputs['Rotation'].default_value; mp2.inputs['Scale'].default_value=(sc*stretch*1.3,sc*.16,sc*.16)
            br=s.noise(mp2.outputs[0],1.,2,.6); res.append((c,vo.outputs['Color'],br))
        sel=s.ss(res[1][0][2],.45,.55); vn_=s.n('Mix'); vn_.data_type='VECTOR'; s.l(sel,vn_.inputs[0]); s.l(res[0][1],vn_.inputs[4]); s.l(res[1][1],vn_.inputs[5]); col=vn_.outputs[1]; c=s.sep(col)
        b=s.add(s.mul(res[0][2],.5),s.mul(res[1][2],.5)); val=s.add(s.m('SUBTRACT',c[0],.5),s.mul(s.m('SUBTRACT',b,.5),1.6))
        nn=s.vm('NORMALIZE',s.vm('ADD',s.nor,s.vm('SCALE',s.vm('SUBTRACT',col,(.5,.5,.5)),None,nk))); nn=s.bump(b,.35,size*.25,nn)
        return val,c[1],nn
def V(g,c,val,k): # multiply value by 1+k*val
    return g.hsv(c,.5,1.,g.add(1.,g.mul(val,k)))
def make(LK):
    M={}
    P=dict(lime=('#F3E6CC','#D9C8A4','#D8CDB8'),stone=('#A9987F','#857A66','#8C867A'),stone2=('#8C8076','#6A675F','#6F6B63'),wood=('#8A4F2A','#6E4526','#5A3A24'),wood2=('#B0713F','#8E6238','#7C6A58'),blue=('#2F78B4','#315A76','#33587A'),
        straw=('#D99F3C','#B8924E','#A88C5C'),straw2=('#EBBE5A','#D2AE62','#C2A874'),straw3=('#A9793A','#7C6238','#6E6350'),brass=('#E0A53A','#B98A3C','#A98242'),rope=('#B07A42','#87653E','#80694A'),grass=('#7FA63C','#6E7A3A','#5F6E36'),grass2=('#B2C652','#A39A4C','#8D8C52'),grass3=('#4E7C35','#435434','#3C4A28'),
        rock=('#B09A82','#9A8A72','#8E877B'),rock2=('#8C7A74','#6F7068','#6C675E'),pave=('#C3B196','#988B72','#97907F'),iron=('#4A4546','#3A3936','#3B3632'))
    c=lambda k:P[k]['ABC'.index(LK)]
    A,Bp,C=LK=='A',LK=='B',LK=='C'
    def stoneish(g,base1,base2,vec,lime=None,size=.05):
        big=g.noise(g.pos,.9,3); col=g.mix(g.ss(g.add(g.mul(g.rnd,.75),g.mul(big,.35)),.15,.95),base1,base2)
        col=g.hsv(col,g.add(.487,g.mul(g.m('FRACT',g.mul(g.rnd,7.3)),.026)),1.,g.add(.80,g.mul(g.m('FRACT',g.mul(g.rnd,13.7)),.36))); return col
    def surface(g,col,vec,mask,limec,edge,kind):
        gz0=1. if kind!='p' else .30
        """shared stone+lime finish. mask = lime cover 0..1"""
        N=None
        if A:
            f=g.noise(vec,3.2,3,.5); fi=g.noise(vec,26,2,.5); col=V(g,col,g.m('SUBTRACT',f,.5),.45); col=g.mix(g.mul(edge,.35),col,'#EAD8B8','SOFT_LIGHT'); 
            lc=g.mix(g.ss(g.noise(g.pos,.8,3),.35,.7),limec,'#E9CFA6'); lc=g.mix(g.ss(g.sep(g.pos)[2],1.2,-.1,0,.55),lc,'#C9A97E'); col=g.mix(mask,col,lc)
            ao=g.ao(.22); col=g.mix(g.ss(ao,.25,.9,.75,0),col,g.mix(.5,col,'#8A5A46','MULTIPLY')); N=g.bump(g.add(g.mul(f,1.),g.mul(fi,.35)),.35,.02); return g.fin(col,.78,N,spec=.25)
        if Bp:
            val,h,N=g.paint(vec,.105,3.0,nk=.5); m2=g.ss(g.add(mask,g.mul(val,.55)),.38,.62); col=V(g,col,val,.75); col=g.mix(g.ss(g.add(edge,g.mul(val,.8)),.45,.9,0,.6),col,'#C7B48C')
            lc=g.mix(g.ss(g.add(g.noise(g.pos,.9,3),g.mul(val,.25)),.38,.66),limec,'#B79F78'); lc=g.mix(g.ss(h,.74,.82,0,.55),lc,'#93A79C'); lc=g.mix(g.ss(g.add(g.sep(g.pos)[2],g.mul(val,.8)),1.3,.0,0,.7),lc,'#8C7B58'); lc=g.mix(g.ss(h,.24,.16,0,.40),lc,'#C9A46A'); lc=V(g,lc,val,.62); col=g.mix(m2,col,lc)
            ao=g.ao(.25); col=g.mix(g.ss(g.add(ao,g.mul(val,.2)),.2,.85,.9,0),col,g.mix(.75,col,'#4B5A5C','MULTIPLY')); return g.fin(col,.9,N,spec=.12)
        fz=g.noise(vec,55,4,.65); f=g.noise(vec,9,5,.65); mm=g.ss(g.add(mask,g.add(g.mul(g.m('SUBTRACT',f,.5),1.5),g.mul(g.m('SUBTRACT',fz,.5),.5))),.35,.55)
        col=V(g,col,g.m('SUBTRACT',f,.5),1.1); col=V(g,col,g.m('SUBTRACT',fz,.5),.7); lich=g.ss(g.add(g.vor(vec,16).outputs['Distance'],g.mul(g.noise(vec,5,3),.8)),.52,.42); col=g.mix(g.mul(lich,.35),col,'#B9B7A0')
        z=g.sep(g.pos)[2]; lc=g.mix(g.ss(f,.3,.75),limec,'#BFB29A'); st=g.n('Mapping'); g.l(g.pos,st.inputs[0]); st.inputs['Scale'].default_value=(5,5,.45); str_=g.noise(st.outputs[0],1.5,5,.6); lc=g.mix(g.ss(str_,.48,.70,0,.75),lc,'#8A8069'); lc=g.mix(g.ss(g.noise(g.pos,1.1,6,.7),.50,.66,0,.55),lc,'#A3957A'); pk=g.noise(vec,24,5,.7); lc=g.mix(g.ss(pk,.60,.68,0,.7),lc,'#857B68'); ck=g.ss(g.vor(g.vm('ADD',vec,g.vm('SCALE',g.noise(vec,3,4,.6,0,True),None,.35)),2.1,'DISTANCE_TO_EDGE').outputs[0],.012,.0); lc=g.mix(g.mul(ck,.55),lc,'#6A6150'); lc=g.mix(g.ss(g.add(z,g.mul(f,1.4)),1.9,.5,0,.7),lc,'#7F7660'); col=g.mix(mm,col,lc)
        nz=g.sep(g.nor)[2]; mo=g.mul(g.ss(g.add(g.mul(nz,.55),g.add(g.mul(g.noise(g.pos,2.2,4),1.),g.mul(z,-.10))),.78,.98),g.ss(z,4.6,2.0)); mog=g.ss(g.add(z,g.mul(f,1.2)),1.15,.45,0,.75); mo=g.m('MAXIMUM',mo,g.mul(mog,g.ss(f,.42,.6))); mo=g.mul(g.mul(mo,g.ss(g.noise(g.pos,7,5,.7),.42,.58)),.85*gz0); col=g.mix(mo,col,g.mix(fz,'#3E4A22','#7A7E3E'))
        ao=g.ao(.18); col=g.mix(g.ss(ao,.2,.85,.7,0),col,g.mix(.6,col,'#4A443A','MULTIPLY')); N=g.bump(g.add(g.mul(f,1.),g.add(g.mul(fz,.4),g.mul(mm,.25))),.75,.022); return g.fin(col,.88,N,spec=.3)
    g=G('wall'); M['wall']=surface(g,stoneish(g,c('stone'),c('stone2'),g.lc),g.lc,g.ss(g.z,.30,.62) if A else g.z,c('lime'),0.,'w')
    g=G('stone'); v=g.off(); M['stone']=surface(g,stoneish(g,c('stone'),c('stone2'),v),v,g.ss(g.add(g.mul(g.z,.9),g.mul(g.noise(v,4,3),.5)),.5,.72) ,c('lime'),g.y,'s')
    g=G('paving'); v=g.off(); M['paving']=surface(g,stoneish(g,c('pave'),c('stone2') if not A else '#A89478',v),v,0.,c('lime'),g.y,'p')
    # rock with beds
    g=G('rock'); mp=g.n('Mapping'); g.l(g.pos,mp.inputs[0]); mp.inputs['Scale'].default_value=(.25,.25,2.2); bd=g.noise(mp.outputs[0],1.6,4,.55,.6); col=g.mix(g.ss(bd,.36,.62),c('rock'),c('rock2')); col=g.hsv(col,.5,1.,g.add(.84,g.mul(g.rnd,.32)))
    nz=g.sep(g.nor)[2]; zz=g.sep(g.pos)[2]
    if A: f=g.noise(g.pos,1.8,4); col=V(g,col,g.m('SUBTRACT',f,.5),.6); col=g.mix(g.mul(g.y,.30),col,'#E8CBA0'); col=g.mix(g.ss(nz,.45,.8,0,.55),col,'#C9AE86'); col=g.mix(g.ss(g.ao(.6),.2,.9,.8,0),col,g.mix(.7,col,'#7A4F52','MULTIPLY')); M['rock']=g.fin(col,.82,g.bump(g.add(f,g.mul(g.noise(g.pos,14,2),.25)),.35,.05),spec=.2)
    elif Bp: val,h,N=g.paint(g.pos,.11,3.2,nk=.22); col=V(g,col,val,.42); col=g.mix(g.ss(g.add(g.y,g.mul(val,.5)),.45,.9,0,.6),col,'#C2AC84'); col=g.mix(g.ss(g.add(nz,g.mul(val,.25)),.40,.85,0,.6),col,'#97895A'); col=g.mix(g.ss(h,.70,.9,0,.16),col,'#6F8580'); col=g.mix(g.ss(g.ao(.7),.2,.9,.9,0),col,g.mix(.8,col,'#3F4E54','MULTIPLY')); M['rock']=g.fin(col,.92,N,spec=.1)
    else:
        f=g.noise(g.pos,4.5,7,.68); fz=g.noise(g.pos,30,4,.65); cr=g.vor(g.vm('ADD',g.pos,g.vm('SCALE',g.noise(g.pos,2,3,.5,0,True),None,.5)),1.6,'DISTANCE_TO_EDGE').outputs[0]; ck=g.ss(cr,.0,.035); col=V(g,col,g.m('SUBTRACT',f,.5),1.5); col=V(g,col,g.m('SUBTRACT',fz,.5),.7); col=g.mix(ck,g.mix(.75,col,'#2A2620'),col)
        li=g.ss(g.noise(g.pos,3.1,5,.7),.56,.64,0,.45); col=g.mix(li,col,'#A8A68F'); mo=g.mul(g.ss(g.add(g.add(g.mul(nz,.6),f),g.mul(zz,.12)),.80,1.02,0,.85),g.ss(fz,.32,.55,.35,1.)); col=g.mix(mo,col,g.mix(fz,'#3A4520','#767A3A')); col=g.mix(g.ss(g.ao(.5),.15,.85,.8,0),col,g.mix(.6,col,'#3E3A34','MULTIPLY')); M['rock']=g.fin(col,.9,g.bump(g.add(f,g.add(g.mul(fz,.3),g.mul(ck,.3))),.9,.07),spec=.3)
    def woody(name,a,b,paint=None,wear=.5,rough=.75):
        g=G(name); v=g.off(); mp=g.n('Mapping'); g.l(v,mp.inputs[0]); mp.inputs['Scale'].default_value=(1.2,14,14) if not A else (.9,7,7); gr=g.noise(mp.outputs[0],1.6,4,.6,.8); col=g.mix(g.ss(gr,.3,.7),a,b); col=g.hsv(col,.5,1.,g.add(.78,g.mul(g.rnd,.42)))
        if A:
            if paint: pc=g.hsv(paint,g.add(.488,g.mul(g.rnd,.024)),1.,g.add(.84,g.mul(g.rnd,.34))); pc=V(g,pc,g.m('SUBTRACT',gr,.5),.35); w=g.ss(g.add(g.mul(g.y,.6),g.mul(g.noise(v,6,3),.8)),.80,.95,0,.75); col=g.mix(w,pc,g.mix(.4,col,'#D9B27A'))
            else: col=g.mix(g.mul(g.y,.4),col,'#D79A5E')
            col=g.mix(g.ss(g.ao(.15),.2,.9,.7,0),col,g.mix(.7,col,'#5A3230','MULTIPLY')); return g.fin(col,.55 if paint else .65,g.bump(gr,.3,.02),spec=.35)
        if Bp:
            val,h,N=g.paint(v,.030,6.,nk=.28); col=V(g,col,val,.8)
            if paint: pc=g.hsv(paint,g.add(.47,g.mul(h,.06)),1.,g.add(.72,g.mul(g.rnd,.45))); pc=V(g,pc,val,.8); w=g.ss(g.add(g.add(g.mul(g.y,.5),g.mul(g.noise(v,6,3),.8)),g.mul(val,.35)),.70,.86,0,.9); col=g.mix(w,pc,g.mix(.4,col,'#A88E62'))
            else: col=g.mix(g.ss(g.add(g.y,g.mul(val,.9)),.5,1.,0,.6),col,'#B08A58')
            col=g.mix(g.ss(g.ao(.18),.2,.9,.8,0),col,g.mix(.8,col,'#3B474C','MULTIPLY')); return g.fin(col,.85,N,spec=.15)
        fz=g.noise(v,60,3,.6); sil=g.ss(g.noise(g.pos,1.7,3),.35,.65,.15,.75); col=g.mix(sil,col,g.mix(gr,'#6B645A','#A29A8C')); mp3=g.n('Mapping'); g.l(v,mp3.inputs[0]); mp3.inputs['Scale'].default_value=(2,60,60); fg=g.noise(mp3.outputs[0],1.5,3,.6); col=V(g,col,g.m('SUBTRACT',fg,.5),1.2)
        if paint: pc=g.hsv(paint,.5,g.add(.75,g.mul(g.rnd,.25)),g.add(.75,g.mul(g.rnd,.4))); pc=g.mix(g.ss(g.noise(g.pos,3,3),.4,.7,0,.35),pc,'#8FA0A6'); pc=V(g,pc,g.m('SUBTRACT',fg,.5),.6); w=g.ss(g.add(g.add(g.mul(g.y,.35),g.mul(g.noise(mp.outputs[0],1.2,5,.7),.8)),g.mul(fg,.35)),.70,.80); col=g.mix(w,pc,col); col=g.mix(g.ss(g.add(g.sep(g.lc)[0],g.mul(gr,.5)),.2,-1.1,0,.4),col,'#5E5A4C')
        col=g.mix(g.ss(g.ao(.15),.2,.85,.75,0),col,g.mix(.7,col,'#3A332B','MULTIPLY')); return g.fin(col,g.ss(fg,.2,.8,.6,.9),g.bump(g.add(fg,g.mul(gr,.6)),.6,.008),spec=.3)
    M['wood']=woody('wood',c('wood'),c('wood2')); M['plank']=woody('plank',c('wood2'),{'A':'#C98E55','B':'#A07A4A','C':'#8E7C66'}[LK]); M['shingle']=woody('shingle',{'A':'#8A6A58','B':'#5E584C','C':'#6A6156'}[LK],{'A':'#A98468','B':'#7C7460','C':'#8C8374'}[LK]); M['log']=woody('log',{'A':'#9A6A48','B':'#7E6548','C':'#75604A'}[LK],{'A':'#C29468','B':'#9E8460','C':'#94806A'}[LK])
    M['blue']=woody('blue',c('wood2'),c('wood'),c('blue')); M['hive']=woody('hive',c('wood2'),c('wood'),{'A':'#3F8FCB','B':'#3F7191','C':'#41698C'}[LK]); M['hiveroof']=woody('hiveroof',c('wood2'),c('wood'),{'A':'#F0E2C4','B':'#CDBE9C','C':'#B9B4A6'}[LK]); M['white']=woody('white',c('wood2'),c('wood'),{'A':'#F5EAD2','B':'#D6C8A6','C':'#D2CCBE'}[LK])
    # straw: rnd per bundle, y along the bundle, z weathering tone
    def straw(name,base=False):
        g=G(name); t=g.ss(g.add(g.z,g.mul(g.m('SUBTRACT',g.rnd,.5),{'A':.7,'B':1.3,'C':1.4}[LK])),-1.,1.); col=g.mix(g.ss(t,0,.5),c('straw3'),c('straw')); col=g.mix(g.ss(t,.45,1.),col,c('straw2'))
        if base: col=g.mix(.55,col,c('straw3'),'MULTIPLY'); return g.fin(col,.95,spec=.1)
        col=g.mix(g.ss(g.y,.0,.6,.55,0),col,g.mix(.8,col,{'A':'#8A5A34','B':'#5A5238','C':'#4E4536'}[LK],'MULTIPLY'))
        if A: mp=g.n('Mapping'); g.l(g.lc,mp.inputs[0]); mp.inputs['Scale'].default_value=(1.2,30,1); f=g.noise(mp.outputs[0],1.5,3,.6); col=V(g,col,g.m('SUBTRACT',f,.5),.7); col=g.mix(g.ss(g.y,.7,1.,0,.22),col,'#FFE3A0'); return g.fin(col,.72,g.bump(f,.7,.03),spec=.25)
        if Bp: mp=g.n('Mapping'); g.l(g.lc,mp.inputs[0]); mp.inputs['Scale'].default_value=(2,90,1); f=g.noise(mp.outputs[0],1.5,2,.6); col=V(g,col,g.m('SUBTRACT',f,.5),1.0); col=g.mix(g.ss(g.rnd,.86,.9,0,.45),col,'#6F7F72'); rn=g.vor(g.pos,5.5).outputs['Color']; rs=g.sep(rn); col=g.hsv(col,g.add(.490,g.mul(rs[1],.020)),g.add(.90,g.mul(rs[2],.20)),g.add(.70,g.mul(rs[0],.50))); nn=g.vm('NORMALIZE',g.vm('ADD',g.nor,g.vm('SCALE',g.vm('SUBTRACT',rn,(.5,.5,.5)),None,.45))); return g.fin(col,.9,nn,spec=.1)
        st=g.n('Mapping'); g.l(g.pos,st.inputs[0]); st.inputs['Scale'].default_value=(3.,.5,.5); sk=g.noise(st.outputs[0],1.6,5,.65); col=g.mix(g.ss(sk,.46,.66,0,.65),col,'#6B6252'); nz=g.noise(g.pos,1.3,5,.68); mo=g.ss(g.add(nz,g.mul(g.sep(g.pos)[2],.012)),.62,.76,0,.75); col=g.mix(mo,col,g.mix(g.rnd,'#4C5228','#7F7F45')); return g.fin(col,.75,spec=.3,tr=.12)
    M['thatch']=straw('thatch'); M['thatchbase']=straw('thatchbase',True)
    g=G('rope'); col=g.mix(g.ss(g.y,.25,.95),c('rope'),g.mix(.85,c('rope'),'#5A3E28','MULTIPLY')); f=g.noise(g.lc,40 if not A else 14,3); col=V(g,col,g.m('SUBTRACT',f,.5),.7); M['rope']=g.fin(col,.9,g.bump(f,.4,.006),spec=.15)
    g=G('iron'); f=g.noise(g.off(),14,4,.6); col=g.mix(g.ss(f,.45,.7,0,.6 if C else .35),c('iron'),'#7A4A2E'); M['iron']=g.fin(col,g.ss(f,.3,.7,.4,.75),g.bump(f,.4,.01),metal=.55)
    g=G('brass'); f=g.noise(g.lc,9,4,.6); col=g.mix(g.ss(f,.4,.75,0,{'A':.25,'B':.5,'C':.55}[LK]),c('brass'),{'A':'#B5702A','B':'#6F6A45','C':'#5F5A3C'}[LK]); 
    if Bp: val,h,N=g.paint(g.lc,.03,3,nk=.35); col=V(g,col,val,.6); M['brass']=g.fin(col,.5,N,metal=.6)
    else: M['brass']=g.fin(col,.34 if A else g.ss(f,.3,.7,.28,.55),g.bump(f,.15,.01),metal=.85 if A else 1.)
    g=G('glass'); f=g.noise(g.pos,3,2); M['glass']=g.fin(g.mix(f,'#24323A','#3E4B50') if not A else g.mix(f,'#33505C','#5C7680'),.12 if not Bp else .4,g.bump(f,.1,.05),spec=.6)
    g=G('dark'); M['dark']=g.fin('#2A1F18' if A else '#1C1712',.95,spec=.05)
    g=G('clay'); f=g.noise(g.lc,10,4); M['clay']=g.fin(g.mix(f,'#B5623A' if A else '#93583A','#D08A5C' if A else '#B07A56'),.8,g.bump(f,.3,.01))
    g=G('ground'); f=g.noise(g.pos,2.2,5,.6); f2=g.noise(g.pos,18,3); col=g.mix(f,c('grass3'),c('grass')); col=g.mix(g.ss(g.add(f2,g.mul(f,.5)),.72,.9,0,.6),col,'#7C6240' if not A else '#A98A54'); col=g.mix(g.ss(g.add(g.z,g.mul(g.m('SUBTRACT',f2,.5),1.)),.25,.65,0,.9),col,{'A':'#A08256','B':'#7D6848','C':'#6A5B45'}[LK])
    if Bp: val,h,N=g.paint(g.pos,.10,2.4); col=V(g,col,val,.7); M['ground']=g.fin(col,.95,N,spec=.1)
    else: col=g.mix(g.ss(f,.5,.8,0,.5),col,'#5C4A32') if C else col; M['ground']=g.fin(col,.95,g.bump(g.add(f,f2),.6,.05),spec=.1)
    g=G('grass'); t=g.ss(g.add(g.z,g.mul(g.m('SUBTRACT',g.rnd,.5),1.)),-.9,.9); col=g.mix(g.ss(t,0,.55),c('grass3'),c('grass')); col=g.mix(g.ss(t,.5,1.),col,c('grass2')); col=g.mix(g.ss(g.y,.0,.7,.6,0),col,g.mix(.8,col,'#4A5A30','MULTIPLY')); col=g.mix(g.ss(g.y,.6,1.,0,.4),col,c('grass2')); 
    if C: col=g.mix(g.ss(g.rnd,.80,.88,0,.7),col,'#A3946A')
    if Bp: col=g.mix(g.ss(g.rnd,.84,.88,0,.6),col,'#B08E4E'); col=g.mix(g.ss(g.rnd,.12,.08,0,.5),col,'#3F6460')
    M['grass']=g.fin(col,.7,spec=.2,tr=.25)
    g=G('leaf'); M['leaf']=g.fin(g.mix(g.rnd,'#5E7A44' if A else '#59683F','#8FA35E' if A else '#7F8558'),.7,tr=.2,spec=.2)
    g=G('flower'); M['flower']=g.fin(g.mix(g.rnd,{'A':'#7A55B8','B':'#6A5488','C':'#5F4F85'}[LK],{'A':'#B48BE0','B':'#9A84AE','C':'#9184AE'}[LK]),.7,tr=.2,spec=.2)
    g=G('ivy'); t=g.ss(g.add(g.z,g.mul(g.rnd,.5)),-1.,1.3); col=g.mix(t,{'A':'#4C7A34','B':'#46552F','C':'#36451F'}[LK],{'A':'#86AE4A','B':'#8C8E4C','C':'#6F7C3C'}[LK]); M['ivy']=g.fin(col,.55,tr=.15,spec=.35)
    g=G('rose'); M['rose']=g.fin(g.mix(g.rnd,{'A':'#E8788A','B':'#B5665E','C':'#B46A6E'}[LK],{'A':'#F7B4A8','B':'#D49A82','C':'#D8A6A0'}[LK]),.7,tr=.2,spec=.2)
    g=G('petal'); M['petal']=g.fin({'A':'#FFF6E4','B':'#E2D6B8','C':'#E4E0D4'}[LK],.6,tr=.2)
    g=G('yolk'); M['yolk']=g.fin('#E8A92E' if A else '#C08F34',.6)
    for m in M.values(): m.use_backface_culling=False
    return M
