import re,sys
L='/tmp/claude-0/s/599889995537/scratchpad/lev27/'; n=sys.argv[1]; out=['Flight 27, '+n]
for part,asked in (('c27',sys.argv[2].split(',')),('p27',sys.argv[3].split(','))):
    t=open(L+n+'-'+part+'.txt').read(); m=re.search(r'CHECKS passed=(\d+) failed=(\d+)',t)
    ran=m and int(m[1])+int(m[2])==len(asked); bad=re.findall(r'^FAIL (\S+)',t,re.M)
    out.append('\n%s: %s'%(part,m[0] if m else 'NO RESULT: '+t[-300:]))
    out+=['%s %s'%('FAIL' if a in bad else 'PASS' if ran else 'NOT_RUN',a) for a in asked]
    out+=[a.rstrip() for a in re.findall(r'^FAIL .*\n(?: {5}.*\n)*',t,re.M)]
    for l in t.split('\n'):
        m=re.match(r'FLOWN Crossing, (\w+): (\d+) s, ended (\w+).*?falls (\d+).*?most missing (\d+), came by themselves (\d+)',l)
        if m:
            lost=[int(a) for a,s in re.findall(r'(\d+) missing at \d+ s in (\w*)',l) if s not in('home','')]
            out.append('%s: %s s, home %s, falls %s, most lost before the sun %d of 12, at any time %s, waited for the missing %s times'%(m[1],m[2],m[3],m[4],max(lost,default=0),m[5],m[6]))
open(L+'RESULT-'+n+'.txt','w').write('\n'.join(out)+'\n')
