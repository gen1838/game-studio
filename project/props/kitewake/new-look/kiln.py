"""Shrug's kiln, after the owner's drawing A (D50, project/kitewake/new-designs/kiln-shrug-a.jpeg): a brick bottle. By props.
Run: RAW=<folder> <python with bpy> kiln.py , then SOURCE=<folder> PROPS_OUT=<folder> round.py shrug_kiln shrug_kiln_fire
Origin: ground, middle; walls go 3 m down. Door to +Z in the game (here -Y), sill at 0, 2.3 m high. Outline measured from the drawing: 13.0 m high,
8.8 m wide, mouth open, 2.0 m wide. Bricks are painted courses (kind 16); round.py lays plaster, soot and darker areas into the corner colours.
Only some bricks stand out, at the door and the bands. Stacks of tiles and pots round it are the rows of Shrug.
"""
import math, os, random, sys
os.environ.setdefault("PROPS_OUT", os.environ.get("RAW", "."))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../../kitewake/props/make"))
import bpy
from mathutils import Matrix, Vector
from kit import Model, start, export

WALL, FILL, ROLL = "#a5694d", "#ad7257", "#b2775b"                         # courses round the wall; straight ones in the door
EDGE, BAND, BAND_2, DARK, PLASTER, IRON, COAL = "#8f5a44", "#b07a5c", "#a56f54", "#3a2a24", "#c39c78", "#413d3a", "#35302f"
SIDES = 24
BODY = [(4.25, 0), (4.25, 1.6), (4.25, 3.2), (4.12, 3.95), (3.93, 4.7), (3.66, 5.35), (3.43, 5.8), (2.98, 6.5), (2.44, 7.2), (1.97, 7.85), (1.66, 8.5), (1.42, 9.3), (1.34, 10.1), (1.28, 11.2), (1.26, 12.2)]
BANDS = [(3.2, .19, .16), (5.8, .17, .15), (10.1, .15, .12)]        # height, half its width, how far it stands out; the fourth is at the mouth
HOLES = (-48, -108, 180, 108, 48)                          # degrees from the door
HALF, SPRING = .72, 1.55                                            # the door


def radius(z):
    for (a, p), (b, q) in zip(BODY, BODY[1:]):
        if z <= q:
            return a + (b - a) * max(0, z - p) / (q - p)
    return BODY[-1][0]


def on(degrees, z, out=0.0):
    """A place on the many-sided wall; 0 degrees is the door, positive to the right as one looks at it."""
    a = math.radians(degrees)
    step = math.tau / SIDES
    q = (a + step / 2) % step - step / 2                             # a corner of the wall lies at the middle of the door
    r = radius(z) * math.cos(step / 2) / math.cos(abs(q) - step / 2) + out
    return Vector((r * math.sin(a), -r * math.cos(a), z))


def front(degrees, z, away):
    """Upright plates `away` metres from the middle, looking outwards: x to the right, y up."""
    return Matrix.Rotation(math.radians(degrees), 4, "Z") @ Matrix.Translation((0, -away, z)) @ Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))


arch = lambda half, spring, n: [(half * math.cos(math.pi * i / n), spring + half * math.sin(math.pi * i / n)) for i in range(n + 1)]


def bottle(sides, simple=False):
    line, colours = [(0, -3), (4.25, -3)], [WALL]
    def to(r, z, c):
        line.append((r, z)); colours.append(c)
    for r, z in BODY[1:]:
        band = next((b for b in BANDS if b[0] == z), None)
        if band and not simple:
            _, h, out = band
            to(radius(z - h), z - h, WALL); to(r + out, z - h * .55, ROLL); to(r + out, z + h * .55, ROLL); to(radius(z + h), z + h, ROLL)
        elif not simple or z in (3.2, 4.7, 5.8, 7.2, 8.5):
            to(r, z, WALL)
    if simple:
        to(1.26, 12.3, WALL); to(1.42, 12.5, BAND); to(1.27, 13.0, BAND); to(1.0, 13.0, BAND); to(0, 11.8, DARK)
    else:
        to(1.41, 12.32, ROLL); to(1.41, 12.56, ROLL); to(1.29, 12.66, ROLL); to(1.26, 13.0, WALL); to(1.0, 13.0, BAND_2); to(.97, 11.2, DARK); to(0, 10.8, DARK)
    m = Model()
    m.lathe(line, sides, colours, about=-90)
    return m


