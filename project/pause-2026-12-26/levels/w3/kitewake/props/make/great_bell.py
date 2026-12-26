"""The great bell of Halfloaf's bell tower and the steam hammer that strikes it, from flight 21 on. By props.
From new-designs/halfloaf-bell-tower.jpeg; the tower, its ledge and its beams are the house builder's. bell_picture.py paints the bronze.
Run: PROPS_OUT=<folder> <python with bpy> great_bell.py

It has no clapper and no rope. People ring; this one is struck by a machine, always in the same place, so nobody can hear who is there.
    great_bell         alone, for the flight that carries it. Origin: the top of its loop, where it hangs. 5.4 m wide.
    great_bell_runner  the irons it hangs on, with four wheels on the rail. Origin as the bell: they roll out together, and only the bell flies.
    great_bell_engine  all that stands still on the ledge: bearing, cylinder, wheel's stand, boiler. Origin: ground, under the bell.
    great_hammer       turns about Z at PIVOT. 0 = it touches the bell; REST = drawn back.
    great_hammer_rod   hangs from the hammer's tail and moves with it, always upright: at(angle) gives the place of its eye.
    great_hammer_wheel the toothed wheel, turns about Z at WHEEL.
    great_hammer_pinion turns about Z at PINION, 2.8 times as fast, the other way.
Front -Y. In the game: x, height, -y."""
from house_things import BELL_IN
from machines import *

LEDGE, LIP, CROWN, HANG, BEAM = 4.8, 6.6, 11.7, 12.4, 12.9      # heights, agreed with the tower
DROP = HANG - CROWN
OUTLINE = [(.55, 0), (1.12, .14), (1.52, .46), (1.68, .80), (1.72, 1.36), (1.83, 2.5), (1.96, 3.25), (2.06, 3.62), (2.15, 4.14), (2.47, 4.52), (2.68, 4.86), (2.66, 5.1)]
PIVOT = Vector((5.10, 0, 5.85))
TOUCH, OUT = Vector((2.590, 0, 7.04)), Vector((.851, 0, .525))   # where the hammer meets the flank of the lip, and which way that flank looks
TAIL = Vector((.82, 0, .57))
WHEEL, WHEEL_R = Vector((6.40, -1.10, 5.78)), .82
TEETH, SMALL = 28, 10
MODULE = 2 * WHEEL_R / (TEETH + 1.8)
PINION = WHEEL + Vector((MODULE * (TEETH + SMALL) / 2, 0, 0))
REST = -32.0                                           # degrees in the game, about +Z: the head goes up and away from the bell
STEEL, BRONZE_L, BRONZE_D = "#6f6b69", "#ad8f50", "#7f6839"
RIVET = "#8b8683"
PICTURE = {"worn": (os.path.join(os.path.dirname(os.path.abspath(__file__)), "bell.png"),
                    lambda p, n, c, mid: ((lambda a, b: (b + (a - b + .5) % 1 - .5))(math.atan2(p.y, p.x) / math.tau, math.atan2(mid.y, mid.x) / math.tau % 1), 1 + (p.z + DROP) / 5.1), ())}


def at(angle):
    a = math.radians(angle)
    return Vector((PIVOT.x + TAIL.x * math.cos(a) - TAIL.z * math.sin(a), 0, PIVOT.z + TAIL.x * math.sin(a) + TAIL.z * math.cos(a)))


def great_bell():
    m = Model()
    inner = [(2.34, 5.1), (1.80, 3.9), (1.52, 2.4), (1.30, .85), (0, .70)]
    m.lathe([(0, 0)] + [(r, -d) for r, d in OUTLINE + inner], 28, ["worn:#ffffff"] * len(OUTLINE) + [BELL_IN] * len(inner), Matrix.Translation((0, 0, -DROP)))
    for z, h in ((.80, .045), (1.36, .035), (3.62, .035), (4.14, .05)):        # the rims of the two bands stand out: they hold from afar
        k = next(i for i in range(len(OUTLINE)) if OUTLINE[i][1] >= z)
        r = OUTLINE[k][0]
        m.lathe([(r - .10, -DROP - z - h), (r + .055, -DROP - z - h), (r + .05, -DROP - z + h), (r - .12, -DROP - z + h)], 28, BRONZE_L, ring=True)
    for y in (-.34, .16):                                                      # the loop, cast with it
        m.plate([(-.44, -DROP - .06), (.44, -DROP - .06), (.40, -.30), (.24, 0), (-.24, 0), (-.40, -.30)], .18, BRONZE_D, Matrix.Translation((0, y + .18, 0)) @ FLAT)
    return m


