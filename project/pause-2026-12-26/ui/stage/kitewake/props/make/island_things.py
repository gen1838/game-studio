"""Light models that stand on the islands in rows. By props.
Run: PROPS_OUT=<folder> <python with bpy> island_things.py      (names that sky/pieces.json already loads: see wheel.py)

    drum     the harbour house's boiler, simplified: steam and water part in it, no fire. Within 1.6 x 2.2 x 1.6 m.
    hive     the harbour house's beehive at 1.63 times its size, so that a kite can still read it.
    potter_wheel   Shrug. Stands upright in the file: its top looks to the front, and the game lays it down. It turns
             round its own Z. The belt runs in the groove, 1.4 m from the axle. Origin: middle of the groove.
    pots     a rack beside each wheel. From left to right the clay dries and gets paler. Its legs reach 3 m down.
Origin of the others: ground, middle. Front -Y.
"""
from kit import *
from house_things import hive, far_hive


def drum():
    m = Model()
    r = 0.70
    m.lathe([(0, 0.14), (r - .10, 0.14), (r, 0.30), (r, 1.38), (r + .04, 1.38), (r + .04, 1.48), (r * .62, 1.80), (.17, 1.92), (.13, 2.20), (0, 2.20)],
            12, [COPPER] * 9, about=15)
    for a in (45, 135, 225, 315):
        x, y = math.cos(math.radians(a)), math.sin(math.radians(a))
        m.beam((x * .48, y * .48, .25), (x * .60, y * .60, -.05), .12, .12, COPPER)
    m.wrap([(-30, .46, .98), (0, .46, .98), (30, .46, .98)], r * .98, .05, -.04, other(COPPER, 8))
    # The gauge sits on the shoulder. Two marks and a needle would be ink only, so its face is plain.
    m.lathe([(0, 0), (.17, 0), (.17, .09), (0, .09)], 10, [BRASS, BRASS, CREAM], turned((0, -1, .25), (0, -.62, 1.62)))
    return m


def far_drum():
    m = Model()
    m.lathe([(0, 0), (.70, .1), (.72, 1.45), (0, 2.2)], 6, COPPER)
    return m


WET, DAMP, DRY = "#a8614a", "#bf7a5c", "#d6a283"
WOODS = ("#8a7358", "#7c6955", "#99815f")


def jar(m, at, h, r, colour, neck=.55, sides=11, place=None, lip=.10):
    """A big-bellied storage jar with an open mouth. Its band is a finger's groove, where the game draws a line."""
    o = [(0, 0), (r * .55, 0), (r * .86, h * .26), (r, h * .55), (r * .93, h * .68), (r * neck, h * .90), (r * (neck + lip), h), (r * (neck - .05), h), (r * (neck - .12), h * .90), (0, h * .84)]
    c = [colour, colour, colour, other(colour, 9), colour, colour, colour, INKY, INKY]
    m.lathe(o, sides, c, place or Matrix.Translation(at))


def potter_wheel():
    m = Model()
    up = turned((0, -1, 0))                            # heights along -Y, which is up once it lies
    m.lathe([(0, -.44), (1.5, -.44), (1.5, -.24), (1.4, -.24), (1.4, .24), (1.5, .24), (1.5, .30), (0, .30)], 24, [WOODS[1], WOODS[1], WOODS[0], WOODS[2], WOODS[0], WOODS[1], WOODS[1]], up)
    m.boards(1.5, .15, WOODS, up @ Matrix.Translation((0, 0, .31)) @ Matrix.Rotation(math.radians(20), 4, "Z"))
    m.lathe([(0, .45), (.80, .45), (.74, .53), (0, .53)], 14, WET, up)          # the clay bed that holds the jar
    jar(m, None, 1.42, .72, WET, place=up @ Matrix.Translation((0, 0, .52)))
    # Slip thrown off the clay lies on the boards. It also shows that the wheel turns.
    for a, r, size, long in ((20, 1.12, .17, 1.6), (75, 1.24, .10, 1.2), (150, 1.08, .20, 1.3), (232, 1.18, .13, 1.9), (300, 1.05, .15, 1.2)):
        t = math.radians(a)
        m.lathe([(0, .455), (size, .455), (size * .8, .49), (0, .49)], 8, DAMP, up @ Matrix.Translation((r * math.cos(t), r * math.sin(t), 0)) @ Matrix.Rotation(t, 4, "Z") @ Matrix.Diagonal((1, long, 1, 1)))
    return m


