import json,struct,numpy as np,sys
def load(f):
    b=open(f,'rb').read();n=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+n]);B=b[28+n:]
    def acc(i):
        a=j['accessors'][i];v=j['bufferViews'][a['bufferView']];t={5126:'f4',5123:'u2',5125:'u4',5121:'u1'}[a['componentType']];c={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']];return np.frombuffer(B,t,a['count']*c,v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,c)
    N={}
    for q in j['nodes']:
        P=T=None
        if 'mesh' in q:
            pr=j['meshes'][q['mesh']]['primitives'];P=np.concatenate([acc(p['attributes']['POSITION']) for p in pr]);T=sum(j['accessors'][p['indices']]['count'] for p in pr)//3
        N[q['name']]=dict(t=q.get('translation',[0,0,0]),r=q.get('rotation'),P=P,tri=T)
    return N
if __name__=='__main__':
    a,b=load(sys.argv[1]),load(sys.argv[2]);print('same names',list(a)==list(b),list(b))
    for n in b:
        x,y=a[n],b[n];s='same place' if np.allclose(x['t'],y['t']) and x['r']==y['r'] else 'MOVED'
        if y['P'] is None: print(n,s,np.round(y['t'],4).tolist());continue
        u=lambda P:{tuple(q) for q in np.round(P,5).tolist()};A,C=u(x['P']),u(y['P']);print(n,s,'triangles',x['tri'],'->',y['tri'],'size before',np.round(x['P'].min(0),3).tolist(),np.round(x['P'].max(0),3).tolist(),'after',np.round(y['P'].min(0),3).tolist(),np.round(y['P'].max(0),3).tolist())
        for lab,S in(('gone',A-C),('new',C-A)):
            if S: S=np.array(sorted(S));print('   corners',lab,len(S),'between',S.min(0).round(3).tolist(),S.max(0).round(3).tolist())
