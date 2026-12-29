"""KITEWAKE drawn by us, three ways. Every letter is straight strokes on a field 100 high."""
import math
G={'K':(62,[((9,0),(9,100)),((60,0),(9,60)),((27,40),(62,100))]),'I':(18,[((9,0),(9,100))]),'T':(66,[((33,4),(33,100)),((0,4),(66,4))]),
'E':(54,[((9,0),(9,100)),((9,4),(54,4)),((9,49),(47,49)),((9,96),(56,96))]),'W':(104,[((2,0),(27,100)),((27,100),(52,22)),((52,22),(77,100)),((77,100),(102,0))]),
'A':(74,[((37,0),(2,100)),((37,0),(72,100)),((15,64),(59,64))])}
def brush(p,q,w0,w1,bend=2.5,seed=0):
    dx,dy=q[0]-p[0],q[1]-p[1]; L=math.hypot(dx,dy); nx,ny=-dy/L,dx/L; ux,uy=dx/L,dy/L; j=math.sin(seed*12.9)*2
    a=(p[0]+nx*w0/2,p[1]+ny*w0/2); b=(q[0]+nx*w1/2,q[1]+ny*w1/2); c=(q[0]-nx*w1/2,q[1]-ny*w1/2); d=(p[0]-nx*w0/2,p[1]-ny*w0/2)
    m1=((a[0]+b[0])/2-nx*bend,(a[1]+b[1])/2-ny*bend); m2=((c[0]+d[0])/2+nx*bend,(c[1]+d[1])/2+ny*bend)
    return f"M{a[0]:.1f} {a[1]:.1f}Q{m1[0]:.1f} {m1[1]:.1f} {b[0]:.1f} {b[1]:.1f}Q{q[0]+ux*(3+j):.1f} {q[1]+uy*(3+j):.1f} {c[0]:.1f} {c[1]:.1f}Q{m2[0]:.1f} {m2[1]:.1f} {d[0]:.1f} {d[1]:.1f}Q{p[0]-ux*(3-j):.1f} {p[1]-uy*(3-j):.1f} {a[0]:.1f} {a[1]:.1f}Z"
def word(text,style='A',gap=16,wide=19):
    x=0; out=[]; k=0
    for ch in text:
        w,ss=G[ch]; parts=[]
        for (p,q) in ss:
            k+=1; P=(p[0]+x,p[1]); Q=(q[0]+x,q[1])
            if style=='A': parts.append(brush(P,Q,wide*(1.06 if k%2 else .92),wide*(.9 if k%3 else 1.1),1.8,k))
            elif style=='B': parts.append(f"M{P[0]} {P[1]}L{Q[0]} {Q[1]}")
            elif style=='C': # carved with a flat chisel: narrow in the middle, wide at the ends
                parts.append(brush(P,Q,wide,wide,wide*.34,0))
        out.append(' '.join(parts)); x+=w+gap
    return out,x-gap
