"""Everything loose round the dyers' house of Sunday. From new-designs/house-sunday-gemini.jpg, by props.
Run: PROPS_OUT=<folder> <python with bpy> sunday_things.py

    sunday_yard        what always stands there, joined: one draw
    sunday_yard_life   the vegetables of the bed, with their canes
    sunday_cloth       dyed cloth on both drying frames. Its object hangs in the frame's own axes, +X down, so that `wave` moves it
    sunday_yard_empty  dry stalks for the bed, in place of the vegetables
    sunday_row_a to c  three arrangements for the row houses, without people. Origin: ground, at the wall, which is behind (+Y)
The first four have the origin of sunday_house. Places are read from MARKS in the house builder's sunday.py: if they move, run this again.
"""
import ast
import random
from kit import *

HOUSE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../project/environment/kitewake/sunday-house/sunday.py")
WOOD, WOOD_D, WOOD_L = "#8d7c68", "#776755", "#a2917b"
WOODS = (WOOD, WOOD_L, "#978671")
IRON = "#565a5e"
SOIL, SOIL_2 = "#54443b", "#614f43"
LEAF, LEAF_D, LEAF_L = "#6f9455", "#587c4b", "#86a763"
CABBAGE, CABBAGE_L = "#6a9470", "#8bb086"
FRUIT = "#d98a45"                                      # not red: red means danger
WEED = "#7f8c55"
DRY, DRY_D = "#a5946f", "#87775a"
DYES = ("#7d5b88", "#c99a52", "#bb8b98", "#5f7b93")    # plum, ochre, rose, blue: the colours of the three doors and the island
AT = lambda x, y, z: Matrix.Translation((x, y, z))
TURN = lambda degrees: Matrix.Rotation(math.radians(degrees), 4, "Z")


def marks():
    known = {}
    for node in ast.parse(open(HOUSE).read()).body:
        if not isinstance(node, ast.Assign):
            continue
        names = [t.id for t in node.targets if isinstance(t, ast.Name)] or [e.id for t in node.targets if isinstance(t, ast.Tuple) for e in t.elts if isinstance(e, ast.Name)]
        if set(names) & {"W", "XR", "ORIGIN", "CH", "MARKS"}:
            exec(compile(ast.Module([node], []), HOUSE, "exec"), known)
    return {n: (Vector(p), t, size) for n, p, t, size, _ in known["MARKS"]}, known["ORIGIN"]


# ---- parts

def planks(m, x0, x1, y0, y1, z0, z1, count, place, shift=0):
    for k in range(count):
        a, b = y0 + (y1 - y0) * k / count, y0 + (y1 - y0) * (k + 1) / count
        m.box((x0 + .018 * (k % 2), a + .004, z0), (x1 - .014 * ((k + 1) % 2), b - .004, z1), WOODS[(k + shift) % 3], place)


def stick(m, place, a, b, wide, colour, up=(0, 1, 0)):
    a, b = place @ Vector(a), place @ Vector(b)
    m.beam(a, b, wide, wide, colour, place.to_3x3() @ Vector(up))


def leaf(m, place, a, tilt, long, wide, colour, droop=.25, at=(0, 0, 0)):
    """One closed leaf with a ridge. a: which way it points; tilt: how steep it starts, in radians."""
    o = Vector((math.cos(a), math.sin(a), 0))
    side = Vector((-o.y, o.x, 0))
    way = o * math.cos(tilt) + Vector((0, 0, math.sin(tilt)))
    base, mid = Vector(at), Vector(at) + way * long * .55
    tip = Vector(at) + way * long - Vector((0, 0, long * droop))
    over = side.cross(way).normalized() * (-1 if side.cross(way).z < 0 else 1)
    p = [base, mid + side * wide / 2 + over * wide * .16, tip, mid - side * wide / 2 + over * wide * .16, mid, mid - over * .018]
    m.part(p, [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4), (1, 0, 5), (2, 1, 5), (3, 2, 5), (0, 3, 5)], colour, [(1, 4), (3, 4), (0, 5), (1, 5), (2, 5), (3, 5)], place=place)