def far_great_bell():
    m = Model()
    m.lathe([(0, 0), (.3, -.02), (1.5, -DROP - .46), (1.72, -DROP - 1.4), (2.0, -DROP - 3.4), (2.68, -DROP - 4.86), (2.6, -DROP - 5.1), (0, -DROP - 5.0)], 10, "#8d7546")
    return m


def runner():
    """Hangs from the rail's two lower edges; the pin goes through the bell's loop and is drawn when two kites have the weight."""
    m = Model()
    up = BEAM - HANG
    m.box((-.13, -.145, -.36), (.13, .145, up - .16), IRON)
    m.box((-.58, -.60, up - .155), (.58, .60, up - .02), STEEL)
    m.rod((0, -.50, -.17), (0, .50, -.17), .085, 8, RIVET)
    m.lathe([(0, 0), (.15, 0), (.15, .07), (0, .07)], 8, BRASS_LIGHT, turned("Y", (0, -.57, -.17)))
    for s in (-1, 1):
        m.box((min(s * .47, s * .58), -.56, up - .015), (max(s * .47, s * .58), .56, up + .34), IRON)
        for y in (-.34, .34):
            m.lathe([(0, 0), (.125, 0), (.125, .16), (0, .16)], 10, STEEL, turned("X", (.312 if s > 0 else -.472, y, up + .19)))
    return m


def engine():
    m = Model()
    z = LEDGE
    # The hammer's bearing: it takes the blow, so it is the heaviest thing here.
    m.box((4.95, -.66, z), (5.50, .66, z + .12), IRON)
    for y in (-.50, .50):
        m.plate([(4.98, z + .125), (5.46, z + .125), (PIVOT.x + .19, PIVOT.z + .10), (PIVOT.x + .10, PIVOT.z + .24), (PIVOT.x - .10, PIVOT.z + .24), (PIVOT.x - .15, PIVOT.z + .10)], .16, STEEL, Matrix.Translation((0, y + .08, 0)) @ FLAT)
        s = 1 if y > 0 else -1
        m.lathe([(0, 0), (.15, 0), (.15, .06), (0, .06)], 10, BRASS_LIGHT, turned("Y", (PIVOT.x, y + (.085 if s > 0 else -.145), PIVOT.z)))
    m.rod((PIVOT.x, -.41, PIVOT.z), (PIVOT.x, .41, PIVOT.z), .10, 10, IRON)
    # The small cylinder under its tail.
    c = Matrix.Translation(((at(0).x + at(REST).x) / 2, 0, 0))
    m.lathe([(0, z), (.36, z), (.36, z + .08), (.26, z + .08), (.26, z + .52), (.33, z + .52), (.33, z + .60), (.24, z + .60), (.20, z + .44), (0, z + .44)], 14, [IRON, IRON, IRON, STEEL, IRON, IRON, IRON, INKY, INKY], c)
    m.lathe([(.25, z + .26), (.29, z + .26), (.29, z + .33), (.25, z + .33)], 14, BRASS_LIGHT, c, ring=True)
    # The wheel's stand: two iron trestles, as drawn.
    for y in (WHEEL.y - .28, WHEEL.y + .28):
        m.plate([(5.85, z), (6.95, z), (6.95, z + .10), (6.56, WHEEL.z + .14), (6.24, WHEEL.z + .14), (5.85, z + .10)], .10, IRON, Matrix.Translation((0, y + .05, 0)) @ FLAT,
                holes=[[(6.12, z + .16), (6.68, z + .16), (6.48, WHEEL.z - .22), (6.32, WHEEL.z - .22)]])
        m.lathe([(0, 0), (.13, 0), (.13, .05), (0, .05)], 10, BRASS_LIGHT, turned("Y", (WHEEL.x, y + (.055 if y > WHEEL.y else -.105), WHEEL.z)))
    boiler(m, z)
    return m


