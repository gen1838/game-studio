"""What stands round every harbour. By props.
Run: PROPS_OUT=<folder> <python with bpy> harbour_things.py     (bell, bell_frame, crane and handle_bell are names that
sky/pieces.json already loads: see wheel.py)

    wind_flag, wind_flag_cloth      mast of 13 m; the cloth's origin is on the mast, 12.3 m up. It flies along +X, so turn
                                    +X into the wind's way.
    deck_lantern                    the lantern of house-final-gemini.png on a post. Origin: on the deck, foot of the post.
                                    The arm reaches along +X, over the deck. Its glass uses the material `lamp`.
    bell_frame, bell                10 m to the beam. The bell hangs from its origin, 9.6 m up. Its rope goes with it.
    handle_bell                     one of the six of Ilka's mother. A cloth under the clapper catches a passing kite's wind.
    crane                           turned and wound by hand. The jib reaches to the front.
    hand_winch, hand_winch_drum     Mind the Goat: no boiler, two wheels for four people. The drum turns round its own Z, its
                                    origin is 1.75 m up. The rope is a loop round a post, so it can run for ever.
Origin of the others: ground, middle. Front -Y.
"""
import random

from kit import *
from house_things import BELL, BELL_IN

BRASS_LIGHT = "#d0b577"
WOODS = ("#8a7358", "#7c6955", "#99815f")
STONES = ("#d5cdb9", "#c4bba6", "#cfc4ab")
FLAT = Matrix.Rotation(math.radians(90), 4, "X")     # a plate made in X and Y now stands in X and Z