def broad(m, place, a, tilt, curl, long, wide, colour, at, back=None):
    """A round leaf that bends on its way: curl above 0 closes like a cabbage, below 0 hangs over. Closed, with a rib."""
    o, side = Vector((math.cos(a), math.sin(a), 0)), Vector((-math.sin(a), math.cos(a), 0))
    p, here, was = [], Vector(at), 0.0
    for t, half in ((0, .16), (.42, .46), (.80, .40), (1, 0)):
        angle = tilt + curl * t
        here = here + (o * math.cos(angle) + Vector((0, 0, math.sin(angle)))) * long * (t - was)
        up = Vector((0, 0, math.cos(angle))) - o * math.sin(angle)
        was = t
        if half:
            p += [here - side * half * wide + up * wide * .13, here, here + side * half * wide + up * wide * .13, here - up * .022]
        else:
            p.append(here)
    f, c, soft = [(0, 1, 3), (1, 2, 3)], [colour] * 2, []
    under = back or colour
    for k in (0, 4):
        f += [(k, k + 4, k + 5, k + 1), (k + 1, k + 5, k + 6, k + 2), (k, k + 3, k + 7, k + 4), (k + 3, k + 2, k + 6, k + 7)]
        c += [colour, colour, under, under]
        soft += [(k + 4, k + 5), (k + 5, k + 6), (k + 4, k + 7), (k + 7, k + 6), (k + 3, k + 7)]
    f += [(8, 12, 9), (9, 12, 10), (8, 11, 12), (11, 10, 12)]
    c += [colour, colour, under, under]
    m.part(p, f, c, soft + [(11, 12), (0, 3), (3, 2)], place=place)


def bench(m, place, w=1.0):
    planks(m, -w, w, -.25, .25, .47, .55, 2, place)
    for s in (-1, 1):
        e = w - .26
        p = [(s * e - .04, -.19, .468), (s * e + .04, -.19, .468), (s * e + .04, .19, .468), (s * e - .04, .19, .468)]
        q = [(s * (e + .18) - .04, -.25, -.25), (s * (e + .18) + .04, -.25, -.25), (s * (e + .18) + .04, .24, -.25), (s * (e + .18) - .04, .24, -.25)]
        m.part([Vector(v) for v in p + q], [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], WOOD_D, place=place)


def step_box(m, place):
    """Two steps; the lower one looks away from the wall."""
    for y0, y1, z0, h in ((-.03, .45, -.2, .50), (-.44, -.04, -.2, .26)):
        m.box((-.56, y0, z0), (.56, y1, h - .055), WOOD_D if h > .3 else WOOD, place)
        planks(m, -.60, .60, y0 - .035, y1 + (.02 if h > .3 else 0), h - .052, h, 2, place, h > .3)


