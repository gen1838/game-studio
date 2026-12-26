"""Everything loose round the foundry of Ladle. From new-designs/house-ladle-gemini.jpg, by props.
Run: PROPS_OUT=<folder> <python with bpy> ladle_things.py

    ladle_yard         what always stands there, joined: bell on its block, three crates, anvil, trough
    ladle_yard_ingots  the four stacks of ingots, and pans and cracked bells that wait to be melted. Flights 5 to 20: then it is all in the great bell
    ladle_row_a to c   three arrangements for the row houses, without people. Origin: ground, at the wall, which is behind (+Y)
The first two have the origin of ladle_house. Places are read from MARKS in the house builder's ladle.py: if they move, run this again.
"""
import ast
import random

from harbour_things import BELL, bell_shape, stone
from kit import *

HOUSE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../project/environment/kitewake/ladle-house/ladle.py")
WOODS, WOOD_IN = ("#97775a", "#806349", "#8b6d51"), "#4e3d30"      # the oak of the houses
ROCK = ("#96908a", "#8b8680", "#a19b93")
IRON, IRON_L, IRON_D = "#5b5d61", "#73757a", "#48494d"
COPPERS, BRONZES = ("#bf7c60", "#b37055", "#c98b6e"), ("#9a6a47", "#8c5e3f", "#a87853")
BRASSES = ("#cfa851", "#c0993f", "#dab867")
WATER, EMBER = "#7fa0a8", "#c98a52"
AT = lambda x, y, z: Matrix.Translation((x, y, z))
TURN = lambda degrees, axis="Z": Matrix.Rotation(math.radians(degrees), 4, axis)


def marks():
    known = {"math": math}
    for node in ast.parse(open(HOUSE).read()).body:
        if isinstance(node, ast.Assign):
            names = [e.id for t in node.targets for e in (t.elts if isinstance(t, ast.Tuple) else [t]) if isinstance(e, ast.Name)]
            if set(names) & {"W", "XR", "ORIGIN", "CH", "MARKS"}:
                exec(compile(ast.Module([node], []), HOUSE, "exec"), known)
    return {n: (Vector(p), t, size) for n, p, t, size, _ in known["MARKS"]}, known["ORIGIN"]


# ---- parts. x along the wall, -y away from it, the origin in the middle on the ground