def far_potter_wheel():
    m = Model()
    up = turned((0, -1, 0))
    m.lathe([(0, -.44), (1.5, -.44), (1.5, .46), (0, .46)], 8, WOODS[1], up)
    m.lathe([(0, .46), (.4, .46), (.72, 1.3), (.45, 1.94), (0, 1.94)], 6, WET, up)
    return m


def pots():
    m = Model()
    for x in (-2.1, 0, 2.1):
        for y in (-.42, .42):
            m.beam((x, y, -3), (x, y, .82), .17, .17, WOODS[1], (0, 1, 0))
        m.beam((x, -.56, .74), (x, .56, .74), .15, .16, WOODS[0])
        m.beam((x, -.50, .10), (x, .50, .10), .13, .14, WOODS[0])
    for z, ys in ((.82, (-.42, -.005, .41)), (.17, (-.22, .20))):
        for i, y in enumerate(ys):
            m.box((-2.3, y - .20, z), (2.3, y + .20, z + .07), WOODS[(i + (z < .5)) % 3])
    top, low = .892, .242
    jar(m, (-1.72, .02, top), .98, .46, WET)
    jar(m, (-.72, -.06, top), .74, .40, DAMP, .70)
    jar(m, (-.02, .16, top), .56, .25, DAMP, .50, 9)
    # A lamp-oil jug with a handle, and roof tiles standing on edge: the island's roofs.
    jar(m, (.62, .02, top), .84, .34, DRY, .42, 10)
    m.tube([(.62 + .16, .02, top + .74), (.62 + .42, .02, top + .70), (.62 + .44, .02, top + .46), (.62 + .30, .02, top + .34)], .045, 5, DRY, .12)
    for i in range(5):
        x = 1.32 + i * .17
        m.beam((x, .0, top), (x + .13, .0, top + .60), .62, .05, DRY if i % 2 else other(DRY, 8), (1, 0, 0))
    for x, n, colour in ((-1.35, 3, DAMP), (-.55, 2, DAMP), (.55, 3, DRY), (1.35, 2, DRY)):
        for k in range(n):                             # bowls, one in the other, mouth down
            z = low + k * .085
            m.lathe([(0, z + .20), (.13, z + .20), (.27 - .008 * k, z + .05), (.28 - .008 * k, z), (0, z)], 9, colour if k % 2 else other(colour, 8), Matrix.Translation((x, .02 * (-1) ** k, 0)))
    return m


def far_pots():
    m = Model()
    m.box((-2.3, -.5, -3), (2.3, .5, .89), WOODS[1])
    for x, h, r, c in ((-1.72, .98, .46, WET), (-.6, .7, .4, DAMP), (.62, .8, .34, DRY), (1.7, .6, .4, DRY)):
        m.lathe([(0, .89), (r, .89 + h * .5), (r * .6, .89 + h), (0, .89 + h)], 5, c, Matrix.Translation((x, 0, 0)))
    return m


if __name__ == "__main__":
    assert os.environ.get("PROPS_OUT"), "set PROPS_OUT to a folder outside kitewake/props"
    start()
    drum().object("drum")
    far_drum().object("far_drum")
    export("drum.glb")
    start()
    for name, m in (("hive", hive()), ("far_hive", far_hive())):
        m.parts = [([q * 1.63 for q in part[0]], *part[1:]) for part in m.parts]
        m.object(name)
    export("hive.glb")
    for name, near, far in (("potter_wheel", potter_wheel(), far_potter_wheel()), ("pots", pots(), far_pots())):
        start()
        near.object(name)
        far.object("far_" + name)
        export(name + ".glb")
