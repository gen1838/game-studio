import sys; from PIL import Image; import numpy as np
D=sys.argv[1]; H=['18.45','19.2','22.5']; W=['behind','side','sunset','sunside','cloud']
def lum(a): a=a/255.; a=np.where(a<=.04045,a/12.92,((a+.055)/1.055)**2.4); return a@[.2126,.7152,.0722]
o=Image.new('RGB',(15*130,3*98))
for r,h in enumerate(H):
    row=[]
    for c,w in enumerate(W):
        for k,d in enumerate((81,148,245)):
            p=Image.open(f'{D}/{h}_{w}_{d}.png').convert('RGB'); L=lum(np.asarray(p).astype(float)); b=np.median(L)
            q=np.maximum((L+.05)/(b+.05),(b+.05)/(L+.05)).ravel(); row.append(f'{np.sort(q)[-60:].mean():.1f}'); o.paste(p.resize((130,98),Image.NEAREST),((c*3+k)*130,r*98))
    print(h,' ',' | '.join(f'{w} '+' '.join(row[i*3:i*3+3]) for i,w in enumerate(W)))
o=o.resize((o.width,o.height));o.save(sys.argv[2])
