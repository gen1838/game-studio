"""Everything loose round the house on stilts of Mind the Goat. From new-designs/house-mindthegoat-gemini.jpg, by props.
Run: PROPS_OUT=<folder> <python with bpy> goat_things.py

    goat_yard          what always stands there, joined: hand winch on the deck, three lines of fleeces with their ropes round the stilts, two baskets of wool
    goat_bridge        the start of the rope bridge, apart, because it belongs to the island's edge. Origin: ground, between its first two posts; it runs to +X
    goat_row_a to c    three arrangements for the row houses, without people. Origin: ground, at the wall, which is behind (+Y)
goat_yard has the origin of goat_house. Places are read from MARKS and Q_ in the house builder's goat.py: if they move, run this again.
"""
import ast
import random

from kit import *

HOUSE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../project/environment/kitewake/goat-house/goat.py")
OAK = ("#7d6349", "#8c7053", "#6d5640")
IRON = "#5b5d61"
ROPE, ROPE_D = "#b39a6c", "#9a8259"
WOOL, WOOL_2, WOOL_D = "#ebdfbd", "#ddcea6", "#c4b288"
WICKER, WICKER_D = "#a98659", "#8a6b46"
AT = lambda x, y, z: Matrix.Translation((x, y, z))
TURN = lambda degrees, axis="Z": Matrix.Rotation(math.radians(degrees), 4, axis)


def marks():
    known = {"math": math}
    for node in ast.parse(open(HOUSE).read()).body:
        if isinstance(node, ast.Assign):
            names = [e.id for t in node.targets for e in (t.elts if isinstance(t, ast.Tuple) else [t]) if isinstance(e, ast.Name)]
            if set(names) & {"W", "XR", "D", "G0", "ORIGIN", "Q_", "MARKS"}:
                exec(compile(ast.Module([node], []), HOUSE, "exec"), known)
    return {n: (Vector(p), t, size) for n, p, t, size, _ in known["MARKS"]}, known["Q_"], known["ORIGIN"]


# ---- parts

def lash(m, x, y, z, half, turns=3, r=.026, sides=5):
    """Rope wound round a square post: rings that lie on each other."""
    for i in range(turns):
        h, e = z + (i - (turns - 1) / 2) * r * 2.05, half + r * 1.02
        k = [(-e, -e), (e, -e), (e, e), (-e, e)]
        p, f = [], []
        for a, b in k:
            n = Vector((a, b, 0)).normalized()
            for j in range(sides):
                q = math.tau * j / sides
                p.append(Vector((x + a, y + b, h)) + n * r * 1.41 * math.cos(q) + Vector((0, 0, r * math.sin(q))))
        for c in range(4):
            f += [(c * sides + j, (c + 1) % 4 * sides + j, (c + 1) % 4 * sides + (j + 1) % sides, c * sides + (j + 1) % sides) for j in range(sides)]
        m.part(p, f, ROPE if i % 2 == 0 else ROPE_D)


def sagging(a, b, sag, n=8):
    a, b = Vector(a), Vector(b)
    return [a.lerp(b, i / n) - Vector((0, 0, sag * 4 * (i / n) * (1 - i / n))) for i in range(n + 1)]


def lock(m, side, x, z, w, h, colour, lift):
    """One lock of wool: round below, its upper edge hidden under the next row."""
    q = (x * 37.7 + z * 91.3) % 1                                               # each leans its own way
    arc = [(-.96, .55), (-1, -.12), (-.62 + .3 * q, -.78), (-.05 + .5 * q, -1), (.72, -.52 - .2 * q), (.98, .10), (.94, .55)]
    n = len(arc)
    p = [side @ Vector((x + u * w * k, z + v * h * k2, d)) for d, k, k2 in ((lift - .045, 1, 1), (lift + .02, .97, .97)) for u, v in arc] + [side @ Vector((x, z - h * .15, lift + .05))]
    f = [tuple(range(n))[::-1]] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)] + [(n + i, n + (i + 1) % n, 2 * n) for i in range(n)]
    m.part(p, f, colour, [(n + i, 2 * n) for i in range(n)] + [(i, n + i) for i in range(1, n - 1)])


