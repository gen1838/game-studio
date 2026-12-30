"""The small marks (bolts, wing) are drawn without the paint shader, so they get their cream here for good."""
from PIL import Image; import numpy as np
D,B,L=(np.array(c,float) for c in ((205,187,150),(240,230,204),(255,250,236)))
def bake(name,out):
    a=np.asarray(Image.open(f'out/{name}.png').convert('RGBA')).astype(float); t=a[...,:1]/255
    c=np.where(t<.45,D+(B-D)*np.clip(t/.45,0,1),B+(L-B)*np.clip((t-.45)/.55,0,1))
    Image.fromarray(np.dstack([c,np.clip(a[...,3]*1.25,0,255)]).round().astype('uint8'),'RGBA').save(out)
if __name__=='__main__':
    import sys
    for n in ('bolts','wing'): bake(n,f'{sys.argv[1]}/{n}.png')
