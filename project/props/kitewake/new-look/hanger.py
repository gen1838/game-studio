"""Flight 19, Ladle's hills: a leaning pole with an arm that holds a sack out to the flyers, and its pennant. For environment B and levels B. By props.
Run: RAW=<folder> <python with bpy> hanger.py , then SOURCE=<folder> PROPS_OUT=<folder> round.py sack_hanger sack_pennant
sack_hanger: origin on the ground at the pole; the arm points to +Z in the game (here -Y). The sack's origin belongs at (0, 10, 2).
sack_pennant: origin at its mast, flies along +X, for the shader's `wave`; its place on the hanger is (0, 13.55, -0.95).
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from market import OAK, IRON, ROPE, Model, start, export
from mathutils import Matrix, Vector
BLUE, CREAM, STONE = "#5f86ad", "#efe2c8", "#8d8a84"
FOOT, HEAD = Vector((0, 0, -3.0)), Vector((0, .95, 14.6))
on = lambda z: Vector((0, .95 * z / 14.6, z))                        # the pole leans back, away from the load
TIP = Vector((0, -2.0, 12.75))


def hanger():
    m = Model()
    m.rod(on(-3), on(5), .17, 8, OAK[2]); m.rod(on(4.6), on(14.6), .125, 8, OAK[0])
    for z in (4.75, 5.0):                                            # two lengths, lashed
        m.lathe([(.17, z - .09), (.215, z - .09), (.215, z + .09), (.17, z + .09)], 8, ROPE, place=Matrix.Translation((0, on(z).y, 0)), ring=True)
    back = on(12.75) + Vector((0, .75, -.02))
    m.beam(back, TIP + Vector((0, -.18, 0)), .16, .20, OAK[1], (1, 0, 0))
    m.beam(on(11.0), Vector((0, -1.05, 12.68)), .11, .13, OAK[2], (1, 0, 0))
    m.tube([on(14.3), TIP + Vector((0, .05, .12))], .028, 4, ROPE)   # stay to the arm's end
    for a in (55, 180, 305):                                         # three stays to pegs in the ground
        d = Vector((math.sin(math.radians(a)), math.cos(math.radians(a)), 0)) * 3.0
        if a == 180: d *= .8
        m.tube([on(7.2), d + Vector((0, 0, .1)), d * 1.12 + Vector((0, 0, -1.5))], .026, 4, ROPE)
        m.rod(d * 1.04 + Vector((0, 0, -1.6)), d * .98 + Vector((0, 0, .34)), .06, 5, OAK[1])
    m.lathe([(.05, -.05), (.15, -.05), (.10, 0), (.15, .05), (.05, .05)], 9, IRON, Matrix.Translation(TIP + Vector((0, 0, -.18))) @ Matrix.Rotation(math.pi / 2, 4, "Y"), ring=True)
    m.tube([TIP + Vector((0, -.12, -.2)), Vector((0, -2.0, 11.95))], .030, 4, ROPE)
    m.tube([Vector((0, -2.0, 11.97)), Vector((0, -2.10, 11.78)), Vector((0, -2.0, 11.66)), Vector((0, -1.92, 11.76))], .030, 5, IRON)   # the hook
    for a, r in ((20, .38), (95, .36), (165, .40), (240, .35), (310, .37)):          # stones wedge the foot
        x, y = r * math.cos(math.radians(a)), r * math.sin(math.radians(a))
        m.lathe([(0, -.6), (.27, -.5), (.25, .12), (.12, .24), (0, .24)], 6, STONE, Matrix.Translation((x, y, 0)))
    return m


def pennant():
    """Long and swallow-tailed: blue, a cream band, blue."""
    m, long_, n = Model(), 4.2, 9
    p, f, c = [], [], []
    for k in range(n + 1):
        x = long_ * k / n
        h = .62 - .34 * k / n
        for z in (h, 0, -h):
            p.append((x - (.75 if k == n and z == 0 else 0), 0, z))
    for k in range(n):
        for r in (0, 1):
            a = k * 3 + r
            f.append((a, a + 1, a + 4, a + 3)); c.append(CREAM if k in (2, 3, 6) else BLUE)
    m.part(p, f, c)
    m.rod((0, 0, -.66), (0, 0, .66), .035, 5, OAK[2])
    return m


def far():
    m = Model()
    m.beam(on(-1), on(14.6), .26, .26, OAK[0], (1, 0, 0)); m.beam(on(12.75), TIP, .2, .2, OAK[1], (1, 0, 0))
    m.beam(TIP, Vector((0, -2, 11.8)), .06, .06, ROPE, (1, 0, 0))
    return m


if __name__ == "__main__":
    start(); hanger().object("sack_hanger"); far().object("far_sack_hanger"); export("sack_hanger")
    start(); pennant().object("sack_pennant"); export("sack_pennant")