def fleece(m, place, wide, long, r):
    """A washed fleece over the line: two sides, each of rows of locks, the lower row under the upper. X along the line, the line at 0."""
    for s, l in ((-1, long), (1, long * r.uniform(.62, .78))):
        side = place @ AT(0, s * .034, 0) @ (Matrix.Identity(4) if s < 0 else TURN(180)) @ Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
        m.plate([(-wide * .42, .05), (-wide * .40, -l * .80), (wide * .40, -l * .80), (wide * .42, .05)], .045, WOOL_2, side)
        rows = 4 if s < 0 else 3
        for k in range(rows):                                                  # from below upwards
            many = 3 + (k + (s > 0)) % 2
            z = -l * (.80 - .73 * k / (rows - 1))
            shape = 1 - .16 * abs(k - 1.4) / 1.6
            for i in range(many):
                u = (i - (many - 1) / 2) / many
                lock(m, side, (u + r.uniform(-.05, .05)) * wide * 1.02 * shape, z + r.uniform(-.055, .055) * l, wide / many * r.uniform(.58, .78), l / rows * r.uniform(.72, 1.02), (WOOL, WOOL_2, WOOL, WOOL)[(i + 2 * k) % 4], .055 + k * .013 + (i % 2) * .016)
    m.lathe([(0, -wide * .47), (.085, -wide * .45), (.105, -wide * .2), (.092, wide * .1), (.108, wide * .28), (.08, wide * .46), (0, wide * .48)], 7, WOOL, place @ AT(0, 0, .0) @ turned("X"), soft_all=True)


def line(m, a, b, sag, z, pieces, r, wide=(.52, .66), long=(.80, 1.0), half=.165):
    """A rope from stilt to stilt with its fleeces. pieces: where along it, 0 to 1."""
    way = (Vector((*b, 0)) - Vector((*a, 0))).normalized()
    p, q = Vector((*a, z)) + way * (half + .03), Vector((*b, z)) - way * (half + .03)
    path = sagging(p, q, sag)
    m.tube(path, .024, 5, ROPE)
    angle = math.degrees(math.atan2(way.y, way.x))
    for t in pieces:
        c = p.lerp(q, t) - Vector((0, 0, sag * 4 * t * (1 - t) - .012))
        slope = math.degrees(math.atan2(-(q.z - p.z) + sag * 4 * (1 - 2 * t), (q - p).length))
        fleece(m, Matrix.Translation(c) @ TURN(angle) @ TURN(slope, "Y"), r.uniform(*wide), r.uniform(*long), r)


def wool(m, place, radius, z, r):
    """Heaped clean wool: round tufts sunk into each other, one ink line round each."""
    m.lathe([(0, z - .12), (radius * .95, z - .12), (radius * .95, z - .01), (radius * .6, z + radius * .25), (0, z + radius * .3)], 10, WOOL_2, place, soft_all=True)
    for i in range(8):
        a, d = (math.tau * i / 6 + .3, radius * .58) if i < 6 else (math.pi * i + .9, radius * .20)
        k = radius * r.uniform(.40, .47)
        ball = [(0, -k)] + [(k * math.cos(q), k * .82 * math.sin(q)) for q in (-.9, -.35, .2, .72, 1.18)] + [(0, k * .82)]
        m.lathe(ball, 9, (WOOL, WOOL, WOOL_2)[i % 3], place @ AT(d * math.cos(a), d * math.sin(a), z + (.10 if i < 6 else .46) * radius) @ TURN(r.uniform(-14, 14), "X") @ TURN(37 * i), soft_all=True)