def boiler(m, z):
    a, R, y0 = z + 1.12, .80, .12
    along = turned("X", (0, y0, a))
    m.lathe([(0, 7.18), (.50, 7.24), (R + .07, 7.34), (R + .07, 7.46), (R, 7.46), (R, 9.70), (R + .07, 9.70), (R + .07, 9.82), (.50, 9.94), (0, 10.0)], 18,
            [STEEL, STEEL, IRON, IRON, STEEL, IRON, IRON, STEEL, STEEL], along)
    for x in (8.22, 9.02):
        m.lathe([(R - .02, x), (R + .035, x), (R + .035, x + .09), (R - .02, x + .09)], 18, BRASS_LIGHT, along, ring=True)
    for i in range(10):                                                        # bolts round both ends
        q = math.tau * (i + .5) / 10
        for x, w in ((7.27, .10), (9.80, .08)):
            m.lathe([(0, x), (.05, x), (.05, x + w), (0, x + w)], 5, RIVET, turned("X", (0, y0 + .70 * math.cos(q), a + .70 * math.sin(q))))
    for x in (7.70, 9.40):                                                     # its two feet
        m.plate([(-.78, z), (.78, z), (.78, z + .11), (.58, a - .40), (-.58, a - .40), (-.78, z + .11)], .24, IRON, Matrix(((0, 0, 1, x - .12), (1, 0, 0, y0), (0, 1, 0, 0), (0, 0, 0, 1))))
    m.lathe([(0, a + .70), (.27, a + .70), (.27, a + 1.02), (.20, a + 1.16), (.07, a + 1.20), (.07, a + 1.42), (0, a + 1.42)], 12, BRASS, Matrix.Translation((7.95, y0, 0)))      # valve
    m.lathe([(0, a + 1.38), (.20, a + 1.38), (.20, a + 1.44), (0, a + 1.44)], 10, BRASS_LIGHT, Matrix.Translation((7.95, y0, 0)))
    m.lathe([(0, a + .70), (.25, a + .70), (.25, a + .92), (.17, a + .96), (.17, a + 1.95), (.23, a + 1.95), (.23, a + 2.10), (.14, a + 2.10), (.14, a + 1.98), (0, a + 1.98)], 12, [IRON] * 7 + [INKY] * 2, Matrix.Translation((8.68, y0, 0)))
    for x, y, h, foot in ((9.32, y0 - .30, a + 1.30, (9.32, y0 - .30, a + .60)), (8.75, y0 - 1.02, a + .28, (8.75, y0 - .60, a + .28))):     # two gauges: a hand, no writing
        m.rod(foot, (x, y, h) if foot[2] != h else (x, y + .02, h), .045, 6, BRASS_LIGHT)
        g = turned("Y", (x, y, h + (.14 if foot[2] != h else 0)))
        m.lathe([(0, -.07), (.20, -.07), (.20, .06), (0, .06)], 14, BRASS_LIGHT, g)
        m.lathe([(0, -.10), (.155, -.10), (.155, -.06), (0, -.06)], 14, "#efe6d2", g)
        c = g @ Vector((0, 0, -.115))
        m.beam(c + Vector((-.03, 0, -.03)), c + Vector((.09, 0, .10)), .025, .025, INKY)
    # Iron pipe to the cylinder, thin brass to the wheel's side. Copper belongs to Doorstep.
    cx = (at(0).x + at(REST).x) / 2
    m.tube([(7.42, y0 + .45, a - .30), (6.85, y0 + .45, a - .30), (6.85, y0 + .45, z + .24), (cx + .05, y0 + .45, z + .24), (cx + .05, .20, z + .24)], .075, 8, IRON, .16, 3)
    m.tube([(9.1, y0 - .72, a - .28), (9.1, y0 - 1.0, a - .28), (7.62, y0 - 1.0, a - .28), (7.62, y0 - .74, a - .28)], .045, 6, BRASS_LIGHT, .12, 2)
    m.lathe([(.20, 10.12), (.25, 10.12), (.25, 10.17), (.20, 10.17)], 14, BRASS_LIGHT, along, ring=True)                                     # hand wheel at the end
    m.rod((9.95, y0, a), (10.20, y0, a), .045, 6, IRON)
    for q in (0, 1, 2):
        w = Vector((0, math.cos(math.pi * q / 3), math.sin(math.pi * q / 3)))
        m.beam(Vector((10.145, y0, a)) - w * .21, Vector((10.145, y0, a)) + w * .21, .035, .035 + .004 * q, BRASS_LIGHT, (1, 0, 0))
    # The pinion that takes the wheel along, on a short shaft out of the boiler's front end.
    p = PINION
    m.rod((p.x, p.y + .10, p.z), (p.x, y0 - .55, p.z), .06, 8, RIVET)
    m.box((p.x - .09, p.y + .17, z), (p.x + .09, p.y + .29, p.z + .12), IRON)


