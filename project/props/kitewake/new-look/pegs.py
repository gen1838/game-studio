"""Beside Nell's door: a peg with her harness, line and goggles, and a lower one, empty. For environment A. By props.
Run: RAW=<folder> <python with bpy> pegs.py , then SOURCE=<folder> PROPS_OUT=<folder> round.py nell_pegs
Origin: ground, at the wall, middle; back flat; front to +Z in the game (here -Y).
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from market import Model, start, export
from mathutils import Matrix, Vector
OAK, HIDE, IRON, GLASS, LINE, BAND = ("#987657", "#a48261", "#89694d"), ("#8a5f42", "#a3754f"), "#6f6b69", "#8fa6ab", "#cbb68a", "#7f8f86"
HIGH, LOW = (-.20, 1.62), (.27, .95)


def peg(m, x, z, wide):
    m.box((x - wide / 2, -.035, z - .07), (x + wide / 2, 0, z + .07), OAK[0])
    m.rod((x, -.02, z), (x, -.20, z + .035), .022, 7, OAK[2])
    m.rod((x, -.185, z + .031), (x, -.215, z + .037), .034, 7, OAK[1])


def strap(m, way, wide, thick, colour):
    """A flat strap along a closed way of (x, z, y), its broad side to the front."""
    p, f, n = [], [], len(way)
    for k, (x, z, y) in enumerate(way):
        a, b = way[k - 1], way[(k + 1) % n]
        t = Vector((b[0] - a[0], b[1] - a[1])).normalized()
        o = Vector((t.y, -t.x)) * wide / 2
        for s, q in ((1, 0), (1, thick), (-1, thick), (-1, 0)):
            p.append((x + s * o.x, y - q, z + s * o.y))
    for k in range(n):
        g = (k + 1) % n
        f += [(k * 4 + i, k * 4 + (i + 1) % 4, g * 4 + (i + 1) % 4, g * 4 + i) for i in range(4)]
    m.part(p, f, colour)


def hung(x, z, y, wide, high, n=14, lean=0.0):
    """The way of a strap that hangs over the peg: narrow above, round below."""
    way = []
    for i in range(n):
        t = math.tau * i / n
        s = (1 - math.cos(t)) / 2
        way.append((x + lean * s + wide / 2 * math.sin(t) * (.35 + .75 * s ** .7), z - high * s, y - .012 * math.sin(t)))
    return way


def pegs():
    m = Model()
    peg(m, *HIGH, .46); peg(m, *LOW, .30)
    x, z = HIGH
    top = z + .03
    flat = Matrix.Translation((x - .075, -.055, z - .165)) @ Matrix.Rotation(math.pi / 2, 4, "X")        # the line, coiled
    for r, c in ((.170, .000), (.190, .022), (.174, .044)):
        m.lathe([(r - .016, c - .012), (r + .016, c - .012), (r + .016, c + .012), (r - .016, c + .012)], 16, LINE, flat, ring=True)
    m.box((x - .275, -.118, z - .185), (x - .215, -.038, z - .125), LINE)
    # the harness hangs by its shoulder straps, folded together, so that belt and leg straps lie over each other on one side
    strap(m, hung(x + .015, top, -.118, .20, .46, lean=.03), .034, .012, HIDE[0])
    belt = hung(x + .045, top - .43, -.112, .25, .36, lean=.035)
    strap(m, belt, .060, .016, HIDE[0])
    strap(m, hung(x + .005, top - .45, -.136, .15, .47, 12, -.03), .034, .012, HIDE[1])
    strap(m, hung(x + .060, top - .44, -.150, .13, .40, 12, .0), .034, .012, HIDE[1])
    bx, bz, _ = belt[4]
    m.box((bx - .042, -.150, bz - .036), (bx + .042, -.128, bz + .036), IRON)
    strap(m, hung(x + .01, top, -.150, .13, .27, 12, .13), .022, .008, BAND)                              # goggles, askew by their band
    tilt = Matrix.Translation((x + .155, -.150, top - .285)) @ Matrix.Rotation(math.radians(-38), 4, "Y")
    for s in (-1, 1):
        eye = tilt @ Matrix.Translation((s * .056, 0, 0)) @ Matrix.Rotation(math.pi / 2, 4, "X")
        m.lathe([(0, 0), (.048, 0), (.050, .042), (.040, .046), (.037, .034), (0, .034)], 9, [HIDE[0], HIDE[0], IRON, IRON, GLASS], eye)
    m.box((-.012, -.030, -.010), (.012, -.010, .010), IRON, tilt)
    return m


def far():
    m = Model()
    for (x, z), w in ((HIGH, .46), (LOW, .30)):
        m.box((x - w / 2, -.04, z - .07), (x + w / 2, 0, z + .07), OAK[0])
    m.box((-.36, -.16, 1.22), (-.09, -.05, 1.64), LINE); m.box((-.27, -.15, .75), (-.03, -.10, 1.22), HIDE[0])
    return m


if __name__ == "__main__":
    start(); pegs().object("nell_pegs"); far().object("far_nell_pegs"); export("nell_pegs")
