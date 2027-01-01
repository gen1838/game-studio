import re,subprocess,os,sys,glob
D='/tmp/claude-0/s/599889995537/scratchpad/l1518/'
def steps(log,start):
    for l in open(D+'log/'+log):
        if start in l:
            m=re.search(r'steps at \[([^\]]*)\]',l); return [float(x) for x in m[1].split(',') if x.strip()]
    return []
def shoot(name,f,ms):
    ms=sorted(max(1,m) for m in ms); print('PICS',name,f,[round(m,1) for m in ms],flush=True)
    for o in glob.glob(D+'pics/'+f+'*'): os.remove(o)
    env=dict(os.environ,HOME=D+'home',XDG_DATA_HOME=D+'home',KITEWAKE_PICTURES=D+'pics '+f+' '+','.join('%.1f'%m for m in ms)); os.makedirs(D+'home',exist_ok=True)
    exe=open(D+'exe').read()
    r=subprocess.run(['xvfb-run','-a','-s','-screen 0 1280x720x24',exe,'--fixed-fps','60','--audio-driver','Dummy','--resolution','1280x720','--','--check=test_flights_pictures.gd:test_pictures'],env=env,capture_output=True,text=True,timeout=1700,cwd=os.path.dirname(exe))
    open(D+'log/pic-'+f+'.log','w').write(r.stdout+r.stderr)
    got=sorted(glob.glob(D+'pics/'+f+'*')); print(len(got),'pictures, exit',r.returncode,flush=True)
    if got: subprocess.run(['montage','-tile','2x','-geometry','796x448+2+2',*got,'-quality','86',D+'sheet-'+name+'.jpg'])
for w in sys.argv[1:]:
    try:
        if w=='15': s=steps('15.txt','north then south'); shoot(w,'the_toll',[3,s[0]-3,s[1]-6,s[2]-4,s[3]-5])
        if w=='16': s=steps('16.txt','then helping 1'); shoot(w,'kind_regards',[4,s[0]+6,s[1]-3,s[3]-3,s[4]-6])
        if w=='17': s=steps('17.txt','in the clouds 1'); shoot(w,'soup',[6.5,s[0]-3,s[1]-2,s[2]-3,s[3]-3])
        if w=='18': s=steps('18series.txt','rocks beginner 1:'); shoot(w,'please_bank_left',[3,12,s[0]-2,s[0]+8,s[1]-2])
    except Exception as e: print('PICS',w,'failed',repr(e)[:200],flush=True)