def tub(m, place, high, r, seed, weeds=True):
    n = 16
    o = [(r * .84, -.1), (r * .86, .02), (r, high), (r - .055, high), (r - .075, high * .68)]
    p = [Vector((q * math.cos(math.tau * i / n), q * math.sin(math.tau * i / n), z)) for q, z in o for i in range(n)]
    f, c, soft = [], [], []
    for k in range(4):
        for i in range(n):
            e = (i + 1) % n
            f.append((k * n + i, k * n + e, (k + 1) * n + e, (k + 1) * n + i))
            c.append(WOOD_D if k in (0, 3) else (WOOD_L if k == 2 else (WOOD, WOODS[2], other(WOOD, 4))[(i * 2 + i // 5) % 3]))
            if k in (0, 3):
                soft.append((k * n + i, (k + 1) * n + i))
        if k == 0:
            soft += [(n + i, n + (i + 1) % n) for i in range(n)]
    f += [tuple(range(n))[::-1], tuple(4 * n + i for i in range(n))]
    m.part(p, f, c + [WOOD_D, WEED if weeds else SOIL], soft, place=place)      # the edges between the staves are inked
    for z in (.17, .73):
        k = r * (.86 + .14 * z)
        m.lathe([(k - .02, high * z - .028), (k + .012, high * z - .028), (k + .016, high * z + .028), (k - .02, high * z + .028)], n, IRON, place, ring=True)
    dice = random.Random(seed)
    for k in range(17 if weeds else 0):
        a, q = math.tau * k * .382, r * .74 * math.sqrt((k + .5) / 17)
        foot = (q * math.cos(a), q * math.sin(a), high * .68 - .015)
        leaf(m, place, a + dice.uniform(-.7, .7), dice.uniform(.9, 1.35), dice.uniform(.22, .40), .062, (WEED, LEAF, LEAF_L)[k % 3], .18, foot)


def bed(m, place, w=1.5, d=1.0, h=.30):
    """Boards round dug earth, a post at each corner and in the middle of each long side."""
    for s in (-1, 1):
        m.box((-w + .05, s * (d - .035) - .035, -.2), (w - .05, s * (d - .035) + .035, h - .03), WOODS[s], place)
        m.box((s * (w - .035) - .035, -d + .08, -.2), (s * (w - .035) + .035, d - .08, h - .035), WOODS[-s], place)
        for x in (-w + .04, 0, w - .04):
            y = s * (d - .04 if x else d + .035)
            m.box((x - .06, y - .06, -.25), (x + .06, y + .06, h + (.02 if x else -.01)), WOOD_L, place)
    # The earth lies in four low ridges.
    e, rows = d - .075, 4
    o = [(-e, -.1)]
    for k in range(rows):
        a = -e + 2 * e * k / rows
        o += [(a + .001 if k else a, h - .13), (a + e / rows * .7, h - .07), (a + e / rows * 1.3, h - .07)]
    o += [(e, h - .13), (e, -.1)]
    m.plate(o, 2 * w - .15, SOIL, place @ AT(-w + .075, 0, 0) @ ACROSS, soft_round=50)


ACROSS = Matrix(((0, 0, 1, 0), (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1)))   # an outline of (y, z), pushed along x


def frame_1(m, place):
    """Two posts with cross arms, two long poles on them."""
    for s in (-1, 1):
        x = s * 1.70
        m.beam(place @ Vector((x, 0, -.4)), place @ Vector((x, 0, 2.20)), .13, .13, WOOD, place.to_3x3() @ Vector((0, 1, 0)))
        m.box((x - .045 + .10 * s, -.45, 1.86), (x + .045 + .10 * s, .45, 1.96), WOOD_L, place)
        for t in (-1, 1):
            stick(m, place, (x + .098 * s, t * .02, 1.50), (x + .098 * s, t * .33, 1.90), .065, WOOD_D, (1, 0, 0))
            m.box((x - .022 + .10 * s, t * .425 - .02, 1.94), (x + .022 + .10 * s, t * .425 + .02, 2.07), WOOD_D, place)
        stick(m, place, (x, -.03, 1.02), (x, -.66, -.2), .085, WOOD_D, (1, 0, 0))
    for t in (-1, 1):
        a, b = place @ Vector((-1.92, t * FRAME_1[0], FRAME_1[1])), place @ Vector((1.92, t * FRAME_1[0] * .94, FRAME_1[1]))
        m.rod(a, b, .038, 7, WOOD_L)


FRAME_1 = (.34, 1.997)                                 # where the poles lie: out, up
FRAME_2 = (0, 2.21)


def frame_2(m, place):
    for s, top in ((-1, 2.30), (1, 2.40)):
        m.beam(place @ Vector((s * .92, 0, -.4)), place @ Vector((s * .92, 0, top)), .125, .125, (WOOD, WOOD_L)[s > 0], place.to_3x3() @ Vector((0, 1, 0)))
    m.rod(place @ Vector((-1.14, 0, FRAME_2[1])), place @ Vector((1.16, 0, FRAME_2[1])), .042, 7, WOOD_L)
    stick(m, place, (.95, 0, .95), (1.42, 0, -.2), .085, WOOD_D)
    for x, z in ((.66, 1.92), (.74, 2.0)):              # ends of line that were never taken down
        m.tube([place @ Vector(v) for v in ((x, -.050, 2.225), (x + .01, -.056, 2.1), (x, -.05, z))], .011, 4, "#c9bfa8")


def fence(m, place, high, rails):
    for x in (-.55, .62):
        m.beam(place @ Vector((x, 0, -.4)), place @ Vector((x + .03, .02, high if x < 0 else high * .95)), .11, .11, WOOD if x < 0 else WOOD_L, place.to_3x3() @ Vector((0, 1, 0)))
    for k, z in enumerate(rails):
        stick(m, place, (-.80, -.075, z - .02), (.84, -.072, z + .045), .072, WOODS[k + 1])


def leaning(m, place):
    """Three boards against the wall behind them."""
    for k, (x, high, lean) in enumerate(((-.19, .95, .02), (.0, .88, .0), (.17, .80, -.05))):
        m.beam(place @ Vector((x, -.36 - .095 * (k == 2), -.05)), place @ Vector((x + lean, -.035 - .095 * (k == 2), high)), .165, .035, WOODS[k], place.to_3x3() @ Vector((0, 1, 0)))


# ---- what grows

def greens(m, place, h=.23):
    dice = random.Random(9)
    for i, (x, y) in enumerate(((-1.03, .56), (-.50, .46), (-.90, .12))):          # leaf plants
        for k in range(8):                             # five round, three upright inside
            out = k < 5
            a = math.tau * (k / 5 if out else k / 3 + .1) + i
            broad(m, place, a, .95 if out else 1.30, -.75 if out else -.25, dice.uniform(.50, .58) if out else dice.uniform(.40, .48), .22 if out else .17, (LEAF, LEAF_L)[k % 2], (x + .03 * math.cos(a), y + .03 * math.sin(a), h - .03), LEAF_D)
    for i, (x, y) in enumerate(((-.08, .16), (-.08, -.45), (-.75, -.42))):         # cabbages: a small heart, leaves closing round it
        r = (.27, .30, .28)[i]
        m.lathe([(0, .06), (r * .42, .10), (r * .56, r * .62), (r * .36, r * .98), (0, r * 1.06)], 7, CABBAGE_L, place @ AT(x, y, h - .03), about=20 * i, soft_all=True)
        for count, tilt, curl, long, wide, colour, q in ((4, .75, 1.35, 1.22, 1.15, CABBAGE_L, .16), (6, .10, 1.05, 1.42, 1.18, CABBAGE, .10)):
            for k in range(count):
                a = math.tau * (k + (.5 if count == 4 else 0)) / count + i * .8 + dice.uniform(-.1, .1)
                broad(m, place, a, tilt, curl, r * long * dice.uniform(.93, 1.06), r * wide, colour, (x + r * q * math.cos(a), y + r * q * math.sin(a), h - .02), LEAF_D if count == 6 else CABBAGE)
    for i, (x, y) in enumerate(((.56, .64), (.60, .12), (.46, -.50), (1.0, -.60))):  # tomatoes on canes
        a, b = Vector((x, y, .10)), Vector((x + dice.uniform(-.03, .03), y + dice.uniform(-.03, .03), 1.36))
        m.rod(place @ a, place @ b, .017, 5, WOOD_L)
        for k in range(14):
            z = .27 + k * .068
            leaf(m, place, 2.4 * k + i, .38, .29 - .010 * k, .17, (LEAF, LEAF_D)[k % 2], .28, (x, y, z))
        for k in range(3):
            q = 2.4 * k + 1.1 + i
            m.lathe([(0, -.042), (.042, -.012), (.040, .022), (0, .036)], 6, (FRUIT, "#e3a55c")[k % 2], place @ AT(x + .085 * math.cos(q), y + .085 * math.sin(q), .42 + .17 * k), soft_all=True)


def stalks(m, place, h=.23, many=9, w=1.2, d=.7):
    """What a winter leaves: broken stalks, leaves on the earth. Low."""
    dice = random.Random(17)
    for k in range(many):
        x, y = -w + 2 * w * (k + .5) / many, (-d, .1, d, -.25)[k % 4] * .92 + dice.uniform(-.08, .08)
        lean = Vector((dice.uniform(-.11, .11), dice.uniform(-.11, .11), dice.uniform(.18, .34)))
        a = Vector((x, y, h - .10))
        bend = a + lean
        m.tube([place @ a, place @ bend, place @ (bend + Vector((lean.x * 1.4 + .08, lean.y * 1.4, -.10)))], .013, 4, (DRY, DRY_D)[k % 2])
        for j in range(2):
            leaf(m, place, dice.uniform(0, 6), -.15, dice.uniform(.15, .22), .07, (DRY_D, DRY)[j], .35, tuple(a + lean * .8))
    for k in range(5):
        leaf(m, place, dice.uniform(0, 6), .05, .20, .10, (DRY, DRY_D)[k % 2], .04, (dice.uniform(-w, w), dice.uniform(-d, d), h + .012))


def hang(m, along, out, up, wide, front, back, colour, seed, turn, top, r):
    """One cloth over a pole. In the axes of the piece: x is down from `top`, z runs along the pole, y is out of the cloth.
    along, out: the cloth's middle on the ground, from the piece's place; turn: of its pole against the first one."""
    dice = random.Random(seed)
    path = [(back * q, -1) for q in (1, .7, .35)] + [(0, a) for a in (-1.0, -.35, .35, 1.0)] + [(front * q, 1) for q in (.2, .4, .6, .8, 1)]
    cols, thick, phase = 6, .016, dice.uniform(0, 6)
    sheets = []
    for skin in (0, thick):
        for down, side in path:
            for i in range(cols):
                u = i / (cols - 1) - .5
                if down == 0:                          # on the pole
                    a = side * math.pi / 2
                    x, y = -math.cos(a) * (r + skin), math.sin(a) * (r + skin)
                else:
                    fold = .055 * min(1, down / .5) * math.sin(u * 11 + phase)
                    x, y = down, side * (r + skin) + fold * (1 if side > 0 else .6) + side * .02 * down
                    if down > .95 * (front if side > 0 else back):
                        x += .035 * math.sin(u * 7 + phase * 2)
                sheets.append((x + top - up, y, u * wide * (1 - .03 * down)))
    n = len(path) * cols
    ca, sa = math.cos(turn), math.sin(turn)
    p = [Vector((x, out + y * ca + z * sa, along + z * ca - y * sa)) for x, y, z in sheets]
    q = lambda s, j, i: s * n + j * cols + i
    f, c = [], []
    for j in range(len(path) - 1):
        for i in range(cols - 1):
            f += [(q(1, j, i), q(1, j, i + 1), q(1, j + 1, i + 1), q(1, j + 1, i)), (q(0, j, i), q(0, j + 1, i), q(0, j + 1, i + 1), q(0, j, i + 1))]
            band = other(colour, 9) if j in (1, len(path) - 3) else colour     # a strip near each hem where the dye took less
            c += [band, colour]
        for i, s in ((0, 1), (cols - 1, 0)):
            one = (q(0, j, i), q(1, j, i), q(1, j + 1, i), q(0, j + 1, i))
            f.append(one if s else one[::-1])
            c.append(colour)
    for i in range(cols - 1):
        for j, s in ((0, 0), (len(path) - 1, 1)):
            one = (q(0, j, i), q(1, j, i), q(1, j, i + 1), q(0, j, i + 1))
            f.append(one if s else one[::-1])
            c.append(colour)
    soft = [tuple((q(s, j, i), q(s, j, i + 1))) for s in (0, 1) for j in range(1, len(path) - 1) for i in range(cols - 1)] + [(q(s, j, i), q(s, j + 1, i)) for s in (0, 1) for j in range(len(path) - 1) for i in range(1, cols - 1)]
    m.part(p, f, c, soft)


def cloth(P, far=False):
    """Returns the model in its own axes, and where it hangs."""
    m, top = Model(), FRAME_2[1]
    one, two = P("poles_1"), P("poles_2")
    along = (one.to_3x3() @ Vector((1, 0, 0))).normalized()
    down = Vector((0, 0, -1))
    out = along.cross(down)                            # y = z cross x
    here = Matrix((down, out, along)).transposed().to_4x4()
    here.translation = Vector((one.translation.x, one.translation.y, top))
    back = here.inverted()

    def spot(place, x, y, z):
        v = back @ (place @ Vector((x, y, z)))
        way = (back.to_3x3() @ (place.to_3x3() @ Vector((1, 0, 0))))
        return v.z, v.y, math.atan2(way.y, way.z)
    for k, (place, x, y, up, wide, front, behind, dye) in enumerate((
            (one, -.72, -FRAME_1[0], FRAME_1[1], .95, 1.38, .62, 0), (one, .52, -FRAME_1[0] * .97, FRAME_1[1], 1.15, 1.18, .80, 1),
            (one, -.10, FRAME_1[0] * .97, FRAME_1[1], 1.25, 1.42, .55, 2), (two, -.12, 0, FRAME_2[1], 1.05, 1.45, .75, 3))):
        z, o, turn = spot(place, x, y, up)
        r = (.044 if place is one else .048)
        if far:
            ca, sa = math.cos(turn), math.sin(turn)
            corner = [(top - up - .05 + d, o + s * .05 * ca + q * wide / 2 * sa, z + q * wide / 2 * ca - s * .05 * sa) for d in (0, front) for q in (-1, 1) for s in (-1, 1)]
            m.part([Vector(v) for v in corner], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)], DYES[dye])
        else:
            hang(m, z, o, up, wide, front, behind, DYES[dye], k, turn, top, r)
    return m, here


# ---- the yard

def yard(P, at):
    m = Model()
    bench(m, P("bench"))
    step_box(m, P("step_box"))
    for k, name in enumerate(("tub_1", "tub_2")):
        tub(m, P(name), at[name][2][2], at[name][2][0] / 2, k)
    bed(m, P("bed"))
    frame_1(m, P("poles_1"))
    frame_2(m, P("poles_2"))
    fence(m, P("fence_1"), .85, (.62,))
    fence(m, P("fence_2"), .70, (.25, .52))
    leaning(m, P("boards"))
    return m


def far_yard(P, at):
    m = Model()
    m.box((-1, -.25, .1), (1, .25, .55), WOOD, P("bench"))
    m.box((-.58, -.4, 0), (.58, .45, .4), WOOD, P("step_box"))
    for name in ("tub_1", "tub_2"):
        m.lathe([(0, 0), (.42, 0), (.47, .53), (0, .53)], 6, [WOOD_D, WOOD, WEED], P(name))
    m.box((-1.5, -1, -.1), (1.5, 1, .24), WOOD, P("bed"))
    m.box((-1.4, -.92, .1), (1.4, .92, .26), SOIL, P("bed"))
    for s in (-1, 1):
        stick(m, P("poles_1"), (s * 1.7, 0, 0), (s * 1.7, 0, 2.2), .14, WOOD)
        stick(m, P("poles_1"), (-1.9, s * .34, 2.0), (1.9, s * .34, 2.0), .08, WOOD_L)
        stick(m, P("poles_2"), (s * .92, 0, 0), (s * .92, 0, 2.35), .13, WOOD)
        stick(m, P("fence_1"), (s * .6, 0, 0), (s * .6, 0, .82), .11, WOOD)
        stick(m, P("fence_2"), (s * .6, 0, 0), (s * .6, 0, .68), .11, WOOD)
    stick(m, P("poles_2"), (-1.1, 0, 2.21), (1.1, 0, 2.21), .09, WOOD_L)
    stick(m, P("fence_1"), (-.8, -.075, .62), (.84, -.075, .65), .08, WOOD_L)
    stick(m, P("fence_2"), (-.8, -.075, .52), (.84, -.075, .55), .08, WOOD_L)
    return m


def far_greens(P):
    m, p = Model(), P("bed")
    for x, y, r, h, c in ((-1.0, .5, .4, .4, LEAF), (-.8, 0, .35, .4, LEAF_L), (-.08, .16, .33, .32, CABBAGE), (-.4, -.44, .55, .32, CABBAGE), (.58, .4, .24, 1.0, LEAF_D), (.75, -.5, .3, 1.0, LEAF)):
        m.lathe([(0, .2), (r, .2 + h * .4), (0, .2 + h)], 5, c, p @ AT(x, y, 0))
    return m


# ---- the row houses

def row_a(m):
    """The dyer's bench, a tub beside it."""
    bench(m, AT(-.42, -.36, 0), .8)
    tub(m, AT(.88, -.52, 0), .52, .44, 5)


def row_b(m):
    """A small bed gone wild, boards left against the wall."""
    bed(m, AT(-.28, -.95, 0), .95, .55, .26)
    stalks(m, AT(-.28, -.95, 0), .19, 6, .70, .36)
    leaning(m, AT(1.0, 0, 0))


def row_c(m):
    """The box with two steps, a tub turned over, a pole nobody carried in."""
    step_box(m, AT(-.62, -.50, 0))
    n = 14                                             # bottom up
    m.lathe([(0, -.03), (.45, -.03), (.385, .50), (.345, .50), (.345, .465), (0, .465)], n, [WOOD_D, WOOD, WOOD_L, WOOD_L, WOOD_D], AT(.62, -.58, 0))
    for z, k in ((.10, .437), (.40, .400)):
        m.lathe([(k - .02, z - .026), (k + .013, z - .026), (k + .008, z + .026), (k - .02, z + .026)], n, IRON, AT(.62, -.58, 0), ring=True)
    m.rod((1.16, -.42, -.05), (1.20, -.045, 2.15), .038, 7, WOOD_L)
    m.rod((1.31, -.36, -.05), (1.30, -.045, 1.86), .034, 7, WOOD)


ROWS = {"a": row_a, "b": row_b, "c": row_c}


def far_row(which):
    m = Model()
    if which == "a":
        m.box((-1.22, -.61, .1), (.38, -.11, .55), WOOD)
        m.lathe([(0, 0), (.40, 0), (.44, .5), (0, .5)], 6, WOOD, AT(.88, -.52, 0))
    elif which == "b":
        m.box((-1.23, -1.5, -.1), (.67, -.4, .22), WOOD)
        m.box((-1.13, -1.4, .1), (.57, -.5, .26), DRY_D)
        m.beam((1, -.36, 0), (1, -.05, .85), .5, .05, WOOD_L, (0, 1, 0))
    else:
        m.box((-1.2, -.92, 0), (-.04, -.05, .4), WOOD)
        m.lathe([(0, 0), (.45, 0), (.385, .5), (0, .5)], 6, WOOD, AT(.62, -.58, 0))
        m.beam((1.2, -.4, 0), (1.2, -.05, 2.0), .14, .06, WOOD_L, (0, 1, 0))
    return m


if __name__ == "__main__":
    assert os.environ.get("PROPS_OUT"), "set PROPS_OUT to a folder outside kitewake/props"
    at, origin = marks()
    P = lambda name: Matrix.Translation(at[name][0]) @ TURN(at[name][1])

    def write(name, near, far, place=None):
        start()
        for called, m in ((name, near), ("far_" + name, far)):
            if m is None:
                continue
            ob = m.object(called, origin if place is None else (0, 0, 0))
            ob.matrix_world = Matrix() if place is None else Matrix.Translation(-Vector(origin)) @ place
        export(name + ".glb")
    write("sunday_yard", yard(P, at), far_yard(P, at))
    m = Model()
    greens(m, P("bed"))
    write("sunday_yard_life", m, far_greens(P))
    m = Model()
    stalks(m, P("bed"))
    write("sunday_yard_empty", m, None)
    (near, here), (far, _) = cloth(P), cloth(P, True)
    write("sunday_cloth", near, far, here)
    for which, build in ROWS.items():
        m = Model()
        build(m)
        write("sunday_row_" + which, m, far_row(which), Matrix.Translation(Vector(origin)))
    s = at["smoke"][0] - Vector(origin)
    print("SMOKE in the game's axes, from the house's origin: %.2f, %.2f, %.2f" % (s.x, s.z, -s.y))
