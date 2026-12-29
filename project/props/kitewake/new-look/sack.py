"""Flight 19: a sack of charcoal that hangs over Ladle's hills and then on the kite's line. For levels B. By props.
Run: RAW=<folder> <python with bpy> sack.py , then SOURCE=<folder> PROPS_OUT=<folder> round.py sack
Origin like crate.glb: the middle of the load; the rope's loop is above. Known by its shape: a full belly, a tied neck, an open frill.
"""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from market import ROPE, Model, start, export
from mathutils import Matrix
PALE, WORN, SOOTY, COAL = "#d5bb8a", "#c6aa75", "#6d5c4a", "#2b2a2d"


def sack():
    m, d, n = Model(), random.Random(19), 12
    rings = [(-.70, .22), (-.68, .40), (-.50, .565), (-.22, .63), (.08, .60), (.36, .47), (.55, .27), (.63, .135), (.72, .135), (.88, .33), (1.02, .47)]
    p = []
    for k, (z, r) in enumerate(rings):
        for i in range(n):
            t = math.tau * i / n
            pleat = (.035 if i % 2 else -.035) * (k > 5) * min(1, r * 4) + (.05 if i % 2 else -.02) * (k > 8)
            dent = .035 * math.sin(3 * t + z * 4) * (1 < k < 6)       # lumps of coal press from inside
            p.append(((r + pleat + dent) * math.cos(t), (r + pleat + dent) * math.sin(t) * .92, z + (.05 if i % 2 else 0) * (k > 9)))
    f, c = [], []
    for k in range(len(rings) - 1):
        for i in range(n):
            f.append((k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i))
            c.append(SOOTY if k < 2 else WORN if k in (7, 8) else PALE)
    p += [(0, 0, -.70), (0, 0, .80)]
    f += [((i + 1) % n, i, len(p) - 2) for i in range(n)]; c += [SOOTY] * n
    last = (len(rings) - 1) * n
    f += [(last + i, last + (i + 1) % n, len(p) - 1) for i in range(n)]; c += [SOOTY] * n
    m.part(p, f, c)
    m.lathe([(.125, .625), (.185, .625), (.185, .72), (.125, .72)], 8, ROPE, ring=True)
    m.tube([(-.13, -.12, .68), (-.10, -.05, 1.02), (0, 0, 1.28), (.10, .05, 1.02), (.13, .12, .68)], .030, 5, ROPE)
    m.tube([(.10, -.16, .67), (.20, -.30, .56), (.21, -.44, .38)], .024, 4, ROPE)      # the loose end
    for x, y, z, s in ((.08, -.12, 1.04, .12), (-.13, .02, 1.06, .12), (.06, .14, 1.04, .11)):
        m.box((-s, -s * .8, -s * .7), (s, s * .8, s * .7), COAL, Matrix.Translation((x, y, z)) @ Matrix.Rotation(d.uniform(.3, 1.2), 4, (1, 1, .4)))
    return m


if __name__ == "__main__":
    start(); sack().object("sack"); export("sack")
