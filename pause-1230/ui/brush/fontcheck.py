"""Reads the licence inside a ttf (name table) and the characters it holds (cmap 4/12), against every character in our words."""
import struct,sys,glob,re
def tables(b): n=struct.unpack('>H',b[4:6])[0]; return {b[12+16*i:16+16*i].decode():struct.unpack('>II',b[20+16*i:28+16*i]) for i in range(n)}
def names(b,o):
    c,so=struct.unpack('>HH',b[o+2:o+6]); r={}
    for i in range(c):
        p,e,l,n,ln,of=struct.unpack('>6H',b[o+6+12*i:o+18+12*i]); s=b[o+so+of:o+so+of+ln]; r[n]=s.decode('utf-16-be' if p==3 else 'latin1','replace')
    return r
def chars(b,o):
    r=set()
    for i in range(struct.unpack('>H',b[o+2:o+4])[0]):
        q=o+struct.unpack('>I',b[o+8+8*i:o+12+8*i])[0]; f=struct.unpack('>H',b[q:q+2])[0]
        if f==4:
            s=struct.unpack('>H',b[q+6:q+8])[0]//2; g=lambda k:struct.unpack(f'>{s}H',b[q+k:q+k+2*s]); E,S,D,R=g(14),g(16+2*s),g(16+4*s),g(16+6*s)
            for j in range(s):
                for c in range(S[j],E[j]+1):
                    if c==0xffff: continue
                    if R[j]==0: v=(c+D[j])&0xffff
                    else: v=struct.unpack('>H',b[(a:=q+16+6*s+2*j+R[j]+2*(c-S[j])):a+2])[0]
                    if v: r.add(c)
    return r
K='/home/user/game-studio/kitewake/'
used={}
for f in glob.glob(K+'story/*.json')+glob.glob(K+'flights/**/*.json',recursive=True)+[K+'ui/text.gd',K+'ui/options.gd']:
    for c in open(f,encoding='utf8').read(): used.setdefault(c,f.split('/')[-1])
for f in sys.argv[1:]:
    b=open(f,'rb').read(); t=tables(b); n=names(b,t['name'][0]); have=chars(b,t['cmap'][0])
    print('\n',f); [print(' ',k,':',n.get(k,'-')[:230].replace('\n',' ')) for k in (0,4,5,8,13,14)]
    print('  characters:',len(have),' missing of ours:',{c:w for c,w in used.items() if ord(c) not in have and c not in '\n\t\r'})
