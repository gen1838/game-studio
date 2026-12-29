import os,subprocess,hashlib,time
S='/tmp/claude-0/s/599889995537/scratchpad'; R='/home/user/game-studio'
skip={'.tools','.godot','node_modules','builds','.git','run','runs','stage','home','.cache','turns','__pycache__','tasks'}
known=set(l.split()[0] for l in subprocess.run(['git','-C',R,'cat-file','--batch-all-objects','--batch-check=%(objectname)'],capture_output=True,text=True).stdout.splitlines())
cut=time.mktime((2026,12,26,20,0,0,0,0,0)); out=[];tot=0;big=[]
for r,ds,fs in os.walk(S):
    ds[:]=[d for d in ds if d not in skip and not os.path.islink(os.path.join(r,d))]
    for f in fs:
        p=os.path.join(r,f)
        if os.path.islink(p) or not os.path.isfile(p): continue
        st=os.stat(p)
        if st.st_mtime<cut: continue
        rel=os.path.relpath(p,S)
        if f.endswith(('.zip','.x86_64','.pck','.exe','.log','.import','.uid')) : continue
        if st.st_size>15e6: big.append((st.st_size,rel)); continue
        b=open(p,'rb').read(); h=hashlib.sha1(b'blob %d\0'%len(b)+b).hexdigest()
        if h in known: continue
        known.add(h); out.append((st.st_size,rel)); tot+=st.st_size
open(S+'/pausecopy.list','w').write('\n'.join(x[1] for x in out))
print(len(out),'files',tot//10**6,'MB')
import collections
c=collections.Counter(); n=collections.Counter()
for s,p in out: k='/'.join(p.split('/')[:2]); c[k]+=s; n[k]+=1
for k,v in c.most_common(22): print(v//10**5/10,'MB',n[k],k)
print('big',sorted(big,reverse=True)[:12])
