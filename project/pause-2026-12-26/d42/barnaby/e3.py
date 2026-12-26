import re
s=open('barnaby.py').read()
def rep(a,b,n=1):
    global s
    assert a in s,a[:70]; s=s.replace(a,b,n)
rep("KX,KY,KZ=1.18,1.16,1.25","KX,KY,KZ=1.25,1.17,1.25")
rep("[.078,.094,.101,.103,.104]","[.086,.101,.107,.108,.108]")
rep("H.RX,H.RF,H.RB,H.RT,H.RL=.124","H.RX,H.RF,H.RB,H.RT,H.RL=.129")
s=s.replace("K0=6,K1=5","K0=5,K1=4")
rep("(1.395,.218,.122,.124),(1.428,.186,.098,.108),(1.452,.130,.080,.090)","(1.395,.206,.120,.120),(1.428,.165,.094,.100),(1.450,.118,.076,.086)")
rep("P=np.stack([np.sin(t)*r[0],.010-np.cos(t)*r[1],1.462","r=r+np.outer(np.abs(np.linspace(-1,1,17))**4,[.010,.022]);P=np.stack([np.sin(t)*r[:,0],.010-np.cos(t)*r[:,1],1.466")
# more worried brows, a bigger grin
rep("q=[(s*17,176+h),(s*31,179+h),(s*49,174+h*.6),(s*70,163+h*.3)]","q=[(s*15,181+h),(s*30,181+h),(s*49,172+h*.6),(s*70,159+h*.3)]")
a=s.index("            up=sp([(-41,71)");b=s.index("        else:\n            q=np.vstack");m=s[a:b];s=s[:a]+"            g_=lambda q:[(x*1.13,66+(z-66)*1.18) for x,z in q];sp0=sp;st0=st;sp=lambda q:sp0(g_(q));st=lambda d,q,*k:st0(d,g_(q),*k)\n"+m+"            sp,st=sp0,st0\n"+s[b:]
open('barnaby.py','w').write(s)