def tub(m, place, radius, high, r):
    """Staves and two hoops, two grips of rope."""
    n = 14
    m.lathe([(0, 0), (radius * .84, 0), (radius, high), (radius * .91, high), (radius * .84, high - .16), (0, high - .16)], n, [OAK[2], OAK[1], OAK[0], OAK[2], OAK[2]], place)
    for h in (.20, .66):
        a = radius * (.84 + .16 * h)
        m.lathe([(a - .02, h * high), (a + .014, h * high), (a + .024, h * high + .055), (a - .01, h * high + .055)], n, IRON, place, ring=True)
    for s in (-1, 1):
        m.tube([place @ Vector((s * (radius * .95 + d), y, high * .93 + z)) for d, y, z in ((-.02, -.13, 0), (.07, -.11, .07), (.10, 0, .10), (.07, .11, .07), (-.02, .13, 0))], .022, 5, ROPE)
    wool(m, place, radius * .92, high - .03, r)


def basket(m, place, radius, high, r):
    """Wicker: bulging bands, one over the other, and two handles."""
    rows, out = 6, [(0, 0), (radius * .74, 0)]
    for i in range(rows):
        a = radius * (.76 + .24 * math.sin(math.pi / 2 * (i + .5) / rows))
        out += [(a + .018, high * (i + .5) / rows), (a, high * (i + 1) / rows)]
    m.lathe(out + [(radius * .90, high), (radius * .84, high - .15), (0, high - .15)], 12, [WICKER_D] + [(WICKER, WICKER_D)[(i // 2) % 2] for i in range(2 * rows)] + [WICKER, WICKER_D, WICKER_D], place)
    for s in (-1, 1):
        m.tube([place @ Vector((s * (radius * .95), y, high - .02 + z)) for y, z in ((-.14, -.02), (-.11, .13), (0, .19), (.11, .13), (.14, -.02))], .024, 5, WICKER_D)
    wool(m, place, radius * .90, high - .03, r)


def winch(m, place):
    """Two A-frames on a sledge. The drum lies along Y, the crank at the far end."""
    p = lambda *q: place @ Vector(q)
    for x in (-.42, .42):
        m.box((x - .055, -.72, .002), (x + .055, .72, .10), OAK[0], place)
    for y in (-.56, .56):
        m.box((-.56, y - .06, .104), (.56, y + .06, .19), OAK[1], place)
        for s in (-1, 1):
            m.beam(p(s * .40, y, .15), p(s * .035, y + s * .001, .80), .085, .10, OAK[0 if s > 0 else 2], place.to_3x3() @ Vector((0, 1, 0)))
        m.box((-.12, y - .062, .69), (.12, y + .062, .87), OAK[1], place)
    along = place @ turned("Y", (0, 0, .78))
    m.lathe([(0, -.70), (.045, -.70), (.045, -.44), (.30, -.44), (.30, -.375), (.15, -.375), (.15, .375), (.30, .375), (.30, .44), (.045, .44), (.045, .67), (0, .67)], 14, [IRON, IRON, OAK[1], OAK[0], OAK[1], ROPE_D, OAK[1], OAK[0], OAK[1], IRON, IRON], along)
    for i in range(8):
        h = -.355 + i * .0895
        m.lathe([(.145, h), (.198, h + .012), (.21, h + .042), (.198, h + .072), (.145, h + .084)], 14, ROPE if i % 2 else ROPE_D, along, ring=True)
    far = along @ Vector((0, 0, .645))
    side, up, out = place.to_3x3() @ Vector((1, 0, 0)), Vector((0, 0, 1)), place.to_3x3() @ Vector((0, 1, 0))
    arm = side * .28 - up * .16
    m.beam(far, far + arm, .05, .05, IRON, out)
    m.rod(far + arm - out * .02, far + arm + out * .26, .035, 7, OAK[1])


def yard(P, at, q):
    m, r = Model(), random.Random(8)
    winch(m, P("winch"))
    z = -1.19                                                                  # just under the feet of the struts
    line(m, q[0], q[3], .20, z, (.12, .31, .50, .70, .89), r)
    line(m, q[1], q[0], .13, z - .02, (.42,), r, (.60, .62), (.95, .98))
    line(m, q[4], q[3], .12, z + .02, (.50,), r, (.72, .74), (.80, .84))
    for i, n in ((0, 4), (1, 3), (3, 4), (4, 3)):
        lash(m, *q[i], z, .165, n)
    tub(m, P("basket_1"), .44, .56, r)
    basket(m, P("basket_2"), .39, .55, r)
    return m


def far_yard(P, at, q):
    m = Model()
    p = P("winch")
    for y in (-.56, .56):
        m.plate([(-.5, 0), (.5, 0), (.1, .85), (-.1, .85)], .1, OAK[0], p @ AT(0, y + .05, 0) @ Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1))))
    m.lathe([(0, -.4), (.22, -.4), (.22, .4), (0, .4)], 6, ROPE_D, p @ turned("Y", (0, 0, .78)))
    for a, b, many in ((q[0], q[3], (.12, .31, .5, .7, .89)), (q[1], q[0], (.42,)), (q[4], q[3], (.5,))):
        a, b = Vector((*a, -1.1)), Vector((*b, -1.1))
        turn = math.degrees(math.atan2(b.y - a.y, b.x - a.x))
        for t in many:
            m.box((-.31, -.09, -.95), (.31, .09, .02), WOOL, Matrix.Translation(a.lerp(b, t)) @ TURN(turn))
    for name, k in (("basket_1", .44), ("basket_2", .39)):
        m.lathe([(0, 0), (k * .85, 0), (k, .55), (0, .85)], 6, [OAK[1], OAK[1], WOOL], P(name))
    return m


# ---- the bridge

def bridge(m, r):
    long, half = 3.3, .62
    for x in (0, long):
        for y in (-half, half):
            m.lathe([(0, -1.4 if x == 0 else -.55), (.105, -1.4 if x == 0 else -.55), (.10, 1.0), (.06, 1.06), (0, 1.06)], 8, [OAK[2], OAK[0], OAK[1], OAK[1]], AT(x, y, 0))
            for i in range(3):
                m.lathe([(.09, .80 + i * .05), (.138, .80 + i * .05), (.138, .846 + i * .05), (.09, .846 + i * .05)], 8, (ROPE, ROPE_D)[i % 2], AT(x, y, 0), ring=True)
    m.box((long - .09, -half - .30, -.17), (long + .09, half + .30, -.07), OAK[2])   # the cross timber the far posts are lashed to
    drop = lambda x: -.20 * 4 * (x / long) * (1 - x / long)
    n = 11
    for i in range(n):
        x = .17 + (long - .34) * i / (n - 1)
        turn = r.uniform(-2.5, 2.5)
        m.box((-.115, -half + .13 + r.uniform(-.02, .02), -.025), (.115, half - .13 + r.uniform(-.02, .02), .025), OAK[i % 3], AT(x, 0, drop(x) + .03) @ TURN(turn))
    for y in (-half, half):
        inner = y * .62
        m.tube([(x, inner, drop(x) - .030) for x in [long * i / 8 for i in range(9)]], .028, 5, ROPE_D)
        hand = lambda x: .86 - .30 * 4 * (x / long) * (1 - x / long)
        m.tube([(x, y, hand(x)) for x in [.10 + (long - .2) * i / 8 for i in range(9)]], .03, 5, ROPE)
        for i in range(5):
            x = long * (i + .8) / 5.6
            for d in (-.10, .10):
                m.tube([(x, y, hand(x) - .01), (x + d, y * .80, drop(x + d) + .01)], .014, 4, ROPE)
        m.tube([(-.10, y, .86), (-.55, y * 1.12, .30), (-.80, y * 1.2, .13)], .026, 5, ROPE)
        m.rod((-.72, y * 1.2, -.30), (-.92, y * 1.2, .24), .055, 7, OAK[2])
    return m


def far_bridge():
    m = Model()
    for x in (0, 3.3):
        for y in (-.62, .62):
            m.box((x - .1, y - .1, -1 if x == 0 else -.5), (x + .1, y + .1, 1.05), OAK[0])
    m.box((.1, -.49, -.14), (3.2, .49, -.04), OAK[1])
    return m


# ---- the rows. Within 1.3 m of the wall, like the other islands'

def row_a(m):
    """A drying rack with one fleece, and a tub."""
    r = random.Random(3)
    for x in (-1.10, .10):
        m.rod((x, -.62, 0), (x + .02, -.60, 1.32), .045, 7, OAK[0])
    m.rod((-1.22, -.61, 1.36), (.24, -.61, 1.36), .038, 7, OAK[1])
    fleece(m, AT(-.52, -.61, 1.398), .68, .86, r)
    tub(m, AT(.76, -.58, 0) @ TURN(15), .36, .48, r)


def sack(m, place, wide, high, colour):
    m.lathe([(0, 0), (wide * .40, 0), (wide * .52, high * .22), (wide * .50, high * .62), (wide * .20, high * .84), (wide * .24, high), (0, high * .97)], 9, [WICKER_D, colour, colour, colour, colour, other(colour, 8)], place, soft_all=True)
    m.lathe([(wide * .17, high * .82), (wide * .235, high * .82), (wide * .235, high * .87), (wide * .17, high * .87)], 9, ROPE_D, place, ring=True)


def row_b(m):
    """Two sacks of wool and a basket, ready for the kite."""
    sack(m, AT(-.72, -.46, 0), .78, 1.02, "#c4b48e")
    sack(m, AT(.02, -.52, 0) @ TURN(25), .66, .84, "#b8a67f")
    basket(m, AT(.78, -.56, 0) @ TURN(-10), .34, .46, random.Random(6))


def row_c(m):
    """Firewood against the wall, a chopping block with nothing in it, and the goat's water."""
    r = random.Random(4)
    for k in range(4):
        for i in range(7 - k % 2):
            x = -1.05 + (i + (k % 2) * .5) * .205
            z = .10 + k * .172
            m.rod((x, -.62 + r.uniform(-.03, .03), z), (x, -.12, z), .094, 7, (OAK[0], OAK[2], OAK[1])[(i + k) % 3])
    m.lathe([(0, 0), (.27, 0), (.25, .08), (.24, .40), (0, .40)], 10, [OAK[2], OAK[2], OAK[0], WICKER], AT(.62, -.62, 0))
    m.lathe([(0, 0), (.17, 0), (.21, .22), (.185, .22), (.17, .15), (0, .15)], 11, [OAK[2], OAK[1], OAK[0], OAK[2], "#7fa0a8"], AT(1.08, -.42, 0))


def far_row(which):
    m = Model()
    if which == "a":
        m.box((-.85, -.68, .55), (-.2, -.54, 1.4), WOOL)
        m.lathe([(0, 0), (.31, 0), (.36, .48), (0, .7)], 6, [OAK[1], OAK[1], WOOL], AT(.76, -.58, 0))
    elif which == "b":
        for x, y, w, h in ((-.72, -.46, .38, 1.0), (.02, -.52, .32, .82), (.78, -.56, .32, .6)):
            m.lathe([(0, 0), (w, 0), (w, h * .65), (0, h)], 6, "#beae88", AT(x, y, 0))
    else:
        m.box((-1.14, -.62, 0), (.28, -.12, .70), OAK[0])
        m.box((.40, -.82, 0), (.84, -.42, .4), OAK[1])
    return m


if __name__ == "__main__":
    assert os.environ.get("PROPS_OUT"), "set PROPS_OUT to a folder outside kitewake/props"
    at, stilts, origin = marks()
    P = lambda name: Matrix.Translation(at[name][0]) @ TURN(at[name][1])

    def write(name, near, far, origin=(0, 0, 0)):
        start()
        for called, m in ((name, near), ("far_" + name, far)):
            m.object(called, origin).matrix_world = Matrix()
        export(name + ".glb")
    write("goat_yard", yard(P, at, stilts), far_yard(P, at, stilts), origin)
    write("goat_bridge", bridge(Model(), random.Random(2)), far_bridge())
    for which, build in (("a", row_a), ("b", row_b), ("c", row_c)):
        m = Model()
        build(m)
        write("goat_row_" + which, m, far_row(which))