def opening(m, degrees, half, spring, deep, bricks, stand, courses, dice):
    """A round-topped hole with its bricks on edge. stand: how far they come out of the wall."""
    away = radius(1)
    hole = [(-half, 0), (half, 0)] + arch(half, spring, 6)
    m.plate(hole, .5, DARK, front(degrees, 0, away - .5 + deep))
    wide = .30 if half > .5 else .22
    for i in range(bricks):
        a, b = math.pi * (i + .05) / bricks, math.pi * (i + .95) / bricks
        m.plate([(r * math.cos(t), spring + r * math.sin(t)) for r, t in ((half, a), (half + wide, a), (half + wide, b), (half, b))], .4 + stand, dice.choice((BAND, BAND_2, EDGE)), front(degrees, 0, away - .4) @ Matrix.Translation((0, 0, dice.uniform(-.02, .02))))
    for s in (-1, 1):
        for i in range(courses):
            h = spring / courses
            w = wide + (.10 if i % 2 else 0)
            m.box((min(s * half, s * (half + w)), i * h + .008, 0), (max(s * half, s * (half + w)), (i + 1) * h - .008, .4 + stand - .015 * (i % 2)), dice.choice((BAND, BAND_2, EDGE)), front(degrees, 0, away - .4))


def kiln():
    dice = random.Random(11)
    m = bottle(SIDES)
    opening(m, 0, HALF, SPRING, .03, 9, .24, 5, dice)
    # bricked up to over its half; the last ones still lie loose on top
    top = [(-HALF, 0), (HALF, 0), (HALF, 1.45), (.36, 1.45), (.36, 1.28), (-.10, 1.28), (-.10, 1.12), (-.46, 1.12), (-.46, 1.28), (-HALF, 1.28)]
    m.plate(top, .5, FILL, front(0, 0, radius(1) - .5 + .17))
    for x, y, a in ((.20, 1.36, 14), (-.24, 1.21, -24), (.50, 1.54, 5)):
        m.box((-.20, -.08, -.3), (.20, .08, .06), BAND, front(0, y, radius(1) + .17) @ Matrix.Translation((x, 0, 0)) @ Matrix.Rotation(math.radians(a), 4, "Z"))
    for z in (.50, 1.42):                                            # two iron hinges
        m.box((HALF - .46, z - .065, .20), (HALF + .16, z + .065, .245), IRON, front(0, 0, radius(1)))
        m.rod((HALF + .12, -radius(1) - .225, z - .17), (HALF + .12, -radius(1) - .225, z + .17), .055, 8, IRON)
    for d in HOLES:
        opening(m, d, .36, .72, .02, 5, .13, 2, dice)
    # single bricks that stand out, at the door and under and over the bands
    for d, z in ((-19, 1.35), (17.5, .85), (-16.5, 2.35), (12, 2.62), (-38, 2.75), (6, 3.65), (50, 3.55), (-14, 5.35), (28, 6.2), (-90, 2.7), (125, 3.6), (170, 5.3)):
        m.box((-.21, 0, -.3), (.21, .165, .055), dice.choice((BAND, BAND_2, EDGE)), front(d, z, radius(z)))
    # coal, beside the hole on the left, inside the square of the kiln's size
    at = Vector((-3.62, -3.62, 0))
    m.lathe([(0, -.3), (.86, -.3), (.80, .02), (.45, .34), (0, .46)], 9, COAL, Matrix.Translation(at))
    for i in range(14):
        a, r = i * 2.4, .16 + .82 * math.sqrt(i / 14)
        z = max(.05, .47 - .52 * r)
        q = dice.uniform(.11, .19)
        m.lathe([(0, -q), (q, -q * .2), (q * .8, q * .5), (0, q * .7)], 5, (COAL, "#423c3a")[i % 2], Matrix.Translation(at + Vector((r * math.cos(a), r * math.sin(a), z))) @ Matrix.Rotation(a, 4, (1, .4, .3)))
    return m


def far_kiln():
    m = bottle(12, True)
    m.plate([(-.9, 0), (.9, 0)] + arch(.9, SPRING, 3), .2, BAND, front(0, 0, 4.1))
    m.plate([(-.7, 1.2), (.7, 1.2)] + arch(.7, SPRING, 2), .2, DARK, front(0, 0, 4.13))
    for d in HOLES[:1] + HOLES[-1:]:
        m.plate([(-.36, 0), (.36, 0), (.25, 1.0), (-.25, 1.0)], .2, DARK, front(d, 0, 4.08))
    return m


def kiln_fire(far=False):
    """What shines while it burns: the gap over the door's bricks and the holes. Same origin."""
    m = Model()
    n = 3 if far else 6                                              # round.py lets it go darker under the arch
    m.plate([(-HALF + .05, 1.0), (HALF - .05, 1.0)] + arch(HALF - .05, SPRING, n), .02, "lamp:#e8a35c", front(0, 0, radius(1) + .032))
    for d in HOLES:
        m.plate([(-.30, .04), (.30, .04)] + arch(.30, .70, n - 1), .02, "lamp:#e8a35c", front(d, 0, radius(1) + .022))
    return m


if __name__ == "__main__":
    for name, near, away in (("shrug_kiln", kiln, far_kiln), ("shrug_kiln_fire", kiln_fire, lambda: kiln_fire(True))):
        start(); near().object(name); away().object("far_" + name); export(name)
