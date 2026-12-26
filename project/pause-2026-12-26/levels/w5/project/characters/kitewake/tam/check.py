"""Reads a .glb without Blender: names, triangles, size, open edges, colours, normals."""
import sys,json,struct,numpy as np
def load(p):
    b=open(p,'rb').read();n=struct.unpack('<I',b[12:16])[0];g=json.loads(b[20:20+n]);bn=b[28+n:]
    def acc(i):
        a=g['accessors'][i];v=g['bufferViews'][a['bufferView']];dt={5120:'i1',5121:'u1',5122:'<i2',5123:'<u2',5125:'<u4',5126:'<f4'}[a['componentType']];k={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']];o=v.get('byteOffset',0)+a.get('byteOffset',0);x=np.frombuffer(bn,dt,a['count']*k,o).reshape(a['count'],k).astype(float)
        return x/{'u1':255,'<u2':65535}[dt] if a.get('normalized') else x
    return g,acc
if __name__=='__main__':
    for p in sys.argv[1:]:
        g,acc=load(p);print('==',p);tot=0;lo=np.full(3,9.);hi=-lo
        print('materials',[(m['name'],'picture' if 'baseColorTexture' in m.get('pbrMetallicRoughness',{}) else m.get('pbrMetallicRoughness',{}).get('baseColorFactor','white')) for m in g['materials']],'skins',len(g.get('skins',[])),'bones',[len(s['joints']) for s in g.get('skins',[])],'actions',[a['name'] for a in g.get('animations',[])])
        for n in g['nodes']:
            if 'mesh' not in n:
                if n['name'].startswith('grip') : print('  empty',n['name'],np.round(n.get('translation',[0,0,0]),3))
                continue
            t=np.array(n.get('translation',[0,0,0]));P=[];F=[];o=0;cols=[];bad=0;al=set()
            for pr in g['meshes'][n['mesh']]['primitives']:
                a=pr['attributes'];v=acc(a['POSITION']);f=acc(pr['indices']).astype(int).reshape(-1,3);N=acc(a['NORMAL']);c=acc(a['COLOR_0']) if 'COLOR_0' in a else None
                if c is not None: cols.append(c);al|=set(np.round(c[:,3],2)) if c.shape[1]==4 else set()
                fn=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]);bad+=int(((fn*N[f].mean(1)).sum(1)<0).sum());P.append(v);F.append(f+o);o+=len(v)
            V=np.concatenate(P);F=np.concatenate(F);u,inv=np.unique(np.round(V,5),axis=0,return_inverse=True);inv=inv.ravel();T=inv[F];T=T[(T[:,0]!=T[:,1])&(T[:,1]!=T[:,2])&(T[:,0]!=T[:,2])];e=np.concatenate([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]);d={}
            for a,b in e: d[(a,b)]=d.get((a,b),0)+1
            op=sum(1 for (a,b),k in d.items() if d.get((b,a),0)!=k);vol=np.einsum('ij,ij->i',u[T[:,0]],np.cross(u[T[:,1]],u[T[:,2]])).sum()/6
            tot+=len(F);w=V+t;lo=np.minimum(lo,w.min(0));hi=np.maximum(hi,w.max(0));cc=np.concatenate(cols) if cols else None
            print('  %-10s tris %5d verts %5d origin %s open edges %d faces against normal %d volume %.4f colours %s alpha %s'%(n['name'],len(F),len(V),np.round(t,3),op,bad,vol,len(np.unique(np.round(cc[:,:3],4),axis=0)) if cc is not None else None,sorted(al)))
        print('  total',tot,'box (Godot axes) low',np.round(lo,3),'high',np.round(hi,3))