def hewn(m, place, x, y, z, colour, r, well=None, cracks=()):
    """Granite cut by hand: the outline wanders, edges are broken off, and cracks run over it as ink. The mark's size stays the largest measure.
    well: (width, depth, floor) of a trough. cracks: (side, where along it, from the top 0 or from the foot 1, length)."""
    round_it = []                                                              # the outline: each corner is cut, each side has two points
    for (ax, ay), (bx, by) in zip(((-1, -1), (1, -1), (1, 1), (-1, 1)), ((1, -1), (1, 1), (-1, 1), (-1, -1))):
        for q in (r.uniform(.05, .10), r.uniform(.30, .42), r.uniform(.62, .74), 1 - r.uniform(.05, .10)):
            round_it.append((ax + (bx - ax) * q, ay + (by - ay) * q))
    n, p = len(round_it), []
    rings = ((0, .95), (.30, .985), (.66, .97), (.90, .965), (1, .90))
    far = [r.uniform(.94, 1) for _ in round_it]
    chip = [r.uniform(0, 1) for _ in round_it]
    for k, (h, wide) in enumerate(rings):
        for i, (a, b) in enumerate(round_it):
            w = wide * far[i] * r.uniform(.985, 1.01)
            up = h * z
            if k == 3:
                up -= .10 * z * chip[i]
            if k == 4:
                w *= 1 - .07 * chip[i]
                up -= .045 * z * r.uniform(0, 1)
            p.append((min(max(a * w, -1), 1) * x / 2, min(max(b * w, -1), 1) * y / 2, up))
    f = [(k * n + i, k * n + (i + 1) % n, k * n + n + (i + 1) % n, k * n + n + i) for k in range(4) for i in range(n)]
    c = [other(colour, (-5, 0, 4, 0)[(i + (i // 4)) % 4]) if k < 3 else other(colour, 11) for k in range(4) for i in range(n)]
    soft = [(k * n + i, k * n + (i + 1) % n) for k in (1, 2) for i in range(n)]
    soft += [(k * n + i, k * n + n + i) for k in range(3) for i in range(n) if i % 4 in (1, 2) or (k + i) % 3 == 0]
    soft += [(3 * n + i, 4 * n + i) for i in range(n) if i % 4 in (1, 2)]
    f.append(tuple(range(n))[::-1])
    c.append(colour)
    if not well:
        p.append((0, 0, z * .985))
        f += [(4 * n + i, 4 * n + (i + 1) % n, 5 * n) for i in range(n)]
        c += [other(colour, 9)] * n
        soft += [(4 * n + i, 5 * n) for i in range(n)]
    else:
        wx, wy, floor = well
        for h, k in ((z * .97, 1), (floor, .93)):
            p += [(a * wx / 2 * k * (1 if h == floor else r.uniform(.96, 1.03)), b * wy / 2 * k, h) for a, b in round_it]
        f += [(4 * n + i, 4 * n + (i + 1) % n, 5 * n + (i + 1) % n, 5 * n + i) for i in range(n)] + [(5 * n + i, 5 * n + (i + 1) % n, 6 * n + (i + 1) % n, 6 * n + i) for i in range(n)] + [tuple(6 * n + i for i in range(n))]
        c += [other(colour, 9)] * n + [other(colour, -14)] * n + [other(colour, -20)]
        soft += [(4 * n + i, 5 * n + i) for i in range(n)] + [(5 * n + i, 6 * n + i) for i in range(n) if i % 4 in (1, 2)]
    m.part(p, f, c, soft, place=place)

    def on(side, s, h):
        """A point of the surface: side 0 to 3 from the front round to the left, s along it 0 to 1, h height 0 to 1."""
        q = [[Vector(p[k * n + side * 4 + i]) for i in range(4)] for k in range(5)]
        k = next(k for k in range(4) if h <= rings[k + 1][0] or k == 3)
        t = (h - rings[k][0]) / (rings[k + 1][0] - rings[k][0])
        i = min(2, int(s * 3))
        g = s * 3 - i
        return (q[k][i].lerp(q[k][i + 1], g)).lerp(q[k + 1][i].lerp(q[k + 1][i + 1], g), t)
    for side, s, foot, long in cracks:
        line, o = [], (Vector((0, -1, 0)), Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((-1, 0, 0)))[side]
        for i in range(5):
            h = long * i / 4
            line.append((s + (0, .055, .02, .085, .06)[i] * (1 if foot else -1), h + .03 if foot else .93 - h, (.006, .005, .004, .003, .001)[i]))
        v = []
        for d in (.014, -.05):
            for sign in (1, -1):
                for u, h, w in (line if sign > 0 else line[::-1]):
                    v.append(on(side, min(.99, max(.01, u + sign * w / (x if side % 2 == 0 else y))), h) + o * d)
        e = len(v) // 2
        quads = [(i, i + 1, e - 2 - i, e - 1 - i) for i in range(4)]
        m.part(v, quads + [tuple(e + i for i in q)[::-1] for q in quads] + [(i, e + i, e + (i + 1) % e, (i + 1) % e) for i in range(e)], INKY, place=place)


def block(m, place, x, y, z, colour, r):
    hewn(m, place, x, y, z, colour, r, cracks=((0, .62, 0, .52), (1, .30, 1, .45), (1, .74, 0, .34)))


def small_bell(m, place, k):
    b = Model()
    bell_shape(b, k, 18)
    lift = AT(0, 0, .667 * k)
    m.parts += [([place @ lift @ p for p in q[0]], *q[1:]) for q in b.parts]
    ring = [(0 + .10 * k * .62 * math.cos(a), 0, .667 * k + .045 * k + .065 * k * math.sin(a)) for a in [math.tau * i / 10 for i in range(11)]]
    m.tube([place @ Vector(q) for q in ring], .018 * k, 6, BELL)


def crate(m, place, x, y, z, planks=3):
    """Open box: four posts, planks with gaps, dark inside. Returns the height of what lies in it."""
    m.box((-x / 2 + .05, -y / 2 + .05, .03), (x / 2 - .05, y / 2 - .05, z * .62), WOOD_IN, place)
    for i in range(planks):
        a, b = .02 + (z - .03) * i / planks, .02 + (z - .03) * (i + 1) / planks - .018
        for s in (-1, 1):
            m.box((-x / 2, min(s * y / 2, s * (y / 2 - .045)), a), (x / 2, max(s * y / 2, s * (y / 2 - .045)), b), WOODS[(i + (s > 0)) % 3], place)
            m.box((min(s * x / 2, s * (x / 2 - .045)), -y / 2 + .047, a), (max(s * x / 2, s * (x / 2 - .045)), y / 2 - .047, b), WOODS[(i + 1 + (s > 0)) % 3], place)
    for sx in (-1, 1):
        for sy in (-1, 1):
            cx, cy = sx * (x / 2 - .035), sy * (y / 2 + .012)
            m.box((cx - .055, cy - .02, 0), (cx + .055, cy + .02, z + .015), WOODS[1], place)
    return z * .62


def pan(m, place, r, h, colour, handle=True):
    """Out of somebody's kitchen."""
    m.lathe([(0, 0), (r * .82, 0), (r, h), (r * .93, h), (r * .76, h * .22), (0, h * .22)], 12, [colour, colour, other(colour, 12), INKY, INKY], place)
    if handle:
        m.beam(place @ Vector((r * .90, 0, h * .84)), place @ Vector((r * 2.1, 0, h * 1.10)), .055, .025, IRON, place.to_3x3() @ Vector((0, 0, 1)))


def cracked(m, place, k, at):
    """A bell that has rung for the last time. at: where the crack is, in degrees."""
    b = Model()
    bell_shape(b, k, 14)
    a = math.radians(at)
    face = Matrix(((-math.sin(a), 0, math.cos(a), 0), (math.cos(a), 0, math.sin(a), 0), (0, 1, 0, 0), (0, 0, 0, 1)))
    line = [(.0, -.655), (.045, -.655), (.050, -.56), (.018, -.47), (.030, -.38), (-.004, -.28), (.006, -.40), (-.014, -.48), (.016, -.57)]
    lean = lambda z: .222 + (.115 * max(0, (-z - .36) / .295)) ** 1.0 * 1.0
    n = len(line)
    p = [face @ Vector((x * k * 2.3, z * k, (lean(z) + d) * k)) for d in (.020, -.03) for x, z in line]
    f = [tuple(q) for q in tessellate_polygon([[Vector((x, z, 0)) for x, z in line]])]
    b.part(p, f + [tuple(n + i for i in q)[::-1] for q in f] + [(i, n + i, n + (i + 1) % n, (i + 1) % n) for i in range(n)], INKY)
    m.parts += [([place @ p for p in q[0]], *q[1:]) for q in b.parts]


def bars(m, place, n, x, y, floor, long, wide, colours, r):
    """Metal bars that lean in a crate, each its own way."""
    for i in range(n):
        t = (i + .5) / n * 2 - 1
        a = Vector((t * (x * .38), r.uniform(-.22, .22) * y, floor - .05))
        b = a + Vector((t * .30 + r.uniform(-.12, .12), r.uniform(-.12, .16), 1)).normalized() * long * r.uniform(.8, 1.0)
        q, w = place @ a, place @ b
        m.beam(q, w, wide, wide * .8, colours[i % len(colours)], place.to_3x3() @ Vector((r.uniform(-.4, .4), 1, 0)))


def ingot(m, place, long, wide, high, colour):
    """Poured into an open mould: narrower at the top. Lies along y."""
    a, b, c, d = wide / 2, wide * .34, long / 2, long / 2 - wide * .16
    p = [(-a, -c, 0), (a, -c, 0), (a, c, 0), (-a, c, 0), (-b, -d, high), (b, -d, high), (b, d, high), (-b, d, high)]
    m.part(p, [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], colour, place=place)


def stack(m, place, layers, long, wide, high, colours, r, gap=.055):
    """layers: how many side by side, from the ground up. No two touch: a hair stays between them."""
    for k, n in enumerate(layers):
        for i in range(n):
            x = (i - (n - 1) / 2) * (wide + gap) + r.uniform(-.008, .008)
            ingot(m, place @ AT(x, r.uniform(-.03, .03), k * (high + .004)) @ TURN(r.uniform(-1.2, 1.2) if n > 1 else r.uniform(-6, 6)), long, wide, high, colours[r.randrange(3)])


def anvil(m, place, k=1.0):
    """Horn towards -x."""
    p = place @ Matrix.Scale(k, 4)
    slab = lambda x0, x1, y, z0, X0, X1, Y, z1, c: m.part([(x0, -y, z0), (x1, -y, z0), (x1, y, z0), (x0, y, z0), (X0, -Y, z1), (X1, -Y, z1), (X1, Y, z1), (X0, Y, z1)],
                                                         [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], c, place=p)
    slab(-.42, .42, .25, 0, -.40, .40, .24, .12, IRON)
    slab(-.34, .34, .20, .124, -.17, .17, .12, .30, IRON_D)
    slab(-.17, .17, .12, .304, -.20, .24, .13, .50, IRON)
    slab(-.22, .28, .14, .504, -.36, .62, .185, .66, IRON)
    slab(-.36, .62, .185, .664, -.36, .62, .185, .90, IRON_L)
    m.lathe([(0, .0), (.155, .0), (.135, .18), (.075, .40), (0, .55)], 9, IRON_L, p @ AT(-.365, 0, .775) @ TURN(-94, "Y"), soft_all=True)
    m.box((.44, -.045, .895), (.53, .045, .905), IRON_D, p)            # the square hole for his tools


def trough(m, place, x, y, z):
    r = random.Random(11)
    hewn(m, place, x, y, z, ROCK[0], r, (x - .42, y - .42, z * .45), ((1, .62, 0, .45), (0, .35, 1, .5), (2, .7, 0, .5), (0, .80, 0, .30)))
    a, b = (x - .42) / 2 * .93, (y - .42) / 2 * .93
    m.box((-a, -b, z * .45 - .02), (a, b, z - .13), WATER, place)


def lumps(m, place, x, y, floor, r):
    for i, (a, b, s) in enumerate(((-.36, -.18, .17), (-.10, .20, .19), (.14, -.20, .18), (.36, .12, .17), (-.33, .22, .14), (.10, .06, .15))):
        stone(m, place @ Vector((a * x, b * y, floor + .16 + (.14 if i == 5 else 0))), (s * 2, s * 1.7, s), 47 * i, ("#8a8d90", "#777a7e", "#999b9c")[i % 3], r)


def bucket(m, place):
    m.lathe([(0, 0), (.15, 0), (.19, .34), (.165, .34), (.16, .27), (0, .27)], 11, [WOODS[1], WOODS[0], WOODS[2], WOOD_IN, WATER], place)
    m.lathe([(.16, .07), (.178, .07), (.186, .115), (.165, .115)], 11, IRON, place, ring=True)


def tongs(m, place, long):
    for s in (-1, 1):
        m.tube([place @ Vector(q) for q in ((s * .05, 0, 0), (s * .045, 0, long * .62), (-s * .03, 0, long * .78), (-s * .025, 0, long))], .016, 5, IRON)


# ---- the yard

ANVIL = lambda P: P("anvil") @ TURN(-32)                # so that one sees its shape from the harbour, as in the picture
SCRAP = AT(1.9, -3.7, 0) @ TURN(-15)                 # in front of the bell, where it hides no other stack


def scrap(m):
    """Pans and cracked bells, fetched from every island. They become the great bell."""
    p = SCRAP
    lie = lambda x, y, z, turn, tip: p @ AT(x, y, z) @ TURN(turn) @ TURN(tip, "Y")
    cracked(m, lie(-.52, .20, .815, 10, 4), 1.22, 300)
    cracked(m, lie(.42, .12, .30, 28, -101), .92, 200)
    cracked(m, lie(-.10, -.50, .47, -40, 14), .70, 335)
    pan(m, lie(.62, -.52, .012, -30, 0), .27, .13, COPPERS[0])
    pan(m, lie(.62, -.52, .150, 65, 0), .22, .12, BRONZES[0])
    pan(m, lie(-.98, -.42, .012, 200, 0), .30, .15, BRASSES[1])
    pan(m, lie(.10, .62, .012, 95, 0), .24, .24, COPPERS[2], False)
    pan(m, lie(1.30, .14, .212, 180, -62), .29, .09, COPPERS[1])

def yard(P, at):
    m, r = Model(), random.Random(7)
    b = P("bell")
    block(m, b, 1.35, 1.30, 1.0, ROCK[0], r)
    small_bell(m, b @ AT(0, 0, 1.004), 1.76)
    for name, build in (("crate_1", lambda p, x, y, f: bars(m, p, 7, x, y, f, 1.02, .105, (IRON, IRON_D, IRON_L), r)),
                        ("crate_2", lambda p, x, y, f: bars(m, p, 5, x, y, f, .66, .085, COPPERS, r)),
                        ("crate_3", lambda p, x, y, f: lumps(m, p, x, y, f, r))):
        x, y, z = at[name][2]
        build(P(name), x, y, crate(m, P(name), x, y, z, 2 if name == "crate_2" else 3))
    anvil(m, ANVIL(P), 1.08)
    trough(m, P("trough"), *at["trough"][2])
    return m


def ingots(P, at):
    m, r = Model(), random.Random(4)
    stack(m, P("ingots_copper"), (4, 3, 2), .98, .45, .27, COPPERS, r)
    stack(m, P("ingots_bronze"), (4, 4, 3, 2), .98, .40, .205, BRONZES, r)
    stack(m, P("ingots_iron"), (3, 1), .98, .50, .265, (IRON, IRON_D, IRON_L), r)
    stack(m, P("ingots_brass"), (2, 1), .88, .52, .245, BRASSES, r)
    scrap(m)
    return m


def far_yard(P, at):
    m = Model()
    m.box((-.65, -.62, 0), (.65, .62, 1.0), ROCK[0], P("bell"))
    m.lathe([(0, 1.0), (.58, 1.0), (.36, 1.75), (0, 2.2)], 6, BELL, P("bell"))
    for name in ("crate_1", "crate_2", "crate_3"):
        x, y, z = at[name][2]
        m.box((-x / 2, -y / 2, 0), (x / 2, y / 2, z), WOODS[0], P(name))
    m.box((-.25, -.18, 0), (.3, .18, .60), IRON, ANVIL(P))
    m.box((-.85, -.18, .604), (.62, .18, .90), IRON_L, ANVIL(P))
    x, y, z = at["trough"][2]
    m.box((-x / 2, -y / 2, 0), (x / 2, y / 2, z), ROCK[0], P("trough"))
    return m


def far_ingots(P, at):
    m = Model()
    for name, c, x, h in (("ingots_copper", COPPERS[0], .9, .82), ("ingots_bronze", BRONZES[0], .8, .82), ("ingots_iron", IRON, .72, .5), ("ingots_brass", BRASSES[0], .5, .5)):
        m.part([(-x, -.48, 0), (x, -.48, 0), (x, .48, 0), (-x, .48, 0), (-x * .4, -.45, h), (x * .4, -.45, h), (x * .4, .45, h), (-x * .4, .45, h)],
               [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], c, place=P(name))
    m.lathe([(0, 0), (.95, 0), (.35, .8), (0, .85)], 6, BRASSES[1], SCRAP)
    return m


# ---- the rows. Within 1.3 m of the wall, like the other islands'

def row_a(m):
    """Bars in a crate, and a bell that waits for its clapper."""
    r = random.Random(2)
    p = AT(-.62, -.50, 0) @ TURN(3)
    bars(m, p, 6, 1.1, .75, crate(m, p, 1.1, .75, .62), .66, .09, (IRON, IRON_L, IRON_D), r)
    q = AT(.62, -.55, 0) @ TURN(-12)
    block(m, q, .80, .74, .42, ROCK[1], r)
    small_bell(m, q @ AT(0, 0, .424), .86)


def row_b(m):
    """Trough, bucket and tongs against the wall."""
    trough(m, AT(-.25, -.48, 0), 1.45, .74, .52)
    bucket(m, AT(.82, -.52, 0) @ TURN(20))
    tongs(m, AT(1.12, -.24, .005) @ TURN(-11, "X"), 1.05)


def row_c(m):
    """An anvil on its block of oak, and stones for the furnace."""
    m.lathe([(0, 0), (.36, 0), (.33, .10), (.32, .46), (0, .46)], 11, [WOODS[1], WOODS[1], WOODS[0], WOODS[2]], AT(-.55, -.55, 0))
    m.lathe([(.32, .33), (.345, .33), (.345, .39), (.32, .39)], 11, IRON, AT(-.55, -.55, 0), ring=True)
    anvil(m, AT(-.55, -.55, .464) @ TURN(8), .62)
    p = AT(.68, -.46, 0) @ TURN(-4)
    lumps(m, p, .95, .68, crate(m, p, .95, .68, .50, 2), random.Random(5))


def far_row(which):
    m = Model()
    if which == "b":
        m.box((-.97, -.85, 0), (.47, -.11, .52), ROCK[0])
    else:
        x = -.62 if which == "a" else .68
        m.box((x - .5, -.85, 0), (x + .5, -.13, .6), WOODS[0])
        m.box((-x - .3, -.85, 0), (-x + .3, -.25, .42), ROCK[1] if which == "a" else WOODS[1])
        m.box((-x - .26, -.80, .424), (-x + .26, -.32, .95), BELL if which == "a" else IRON)
    return m


if __name__ == "__main__":
    assert os.environ.get("PROPS_OUT"), "set PROPS_OUT to a folder outside kitewake/props"
    at, origin = marks()
    P = lambda name: Matrix.Translation(at[name][0]) @ TURN(at[name][1])

    def write(name, near, far, origin=(0, 0, 0)):
        start()
        for called, m in ((name, near), ("far_" + name, far)):
            m.object(called, origin).matrix_world = Matrix()
        export(name + ".glb")
    write("ladle_yard", yard(P, at), far_yard(P, at), origin)
    write("ladle_yard_ingots", ingots(P, at), far_ingots(P, at), origin)
    for which, build in (("a", row_a), ("b", row_b), ("c", row_c)):
        m = Model()
        build(m)
        write("ladle_row_" + which, m, far_row(which))