def hammer():
    """Drawn at the blow. A forged arm, bent at the bearing, with an iron block as head."""
    m = Model()
    c = TOUCH + OUT * .62 - PIVOT
    n, side = OUT, Vector((-OUT.z, 0, OUT.x))
    e = [(-.62, .30), (-.50, .40), (.42, .40), (.52, .30), (.52, -.30), (.42, -.40), (-.50, -.40), (-.62, -.30)]                              # the head from the side
    m.plate(e, .86, STEEL, Matrix(((n.x, side.x, 0, c.x), (0, 0, 1, -.43), (n.z, side.z, 0, c.z), (0, 0, 0, 1))))
    way = Vector((-c.x, 0, -c.z)).normalized()
    m.beam(c + way * .20, Vector((0, 0, 0)) + way * .10, .26, .34, IRON, (0, 1, 0))
    m.beam(-TAIL.normalized() * .06, TAIL * .98, .24, .27, IRON, (0, 1, 0))
    m.lathe([(.105, -.17), (.27, -.17), (.27, .17), (.105, .17)], 14, STEEL, turned("Y"), ring=True)
    for s in (-1, 1):                                                          # wedges that hold the head
        m.box((-.10, min(s * .435, s * .47), -.10), (.10, max(s * .435, s * .47), .10), BRASS_LIGHT, Matrix.Translation(c))
    m.lathe([(0, -.19), (.13, -.19), (.13, .19), (0, .19)], 10, STEEL, turned("Y", TAIL))
    return m


def rod():
    m = Model()
    for y in (-.255, .195):
        m.plate([(-.10, -.34), (.10, -.34), (.10, .06), (.05, .11), (-.05, .11), (-.10, .06)], .06, RIVET, Matrix.Translation((0, y + .06, 0)) @ FLAT)
    m.box((-.10, -.255, -.42), (.10, .255, -.345), RIVET)
    m.rod((0, 0, -.42), (0, 0, -1.24), .07, 8, RIVET)
    return m


def wheel():
    m = Model()
    outer = gear(TEETH, MODULE)
    n = 28
    m.plate(outer, .16, STEEL, Matrix.Translation((0, .08, 0)) @ FLAT, holes=[circle(.60, n)])
    for i in range(3):
        w = Vector((math.cos(math.pi * i / 3 + .2), 0, math.sin(math.pi * i / 3 + .2)))
        for s in (-1, 1):
            m.beam(w * s * .10, w * s * .64, .10, .09, IRON, (0, 1, 0))
    m.lathe([(0, -.21), (.15, -.21), (.15, .21), (0, .21)], 12, BRASS_LIGHT, turned("Y"))
    return m


def pinion():
    """Drawn with a gap towards the wheel, when the wheel is at 0."""
    m = Model()
    m.plate(gear(SMALL, MODULE, about=180 / SMALL), .18, IRON, Matrix.Translation((0, .09, 0)) @ FLAT)
    m.lathe([(0, -.16), (.09, -.16), (.09, -.092), (0, -.092)], 10, BRASS_LIGHT, turned("Y"))
    return m


def far_engine():
    m = Model()
    m.box((4.98, -.5, LEDGE), (5.46, .5, PIVOT.z + .2), IRON)
    m.rod((7.2, .12, LEDGE + 1.12), (10, .12, LEDGE + 1.12), .84, 8, STEEL)
    m.box((7.55, -.6, LEDGE), (9.55, .8, LEDGE + .6), IRON)
    m.rod((8.68, .12, LEDGE + 1.8), (8.68, .12, LEDGE + 3.2), .2, 6, IRON)
    m.rod((WHEEL.x, WHEEL.y - .1, WHEEL.z), (WHEEL.x, WHEEL.y + .1, WHEEL.z), WHEEL_R, 10, STEEL)
    return m


def far_hammer():
    m, c = Model(), TOUCH + OUT * .62 - PIVOT
    m.beam(c - OUT * .62, c + OUT * .52, .86, .8, STEEL, (0, 1, 0))
    m.beam(c, TAIL, .28, .36, IRON, (0, 1, 0))
    return m


if __name__ == "__main__":
    save("great_bell", great_bell(), far_great_bell(), PICTURE)
    save("great_bell_runner", runner())
    save("great_bell_engine", engine(), far_engine())
    save("great_hammer", hammer(), far_hammer())
    save("great_hammer_rod", rod())
    save("great_hammer_wheel", wheel())
    save("great_hammer_pinion", pinion())
    q = lambda v: [round(v.x, 3), round(v.z, 3), round(-v.y, 3)]
    print("PLACES", dict(bell=[0, HANG, 0], hammer=q(PIVOT), rod=q(at(REST)), rod_blow=q(at(0)), wheel=q(WHEEL), pinion=q(PINION), pinion_turns=-TEETH / SMALL, rest=REST))
