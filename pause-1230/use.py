import json,glob,os,collections,time,sys
from datetime import datetime,timezone
now=time.time(); rows=[]; hours=collections.Counter(); 
for f in glob.glob('/root/.claude/projects/-home-user*/**/*.jsonl',recursive=True):
    if now-os.path.getmtime(f)>36*3600: continue
    name='LEAD' if 'subagent' not in f else os.path.basename(f)[6:14]; seen={}
    for l in open(f,errors='ignore'):
        if '"usage"' not in l or '"assistant"' not in l: continue
        try: d=json.loads(l)
        except: continue
        m=d.get('message') or {}; u=m.get('usage'); t=d.get('timestamp')
        if not u or not t: continue
        seen[m.get('id')]=(datetime.fromisoformat(t.replace('Z','+00:00')).timestamp(),u,m.get('model'))
    for ts,u,mod in seen.values():
        c=u.get('cache_creation') or {}
        w5=c.get('ephemeral_5m_input_tokens',0); w1=c.get('ephemeral_1h_input_tokens',0)
        if not c: w5=u.get('cache_creation_input_tokens',0)
        r=u.get('cache_read_input_tokens',0); i=u.get('input_tokens',0); o=u.get('output_tokens',0)
        cost=i+1.25*w5+2*w1+0.1*r+5*o
        rows.append((ts,name,cost,i,w5+w1,r,o))
for h in (24,7.5,):
    a=collections.defaultdict(lambda:[0]*6)
    for ts,n,c,i,w,r,o in rows:
        if now-ts<h*3600:
            for k,v in enumerate((c,1,w,r,o)): a[n][k]+=v
    T=sum(v[0] for v in a.values()); print('LAST',h,'h weighted input-units',round(T/1e6,1),'M')
    for n,v in sorted(a.items(),key=lambda x:-x[1][0])[:18]: print(f"{n:9} {100*v[0]/T:5.1f}% calls {v[1]:5} cachewrite {v[2]/1e6:6.1f}M read {v[3]/1e6:7.1f}M out {v[4]/1e3:6.0f}k")
b=collections.Counter()
for ts,n,c,*_ in rows: b[int((now-ts)//(4*3600))]+=c
print('per 4h block back from now',[round(b[k]/1e6,1) for k in range(9)])
print('--- why')
now24=[x for x in rows if now-x[0]<24*3600]; T=sum(x[2] for x in now24)
cold=[x for x in now24 if x[4]>80000]
print('cold re-reads',len(cold),'share %.0f%%'%(100*sum(1.25*x[4] for x in cold)/T),'avg size',int(sum(x[4] for x in cold)/max(1,len(cold))))
print('warm re-reads share %.0f%%'%(100*sum(.1*x[5] for x in now24)/T),'output share %.0f%%'%(100*sum(5*x[6] for x in now24)/T))
last={}
for x in sorted(now24): last[x[1]]=(x[4]+x[5]+x[3], round((now-x[0])/60))
print('context now:',{k:(v[0]//1000,str(v[1])+'min ago') for k,v in sorted(last.items(),key=lambda z:-z[1][0])})