def stone(m, at, size, turn, colour, r):
    """A rough block with cut corners."""
    x, y, z = size
    p = [(sx * x * k + r.uniform(-.03, .03), sy * y * k + r.uniform(-.03, .03), h) for h, k in ((-z, .44), (z * .35, .5), (z, .36)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    f = [(3, 2, 1, 0), (8, 9, 10, 11)] + [(k * 4 + i, k * 4 + (i + 1) % 4, k * 4 + 4 + (i + 1) % 4, k * 4 + 4 + i) for k in range(2) for i in range(4)]
    m.part(p, f, colour, (), (), Matrix.Translation(at) @ Matrix.Rotation(math.radians(turn), 4, "Z"))


def pulley(m, at, r, thick, colour=BRASS_LIGHT, axis="Y", sides=14):
    t = thick / 2
    m.lathe([(0, -t), (r + .05, -t), (r - .04, 0), (r + .05, t), (0, t)], sides, colour, turned(axis, at))


# ---- wind flag

CLOTH_AT = 12.3


def wind_flag():
    m, r = Model(), random.Random(4)
    m.rod((0, 0, -1.2), (0, 0, 12.8), .13, 8, WOODS[0], .075)
    m.lathe([(0, 12.72), (.10, 12.76), (.17, 12.92), (.10, 13.08), (0, 13.12)], 8, WOODS[2])
    for z in (12.20, 11.25, 10.28):                    # the cloth is lashed on in three places
        m.lathe([(.05, z - .10), (.15, z - .08), (.15, z + .08), (.05, z + .10)], 8, ROPE, ring=True)
    m.tube([(.0, -.15, 12.3), (.0, -.20, 6.0), (.0, -.21, 1.35)], .028, 4, ROPE)
    m.beam((0, -.10, 1.15), (0, -.24, 1.15), .07, .07, WOODS[1])
    m.beam((0, -.22, .92), (0, -.22, 1.40), .08, .08, WOODS[1], (0, 1, 0))
    for i in range(6):                                 # dry stones hold its foot
        a = math.tau * i / 6 + .3
        stone(m, (math.cos(a) * .47, math.sin(a) * .47, .02), (.60, .46, .34 + .08 * (i % 3)), math.degrees(a) + 90, STONES[i % 3], r)
    return m


def cloth(cuts=20, rows=5, long=9.6):
    """Five sewn bands, honey and cream, ending in two tails. It hangs in soft folds that grow towards the free end."""
    m = Model()
    top = []
    for i in range(cuts + 1):
        u = i / cuts
        for k in range(rows):
            v = 1 - 2 * k / (rows - 1)
            half = 1.02 - .50 * u
            notch = 1.9 * (1 - abs(v)) * max(0.0, (u - .72) / .28)
            x = .10 + long * u - notch - .35 * u * (1 - v) * .5
            fold = math.sin(math.tau * 1.45 * u + .75 * v + .2)
            y = .95 * u ** .75 * fold
            z = -1.06 + half * v - 1.75 * u ** 1.7 + .16 * u * math.sin(math.tau * 1.45 * u + 1.4)
            top.append(Vector((x, y, z)))
    at = lambda i, k: top[i * rows + k]
    points = []
    for side in (.022, -.022):
        for i in range(cuts + 1):
            for k in range(rows):
                along = at(min(i + 1, cuts), k) - at(max(i - 1, 0), k)
                down = at(i, min(k + 1, rows - 1)) - at(i, max(k - 1, 0))
                points.append(at(i, k) + along.cross(down).normalized() * side)
    n = (cuts + 1) * rows
    faces, colours, soft = [], [], set()
    paint = lambda i: CREAM if (i * 5 // cuts) % 2 else HONEY
    q = lambda s, i, k: s * n + i * rows + k
    for i in range(cuts):
        for k in range(rows - 1):
            faces += [(q(0, i, k), q(0, i, k + 1), q(0, i + 1, k + 1), q(0, i + 1, k)), (q(1, i, k), q(1, i + 1, k), q(1, i + 1, k + 1), q(1, i, k + 1))]
            colours += [paint(i)] * 2
        for k, back in ((0, False), (rows - 1, True)):
            f = (q(0, i, k), q(0, i + 1, k), q(1, i + 1, k), q(1, i, k))
            faces.append(tuple(reversed(f)) if back else f)
            colours.append(paint(i))
    for i, back in ((0, True), (cuts, False)):
        for k in range(rows - 1):
            f = (q(0, i, k), q(0, i, k + 1), q(1, i, k + 1), q(1, i, k))
            faces.append(tuple(reversed(f)) if back else f)
            colours.append(paint(min(i, cuts - 1)))
    for s in (0, 1):
        soft |= {(q(s, i, k), q(s, i + 1, k)) for i in range(cuts) for k in range(1, rows - 1)}
        soft |= {(q(s, i, k), q(s, i, k + 1)) for i in range(1, cuts) for k in range(rows - 1)}
    m.part(points, faces, colours, soft)
    return m


def far_cloth():
    return cloth(10, 3)


def far_mast():
    m = Model()
    m.rod((0, 0, -1), (0, 0, 13), .13, 4, WOODS[0])
    return m


# ---- deck lantern

GLASS = "lamp:#f0d9a4"


def hull(m, rings, at, colours):
    """Square rings of (half width, height), one above the other, closed at both ends."""
    p = [(sx * a, sy * a, z) for a, z in rings for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    n = len(rings)
    f, c = [(3, 2, 1, 0), tuple(range(n * 4 - 4, n * 4))], [colours[0], colours[-1]]
    for k in range(n - 1):
        for i in range(4):
            j = (i + 1) % 4
            f.append((k * 4 + i, k * 4 + j, k * 4 + 4 + j, k * 4 + 4 + i))
            c.append(colours[k])
    m.part(p, f, c, (), (), Matrix.Translation(at))


def deck_lantern():
    m = Model()
    m.beam((0, 0, -.55), (0, 0, 3.15), .22, .22, WOODS[1], (0, 1, 0))
    m.box((-.17, -.17, 3.15), (.17, .17, 3.24), WOODS[0])
    m.box((-.19, -.19, .0), (.19, .19, .20), WOODS[0])
    m.beam((-.24, 0, 2.94), (.80, 0, 2.94), .13, .14, WOODS[0])
    m.beam((.07, 0, 2.38), (.52, 0, 2.90), .09, .10, WOODS[0], (0, 1, 0))
    at = (.62, 0, 2.0)
    m.lathe([(.055, -.022), (.10, -.022), (.10, .022), (.055, .022)], 8, IRON, turned("Y", (.62, 0, 2.82)), ring=True)
    hull(m, [(.10, -.09), (.17, .0), (.17, .04)], at, [IRON, IRON])
    hull(m, [(.145, .041), (.20, .47)], at, [GLASS])
    hull(m, [(.27, .471), (.27, .52), (.09, .70), (.09, .75)], at, [IRON] * 3)
    for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1)):  # the four bars that hold the panes
        m.beam((at[0] + sx * .15, sy * .15, 2.03), (at[0] + sx * .205, sy * .205, 2.48), .045, .045, IRON, (0, 1, 0))
    return m


def far_lantern():
    m = Model()
    m.beam((0, 0, -.5), (0, 0, 3.2), .22, .22, WOODS[1], (0, 1, 0))
    hull(m, [(.15, 1.95), (.20, 2.47)], (.62, 0, 0), [GLASS])
    hull(m, [(.27, 2.471), (.08, 2.80)], (.62, 0, 0), [IRON])
    return m


# ---- harbour bell

def bell_shape(m, k, sides, band=True):
    """The house bell's outline, k times its size. The outer side is bright, the inner one dark."""
    o = [(0, -.02), (.10, -.02), (.175, -.075), (.21, -.17), (.215, -.20), (.235, -.40), (.262, -.50), (.335, -.625), (.33, -.665)]
    i = [(.285, -.665), (.215, -.50), (.175, -.33), (.13, -.12), (0, -.12)]
    c = [BELL] * 3 + [other(BELL, 12) if band else BELL] + [BELL, other(BELL, 9), BELL, BELL] + [BELL_IN] * 5
    m.lathe([(x * k, z * k) for x, z in o + i], sides, c, Matrix.Translation((0, 0, 0)))


def bell():
    m = Model()
    k = 5.5
    drop = Matrix.Translation((0, 0, -.42))
    before = len(m.parts)
    bell_shape(m, k, 20)
    m.parts[before:] = [([drop @ p for p in q[0]], *q[1:]) for q in m.parts[before:]]
    m.box((-.75, -.26, -.24), (.75, .26, .16), WOODS[1])             # the headstock, wedged under the beam
    for x in (-.34, .34):                                            # two straps carry the crown
        m.box((x - .09, -.32, -.58), (x + .09, .32, -.02), IRON)
    for s in (-1, 1):                                                # the eye that holds the clapper, under the crown
        m.box((s * .15 - .04, -.12, -1.42), (s * .15 + .04, .12, -1.0), IRON)
    return m


CLAPPER_AT = -1.30                                                   # the clapper turns here, under the bell's hanging point


def bell_clapper():
    """Its own pivot, so that it can strike. clapper_check.py says at which angle."""
    m = Model()
    m.rod((-.24, 0, 0), (.24, 0, 0), .07, 8, IRON)
    m.rod((0, 0, 0), (0, 0, -2.40), .085, 6, IRON)
    m.lathe([(0, -2.10), (.24, -2.21), (.42, -2.55), (.30, -2.89), (0, -3.01)], 12, IRON)
    m.rod((0, 0, -2.95), (0, 0, -3.27), .06, 6, IRON)
    return m


def bell_rope():
    """Hangs straight down from the clapper's end into a ringer's hands. Origin: its upper end."""
    m = Model()
    m.lathe([(0, .08), (.13, .02), (.13, -.16), (0, -.24)], 8, other(ROPE, 14))
    m.tube([(0, 0, -.05), (.02, 0, -1.8), (-.03, 0, -3.5)], .055, 6, ROPE)
    m.lathe([(0, -2.98), (.10, -3.03), (.11, -3.48), (.06, -3.65), (0, -3.65)], 8, other(ROPE, 14))
    return m


def far_bell():
    m = Model()
    m.lathe([(0, -.4), (1.0, -.7), (1.3, -2.6), (1.85, -4.0), (0, -4.05)], 8, BELL)
    return m


def thatch(m, half_long, eave, ridge, thick, r, stations=14):
    """One thick shape over a ridge along X, with a ragged lower edge. eave, ridge: (distance from the middle, height)."""
    (ey, ez), (_, rz) = eave, ridge
    p, f, c, soft = [], [], [], set()
    for i in range(stations + 1):
        x = -half_long + 2 * half_long * i / stations
        rag = [(.30 if (i + s) % 3 == 0 else .0) + r.uniform(-.05, .08) for s in (0, 1)]
        out = [(-ey - .10 * rag[0], ez - rag[0]), (-ey * .52, ez + (rz - ez) * .56), (-.30, rz - .06), (.30, rz - .06), (ey * .52, ez + (rz - ez) * .56), (ey + .10 * rag[1], ez - rag[1])]
        ins = [(ey - .22, ez - .30), (.0, rz - thick - .35), (-ey + .22, ez - .30)]
        p += [(x + (r.uniform(-.06, .06) if 0 < i < stations else 0), y, z) for y, z in out + ins]
    n = 9
    for i in range(stations):
        for k in range(n):
            j = (k + 1) % n
            f.append((i * n + k, i * n + j, i * n + n + j, i * n + n + k))
            c.append("roof:#ffffff" if k < 5 else "roof:#c9b48a")
            soft.add((i * n + k, i * n + n + k)) if k in (1, 2, 3, 4) else None
            if i:
                soft.add((i * n + k, i * n + j))
    for i, back in ((0, True), (stations, False)):
        for face in ((0, 1, 7, 8), (1, 2, 3, 4, 7), (4, 5, 6, 7)):
            q = tuple(i * n + k for k in face)
            f.append(tuple(reversed(q)) if back else q)
            c.append("roof:#e9d9b8")
    m.part(p, f, c, soft)


def bell_frame():
    m, r = Model(), random.Random(9)
    for s in (-1, 1):
        m.beam((s * 3.85, 0, -2.5), (s * 2.65, 0, 10.0), .66, .66, WOODS[1], (0, 1, 0))
        for d, shade in ((-1, 0), (1, 0)):
            m.beam((s * 3.45, d * 3.1, -2.5), (s * 2.88, d * .30, 7.4), .42, .42, WOODS[shade], (1, 0, 0))
        m.beam((s * 3.32, -2.05, 1.45), (s * 3.32, 2.05, 1.45), .34, .30, WOODS[2])
        m.beam((s * 2.95, 0, 7.6), (s * 1.62, 0, 9.55), .34, .34, WOODS[0], (0, 1, 0))
        # Its roof stands on two short posts over the beam.
        m.beam((s * 3.5, 0, 10.3), (s * 3.5, 0, 12.5), .36, .36, WOODS[1], (0, 1, 0))
        for d in (-1, 1):
            m.beam((s * 3.5, d * .1, 10.75), (s * 3.5, d * 1.75, 11.25), .24, .24, WOODS[0])
    m.beam((-4.6, 0, 10.18), (4.6, 0, 10.18), .74, .72, WOODS[0])
    m.beam((-3.75, .52, 4.1), (3.75, .52, 4.1), .36, .40, WOODS[2])   # behind the posts, clear of the rope
    for s in (-1, 1):                                  # pegs, where the timbers cross
        for x, z in ((2.72, 9.95), (3.21, 4.1)):
            m.rod((s * x, -.46, z), (s * x, .46 if z > 9 else .80, z), .085, 6, "#c9b48a")
    thatch(m, 5.0, (2.45, 11.0), (0, 13.15), .45, r)
    for x in (-2.9, .1, 3.0):                          # ropes with stones, as on every roof in the wind
        m.tube([(x, -2.62, 9.95), (x, -2.62, 10.98), (x, -1.32, 12.36), (x, -.32, 13.18), (x, .32, 13.18), (x, 1.32, 12.36), (x, 2.62, 10.98), (x, 2.62, 9.95)], .06, 5, ROPE)
        for d in (-1, 1):
            stone(m, (x, d * 2.62, 9.72), (.46, .42, .28), 20 * d + 30 * x, STONES[1], r)
    return m


def far_frame():
    m = Model()
    for s in (-1, 1):
        m.beam((s * 3.85, 0, -2.5), (s * 2.65, 0, 12.0), .62, .62, WOODS[1], (0, 1, 0))
        for d in (-1, 1):
            m.beam((s * 3.45, d * 3.1, -2.5), (s * 2.88, 0, 7.4), .42, .42, WOODS[0], (1, 0, 0))
    m.beam((-4.6, 0, 10.18), (4.6, 0, 10.18), .7, .7, WOODS[0])
    m.plate([(-2.55, 10.75), (2.55, 10.75), (0, 13.15)], 10, "roof:#ffffff", Matrix(((0, 0, 1, -5), (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1))))
    return m


# ---- the six bells

def handle_bell():
    m = Model()
    k = 2.55
    drop = Matrix.Translation((0, 0, -.24))
    bell_shape(m, k, 16)
    # Slimmer than a harbour bell, so that six notes look like one family with another maker.
    m.parts = [([Vector((p.x * .88, p.y * .88, p.z * 1.06)) + drop.translation for p in q[0]], *q[1:]) for q in m.parts]
    m.box((-.34, -.13, -.20), (.34, .13, .10), WOODS[1])
    m.lathe([(.10, -.045), (.19, -.045), (.19, .045), (.10, .045)], 10, IRON, turned("Y", (0, 0, -.26)), ring=True)
    # A row of leaves round the shoulder: raised diamonds from her mould.
    for i in range(8):
        a = math.tau * (i + .5) / 8
        at = Vector((math.cos(a), math.sin(a), 0)) * .505 + Vector((0, 0, -1.02))
        m.lathe([(0, -.03), (.105, -.03), (.075, .03), (0, .03)], 4, BRASS_LIGHT, turned((math.cos(a), math.sin(a), .1), at))
    for s in (-1, 1):                                  # the eye for the clapper, under the crown
        m.box((s * .065 - .02, -.05, -.74), (s * .065 + .02, .05, -.52), IRON)
    return m


HANDLE_CLAPPER_AT = -.70


def handle_bell_clapper():
    """Clapper and cloth in one: a kite that brushes past pulls the cloth, and the bell sounds. See clapper_check.py."""
    m = Model()
    m.rod((-.11, 0, -.7), (.11, 0, -.7), .028, 6, IRON)
    m.rod((0, 0, -.7), (0, 0, -1.95), .035, 6, IRON)
    m.lathe([(0, -1.72), (.10, -1.78), (.145, -1.92), (.10, -2.06), (0, -2.12)], 8, IRON)
    m.tube([(0, 0, -2.08), (0, 0, -2.40)], .02, 5, ROPE)
    # The cloth: a cream tail, bent by the wind.
    p = [(-.20, 0, -2.38), (.20, 0, -2.38), (.27, .05, -2.80), (.17, .22, -3.20), (.06, .16, -3.05), (-.10, .24, -3.24), (-.19, .06, -2.80)]
    q = [(x, y + .03, z) for x, y, z in p]
    f = [(0, 1, 2, 6), (6, 2, 4), (2, 3, 4), (6, 4, 5)]
    n = len(p)
    m.part(p + q, f + [tuple(i + n for i in reversed(t)) for t in f] + [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)], CREAM, [(2, 6), (2, 4), (4, 6), (2 + n, 6 + n), (2 + n, 4 + n), (4 + n, 6 + n)])
    m.parts = [([p - Vector((0, 0, HANDLE_CLAPPER_AT)) for p in q[0]], *q[1:]) for q in m.parts]
    return m


def far_handle_bell():
    m = Model()
    m.lathe([(0, -.25), (.45, -.45), (.58, -1.4), (.76, -2.05), (0, -2.1)], 8, BELL)
    return m


# ---- crane

def crane():
    m, r = Model(), random.Random(3)
    high, tip, back = 8.9, -6.35, 1.55
    # A foot like a cross, held down by stones.
    m.box((-1.0, -.22, -.9), (1.0, .22, .26), WOODS[0])
    m.beam((0, -1.5, .06), (0, 1.9, .06), .44, .36, WOODS[2])
    for s in (-1, 1):
        m.beam((s * .86, 0, .2), (s * .18, 0, 1.9), .22, .22, WOODS[0], (0, 1, 0))
        stone(m, (s * .62, .95, .22), (.70, .62, .34), 12 * s, STONES[s], r)
    m.beam((0, 0, -1), (0, 0, high + .9), .50, .50, WOODS[1], (0, 1, 0))
    m.box((-.32, -.32, high + .9), (.32, .32, high + 1.02), WOODS[0])
    m.lathe([(0, 2.35), (.40, 2.35), (.40, 2.60), (0, 2.60)], 12, IRON)        # the collar on which it turns
    # Two beams with the wheels between them.
    for s in (-1, 1):
        m.beam((s * .34, back + .45, high - .12), (s * .34, tip - .4, high + .62), .17, .40, WOODS[0])
        m.beam((s * .36, 0, high * .50), (s * .36, tip * .62, high + .22), .17, .26, WOODS[2], (0, 1, 0))
    slope = lambda y: high + .06 + .74 * (back + .45 - y) / (back + .85 - tip) - .18
    fore, aft = Vector((0, tip, slope(tip) + .05)), Vector((0, back, slope(back) + .05))
    for at in (fore, aft):
        pulley(m, at, .42, .22, axis="X")
        m.rod(at - Vector((.50, 0, 0)), at + Vector((.50, 0, 0)), .075, 6, IRON)
    m.beam((-.42, -2.9, slope(-2.9) + .1), (.42, -2.9, slope(-2.9) + .1), .22, .22, WOODS[1])
    # The windlass behind the mast: two cranks, so two people can lift.
    axle = Vector((0, .72, 1.35))
    for s in (-1, 1):
        m.beam((s * .62, -.05, 1.95), (s * .62, 1.0, 1.25), .13, .24, WOODS[0])
        m.beam((s * .62, .72, 1.30), (s * .62, .72, .20), .15, .15, WOODS[0], (0, 1, 0))
        m.rod(axle + Vector((s * .6, 0, 0)), axle + Vector((s * .92, 0, 0)), .05, 6, IRON)
        end = axle + Vector((s * .90, .34 * s, .22))
        m.beam(axle + Vector((s * .90, 0, 0)), end, .07, .08, IRON, (1, 0, 0))
        m.rod(end - Vector((s * .02, 0, 0)), end + Vector((s * .34, 0, 0)), .05, 6, WOODS[2])
    m.box((-.32, -.05, 1.76), (.32, .25, 1.96), WOODS[0])
    turns = 6
    m.lathe([(0, -.44)] + [(.25, -.44 + .88 * i / turns) for i in range(turns + 1)] + [(0, .44)], 12, [ROPE] + [ROPE if i % 2 else other(ROPE, 9) for i in range(turns)] + [ROPE], turned("X", axle))
    for s in (-1, 1):
        m.lathe([(0, 0), (.38, 0), (.38, .09), (0, .09)], 12, WOODS[1], turned("X", axle + Vector((s * .50 - .045, 0, 0))))
    # The rope: up the back, along the jib, down to the hook.
    line = .05
    up = Vector((0, -math.cos(.09), math.sin(.09)))
    lift = Vector((0, math.sin(.09), math.cos(.09)))
    ring = .38 + line
    m.tube([axle + Vector((0, .25 + line, 0)), aft + Vector((0, ring, 0)), aft + Vector((0, ring * .7, ring * .7)), aft + lift * ring,
            fore + lift * ring, fore + Vector((0, -ring * .7, ring * .7)), fore + Vector((0, -ring, 0)), (0, tip - ring, 3.55)], line, 5, ROPE)
    load = Vector((0, tip - ring, 0))
    m.lathe([(0, 3.62), (.13, 3.55), (.15, 3.32), (.08, 3.18), (0, 3.18)], 8, IRON, Matrix.Translation(load))
    m.tube([load + Vector(q) for q in ((0, 0, 3.22), (.10, 0, 3.08), (.08, 0, 2.93), (-.06, 0, 2.90), (-.12, 0, 3.02))], .04, 5, IRON)
    # Three sacks in a sling: grain, because that is what every island has to fetch.
    for x, y, z, turn in ((-.42, .05, 1.42, 6), (.42, -.05, 1.45, -8), (.02, .0, 2.02, 90)):
        place = Matrix.Translation(load + Vector((x, y, z))) @ Matrix.Rotation(math.radians(turn), 4, "Z") @ Matrix.Rotation(math.radians(90), 4, "X") @ Matrix.Diagonal((.95, .72, 1, 1))
        m.lathe([(0, -.72), (.12, -.70), (.36, -.55), (.44, -.1), (.42, .32), (.24, .60), (.10, .66), (.17, .78), (0, .80)], 10, "#d9c9a0" if turn != 90 else "#cbb98d", place, soft_all=True)
    for s in (-1, 1):
        m.tube([load + Vector(q) for q in ((0, 0, 2.95), (s * .55, s * .18, 2.25), (s * .92, s * .18, 1.40), (s * .30, s * .18, 1.00), (-s * .30, s * .18, 1.00))], .035, 4, ROPE)
    return m


def far_crane():
    m = Model()
    m.beam((0, 0, -1), (0, 0, 9.9), .5, .5, WOODS[1], (0, 1, 0))
    m.beam((0, 2.0, 8.8), (0, -6.75, 9.5), .7, .4, WOODS[0])
    m.beam((0, 0, 4.4), (0, -3.9, 9.1), .3, .3, WOODS[2], (0, 1, 0))
    m.beam((0, -6.78, 9.3), (0, -6.78, 2.4), .1, .1, ROPE, (0, 1, 0))
    m.box((-.8, -7.2, 1.0), (.8, -6.3, 2.4), "#d9c9a0")
    return m


# ---- hand winch

AXLE = 1.75
POST = Vector((5.2, 0, 1.30))
ROPE_AT = .52


def hand_winch():
    m, r = Model(), random.Random(6)
    for y in (-1.15, 1.15):
        for s in (-1, 1):
            m.beam((s * 1.15, y, .10), (s * .10, y, 2.05), .24, .26, WOODS[1], (0, 1, 0))
        m.beam((-1.45, y, .02), (1.75, y, .02), .34, .40, WOODS[0])
        m.box((-.34, y - .16, 1.50), (.34, y + .16, 2.14), WOODS[0])
        m.beam((-.72, y, .86), (.72, y, .86), .16, .18, WOODS[2])
    for x in (-1.25, 1.35):
        m.beam((x, -1.5, -.12), (x, 1.5, -.12), .30, .30, WOODS[2])
    for i, (x, y) in enumerate(((-1.25, -.72), (-1.22, .05), (-1.27, .74))):    # what holds it down
        stone(m, (x, y, .22), (.66, .70, .32), 8 * i, STONES[i], r)
    m.rod((0, -1.36, AXLE), (0, 1.36, AXLE), .10, 8, IRON)
    # The post at the edge, round which the rope comes back.
    for s in (-1, 1):
        m.beam((POST.x, s * .24, -1.4), (POST.x, s * .24, 1.75), .22, .15, WOODS[1], (0, 1, 0))
        m.beam((POST.x - 1.2, s * .24, .0), (POST.x - .05, s * .24, 1.05), .14, .15, WOODS[0], (0, 1, 0))
    m.box((POST.x - .18, -.38, 1.75), (POST.x + .18, .38, 1.90), WOODS[0])
    pulley(m, POST, .36, .20)
    m.rod(POST - Vector((0, .38, 0)), POST + Vector((0, .38, 0)), .06, 6, IRON)
    line = .045
    big, small = ROPE_AT + line, .32 + line
    hub = Vector((0, 0, AXLE))
    d = POST - hub
    way, long = math.atan2(d.z, d.x), d.length
    spot = {}
    for side in (-1, 1):
        n = way + side * math.acos((big - small) / long)
        o = Vector((math.cos(n), 0, math.sin(n)))
        spot[side] = (hub + o * big, POST + o * small, n)
    arc = [POST + Vector((math.cos(a), 0, math.sin(a))) * small for a in [spot[1][2] + (spot[-1][2] - spot[1][2]) * k / 5 for k in range(6)]]
    m.tube([spot[1][0], *arc, spot[-1][0]], line, 5, ROPE)
    return m


def hand_drum():
    """Origin: on the axle, middle of the drum."""
    m = Model()
    turns = 9
    lo, hi = -.82, .82
    m.lathe([(0, lo)] + [(ROPE_AT, lo + (hi - lo) * i / turns) for i in range(turns + 1)] + [(0, hi)], 14, [ROPE] + [ROPE if i % 2 else other(ROPE, 9) for i in range(turns)] + [ROPE], turned("Y"))
    for y in (lo - .13, hi):
        m.boards(.74, .13, WOODS, Matrix.Translation((0, y + .13, 0)) @ FLAT)
    for s in (-1, 1):
        y = s * 1.58
        m.lathe([(0, -.17), (.24, -.17), (.24, .17), (0, .17)], 12, BRASS_LIGHT, turned("Y", (0, y, 0)))
        for i in range(8):                             # each spoke goes through the rim and ends in a handle
            a = math.tau * (i + (.5 if s > 0 else 0)) / 8
            o = Vector((math.cos(a), 0, math.sin(a)))
            m.rod(o * .18 + Vector((0, y, 0)), o * 1.42 + Vector((0, y, 0)), .055, 6, WOODS[2])
            m.rod(o * 1.16 + Vector((0, y, 0)), o * 1.45 + Vector((0, y, 0)), .062, 6, WOODS[0], .075)
        n = 16                                         # the rim, from four sawn pieces
        m.lathe([(.98, -.07), (1.14, -.07), (1.14, .07), (.98, .07)], n, WOODS[1], turned("Y", (0, y, 0)), ring=True)
        for i in range(4):
            a = math.tau * (i + .25) / 4 + (.2 if s > 0 else 0)
            m.beam(Vector((math.cos(a - .13) * 1.06, y, math.sin(a - .13) * 1.06)), Vector((math.cos(a + .13) * 1.06, y, math.sin(a + .13) * 1.06)), .19, .20, WOODS[2], (0, 1, 0))
    return m


def far_hand_winch():
    m = Model()
    for y in (-1.15, 1.15):
        m.plate([(-1.3, 0), (1.3, 0), (.2, 2.1), (-.2, 2.1)], .24, WOODS[1], Matrix.Translation((0, y + .12, 0)) @ FLAT)
    m.beam((5.2, 0, -1.4), (5.2, 0, 1.9), .3, .6, WOODS[1], (0, 1, 0))
    m.beam((0, 0, 2.2), (5.2, 0, 1.6), .08, .08, ROPE)
    return m


def far_hand_drum():
    m = Model()
    m.lathe([(0, -.9), (.6, -.9), (.6, .9), (0, .9)], 6, ROPE, turned("Y"))
    for y in (-1.58, 1.58):
        m.lathe([(.98, -.07), (1.2, -.07), (1.2, .07), (.98, .07)], 8, WOODS[1], turned("Y", (0, y, 0)), ring=True)
        for i in range(4):
            a = math.tau * i / 8
            o = Vector((math.cos(a), 0, math.sin(a))) * 1.4
            m.rod(Vector((0, y, 0)) - o, Vector((0, y, 0)) + o, .06, 3, WOODS[2])
    return m


def save(name, near, far=None):
    start()
    near.object(name)
    if far:
        far.object("far_" + name)
    export(name + ".glb")


if __name__ == "__main__":
    assert os.environ.get("PROPS_OUT"), "set PROPS_OUT to a folder outside kitewake/props"
    save("wind_flag", wind_flag(), far_mast())
    save("wind_flag_cloth", cloth(), far_cloth())
    save("deck_lantern", deck_lantern(), far_lantern())
    save("bell", bell(), far_bell())
    save("bell_clapper", bell_clapper())
    save("bell_rope", bell_rope())
    save("bell_frame", bell_frame(), far_frame())
    save("handle_bell", handle_bell(), far_handle_bell())
    save("handle_bell_clapper", handle_bell_clapper())
    save("crane", crane(), far_crane())
    save("hand_winch", hand_winch(), far_hand_winch())
    save("hand_winch_drum", hand_drum(), far_hand_drum())
