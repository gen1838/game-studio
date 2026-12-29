# set/kitewake against HEAD -> project/art/kitewake/painted-look/{kitewake/..., delete.txt}
import os,shutil,subprocess
L='/tmp/claude-0/s/599889995537/scratchpad/look/'; S=L+'set/kitewake/'; O='/home/user/game-studio/project/art/kitewake/painted-look/'
G=['git','-C','/home/user/game-studio']
ls={}
for l in subprocess.run(G+['ls-tree','-r','HEAD','--','kitewake'],capture_output=True,text=True,check=True).stdout.splitlines():
    a,p=l.split('\t'); ls[p[9:]]=a.split()[2]
new=[];chg=[];have=set()
shutil.rmtree(O,ignore_errors=True)
files=[os.path.relpath(os.path.join(d,f),S) for d,_,fs in os.walk(S) for f in fs]
hs=subprocess.run(G+['hash-object','--no-filters','--stdin-paths'],input='\n'.join(S+f for f in files)+'\n',capture_output=True,text=True,check=True).stdout.split()
for f,h in sorted(zip(files,hs)):
    have.add(f)
    if ls.get(f)==h: continue
    (chg if f in ls else new).append(f)
    t=O+'kitewake/'+f; os.makedirs(os.path.dirname(t),exist_ok=True); shutil.copy2(S+f,t)
gone=sorted(set(ls)-have)
open(O+'delete.txt','w').write(''.join('kitewake/'+g+'\n' for g in gone))
open(O+'.gdignore','w').close()
print(len(new),'new',len(chg),'changed',len(gone),'to delete'); print('changed:',*chg,sep='\n  '); print('new:',*new,sep='\n  '); print('delete:',*gone,sep='\n  ')
