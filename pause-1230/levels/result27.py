import re,os
S='/tmp/claude-0/s/599889995537/scratchpad/levels/'
out=['Flight 27, final run on main 8712013 with the hand-over in project/levels/handover-27/. Written by h27.sh.']
for sh,txt in(('c27','c27.txt'),('p27','p27.txt')):
    t=open(S+txt).read() if os.path.exists(S+txt) else ''
    src=open(S+('h27.sh' if sh=='c27' else 'p27.sh')).read()
    asked=[]
    for a in re.findall(r'test_\w+\.gd:test_\w+',src):
        if a not in asked: asked.append(a)
    m=re.search(r'CHECKS passed=(\d+) failed=(\d+)',t)
    ran=m and int(m[1])+int(m[2])==len(asked)
    failed=re.findall(r'^FAIL (\S+)',t,re.M)
    out.append('\n%s: %s'%(txt,m[0] if m else 'NO RESULT, see the file'))
    for a in asked: out.append('%s %s'%('FAIL' if a in failed else 'PASS' if ran else 'NOT_RUN or unknown',a))
    for a in re.findall(r'^FAIL .*\n(?: {5}.*\n)*',t,re.M): out.append(a.rstrip())
    for l in t.split('\n'):
        m=re.match(r'FLOWN Crossing, (\w+): (\d+) s, ended (\w+).*?falls (\d+).*?came by themselves (\d+)',l)
        if m:
            lost=[int(n) for n,s in re.findall(r'(\d+) missing at \d+ s in (\w*)',l) if s not in('home','')]
            out.append('%s: %s s, home %s, falls %s, most lost at once before the sun %d of 12, waited for the missing %s times'%(m[1],m[2],m[3],m[4],max(lost,default=0),m[5]))
open(S+'f27/RESULT.txt','w').write('\n'.join(out)+'\n')
