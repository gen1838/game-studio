import re,json,os
S='/tmp/claude-0/s/599889995537/scratchpad/levels/m10b/kitewake/'
pat=re.compile(r'<<<<<<< main\n(.*?)=======\n(.*?)>>>>>>> w7\n',re.S)
def go(p,f):
    s=open(S+p).read(); s=pat.sub(f,s); open(S+p,'w').write(s)
main=lambda m:m[1]
both=lambda m:m[1]+m[2]
go('flights/loads.gd',main); go('flights/pieces/hook.gd',main)
def piece(m): return ''.join(l+'\n' for l in m[1].splitlines() if '"follow"' not in l and 'Later' not in l)+m[2]
go('flights/pieces/piece.gd',piece); go('tests/flights_pilots.gd',lambda m:m[1]+'\n\n'+m[2])
def facts(m):
    a,b=m[1],m[2]
    if '"since", "fell"' in a:
        x=re.findall(r'"(\w+)"',a); y=re.findall(r'"(\w+)"',b)
        return '\t\t\t'+', '.join('"%s"'%k for k in x+[k for k in y if k not in x])+']\n'
    if 'said_times' in b or 'With "tune"' in a or a.strip()=='note_at = -INF': return b
    return a+b
go('flights/facts.gd',facts)
k='flights/unfinished/kind_regards.json'
h=json.load(open('/home/user/game-studio/project/levels/handover-flight-8/kitewake/'+k))
h['new_islands']['goat_island']['decks']['runa']={"at":[-535,197,2990],"yaw":200,"length":40,"width":24}
open(S+k,'w').write(json.dumps(h,indent=1,ensure_ascii=False)+'\n')
