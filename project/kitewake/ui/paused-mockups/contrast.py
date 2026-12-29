"""Worst contrast of every word on a screen: photographs the page with the words hidden and compares each word's colour with the dark or light tenth of what is behind it."""
import re,subprocess,json,sys
from PIL import Image
import numpy as np
H='/tmp/claude-0/s/599889995537/scratchpad/ui/design'
lin=lambda c:np.where(c<=.03928,c/12.92,((c+.055)/1.055)**2.4)
L=lambda a:lin(np.asarray(a,float)/255)@np.array([.2126,.7152,.0722])
def run(n):
    s=open(f'{H}/html/{n}.html').read()
    js='''<script>onload=()=>{let r=[];document.querySelectorAll('div.p').forEach(e=>{let t=e.innerText.trim();if(!t||e.children.length>1&&e.innerHTML.includes('<div'))return;let g=document.createRange();g.selectNodeContents(e);let b=g.getBoundingClientRect(),c=getComputedStyle(e);r.push([t.replace(/\\n/g,' '),b.x,b.y,b.width,b.height,c.color,parseFloat(c.fontSize)])});document.title='x';let q=document.createElement('pre');q.id='J';q.textContent=JSON.stringify(r);document.body.appendChild(q)}</script>'''
    open(f'{H}/html/_m.html','w').write(s+js)
    base=['google-chrome','--headless=new','--no-sandbox','--hide-scrollbars','--allow-file-access-from-files','--window-size=1920,1080']
    o=subprocess.run(base+['--dump-dom','file://'+H+'/html/_m.html'],capture_output=True,text=True,timeout=60).stdout
    import html as h; items=json.loads(h.unescape(re.search(r'<pre id="J">(.*?)</pre>',o,re.S)[1]))
    open(f'{H}/html/_h.html','w').write(s+'<style>div.p{color:transparent!important;text-shadow:none}.halo{text-shadow:0 0 10px #fff,0 0 22px #fff,0 0 34px rgba(255,255,255,.9)!important}</style>')
    subprocess.run(base+[f'--screenshot={H}/out/_h.png','file://'+H+'/html/_h.html'],capture_output=True,timeout=60)
    im=np.asarray(Image.open(f'{H}/out/_h.png').convert('RGB')); res=[]
    for t,x,y,w,hh,c,fs in items:
        a=L(im[max(0,int(y)):int(y+hh),max(0,int(x)):int(x+w)].reshape(-1,3)); 
        if not a.size: continue
        f=float(L([int(float(v)) for v in re.findall(r'[\d.]+',c)[:3]])); lo,hi=np.percentile(a,3),np.percentile(a,97)
        k=min((max(f,b)+.05)/(min(f,b)+.05) for b in(lo,hi)); res.append((round(k,1),t[:34],fs))
    res.sort(); print(n,'worst:',res[:4])
for n in sys.argv[1:]: run(n)
