"""Halfloaf's market: stacked cargo, stalls, handcarts; for environment B. By props. Large plain shapes: thirty stacks stand in one view.
Run: RAW=<folder> <python with bpy> market.py , then SOURCE=<folder> PROPS_OUT=<folder> round.py <names>
Origin: ground, middle. Buyers and carter stand at +Z in the game (here -Y); a metre is free behind a stall's table.
"""
import math, os, random, sys
os.environ.setdefault("PROPS_OUT", os.environ.get("RAW", "."))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../../kitewake/props/make"))
import bpy
from mathutils import Matrix, Vector
from kit import Model, start, export

OAK, OAK_IN, IRON, ROPE = ("#987657", "#a48261", "#89694d"), "#5f4736", "#54565a", "#8f7349"
SACK, SACK_L, STRAW = "#c6aa75", "#d5bb8a", "#be9862"
CREAM, BLUE, CORAL, OCHRE = "#efe2c8", "#7693a8", "#b8745f", "#c5a264"
CRUST, CRUST_L, CHEESE, RIND, CLAY, CLAY_2 = "#b98350", "#d0a068", "#e3c98c", "#c9995c", "#b9805f", "#c99474"
AT = lambda x, y, z=0, a=0: Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(a), 4, "Z")


def crate(m, x, y, z, place, k=0):
    """Boards in a frame, the lid flat. Middle of its foot at `place`."""
    a, b, c = OAK[k % 3], OAK[(k + 1) % 3], OAK[(k + 2) % 3]
    m.box((-x / 2 + .04, -y / 2 + .04, 0), (x / 2 - .04, y / 2 - .04, z - .06), a, place)
    m.box((-x / 2, -y / 2, z - .10), (x / 2, y / 2, z), b, place)
    for s in (-1, 1):
        m.box((s * x / 2 - (.12 if s > 0 else 0), -y / 2, 0), (s * x / 2 + (.12 if s < 0 else 0), y / 2, z - .10), c, place)
    m.box((-x / 2 + .12, -y / 2 + .005, z * .36), (x / 2 - .12, y / 2 - .005, z * .36 + .13), b, place)


def lying(m, x, y, z, place, colour):
    """A full sack on its side, pressed flat above and below."""
    p, f, n = [], [], 8
    for s, q, h in ((-.5, .42, .34), (-.33, 1.0, 1.0), (.33, 1.0, 1.0), (.5, .42, .34)):
        for i in range(n):
            t = math.tau * (i + .5) / n
            p.append((s * x, q * y / 2 * max(-1, min(1, math.cos(t) * 1.12)), z / 2 + h * z / 2 * max(-1, min(1, math.sin(t) * 1.35))))
    for k in range(3):
        f += [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for i in range(n)]
    f += [tuple(range(n))[::-1], tuple(3 * n + i for i in range(n))]
    m.part(p, f, colour, place=place)


def barrel(m, r, h, place):
    out = [(0, 0), (.82, 0), (.93, .20), (.98, .32), (.98, .68), (.93, .80), (.82, 1), (0, 1)]
    m.lathe([(a * r, b * h) for a, b in out], 9, [OAK[2], OAK[0], IRON, OAK[1], IRON, OAK[0], OAK[1]], place)


def drape(m, xs, ys, high, hem, colour, place, dice):
    """A thin cloth over things, its edges hanging in folds. high(x, y): how high it lies. hem(x, y): how high its edge ends."""
    nx, ny, wide, deep = len(xs) - 1, len(ys) - 1, 2 * xs[-1], 2 * ys[-1]
    p, f, row = [(x, y, high(x, y)) for y in ys for x in xs], [], nx + 1
    f += [(j * row + i, j * row + i + 1, (j + 1) * row + i + 1, (j + 1) * row + i) for j in range(ny) for i in range(nx)]
    rim = list(range(row)) + [j * row + nx for j in range(1, ny)] + [ny * row + i for i in range(nx, -1, -1)] + [j * row for j in range(ny - 1, 0, -1)]
    n = len(rim)
    for ring in (1, 2):
        for q, r in enumerate(rim):
            x, y, z = p[r]
            sx, sy = (x > wide / 2 - .01) - (x < -wide / 2 + .01), (y > deep / 2 - .01) - (y < -deep / 2 + .01)
            corner = sx != 0 and sy != 0
            out = (.03, .05)[ring - 1] + (.05 * ring if corner else (.035 * ring if q % 2 else 0))
            low = hem(x, y) - (.12 if corner else 0) + dice.uniform(-.03, .03)
            p.append((x + sx * out, y + sy * out, z - .10 if ring == 1 else low))
    base = (ny + 1) * row
    for q in range(n):
        w = (q + 1) % n
        f += [(rim[q], base + q, base + w, rim[w]), (base + q, base + n + q, base + n + w, base + w), (base + n + q, len(p), base + n + w)]
    p.append((0, 0, min(v[2] for v in p) + .1))
    m.part(p, f, colour, place=place)


def roped(m, at, y, z, r=.028):
    """A rope round the stack, across it."""
    for a, b in (((at, -y / 2, 0), (at, -y / 2, z)), ((at, -y / 2, z), (at, y / 2, z)), ((at, y / 2, z), (at, y / 2, 0))):
        a, b = Vector(a), Vector(b)
        w = (b - a).normalized() * r
        t = r * (2 if a.z == b.z else 1.8)
        m.beam(a - w, b + w, t, t, ROPE, (1, 0, 0))


def cargo_a():
    m, d = Model(), random.Random(3)
    crate(m, 1.22, 1.62, .88, AT(-.56, 0, 0, 1), 0)
    crate(m, 1.04, 1.50, .88, AT(.62, -.03, 0, -2), 2)
    crate(m, 1.02, 1.44, .72, AT(-.52, .02, .88, -3), 1)
    for x, y, z in ((.62, -.40, .87), (.62, .38, .87), (.62, -.38, 1.23), (.62, .39, 1.23)):
        lying(m, 1.12, .76, .38, AT(x, y, z, d.uniform(-4, 4)), (SACK, SACK_L)[int(z * 10) % 2])
    roped(m, -.52, 1.50, 1.60)
    return m


def cargo_b():
    m, d = Model(), random.Random(4)
    crate(m, 1.12, 1.62, .98, AT(-.60, 0, 0, -1), 1)
    for y in (-.40, .41):
        barrel(m, .39, .98, AT(.38, y, 0, d.uniform(0, 90)))
    crate(m, .36, 1.56, .98, AT(.98, 0, 0, 1), 2)
    m.box((-1.12, -.76, .98), (1.12, .76, 1.05), OAK[2])
    m.box((-.92, -.56, 1.05), (.92, .56, 1.42), SACK)
    lump = lambda x, y: 1.09 if abs(x) > 1.1 or abs(y) > .75 else 1.52 + .03 * math.cos(x * 5 + y * 3)
    drape(m, [-1.21, -.99, -.5, 0, .5, .99, 1.21], [-.85, -.63, -.2, .2, .63, .85], lump, lambda x, y: .70 + .07 * math.sin(4 * x + 2 * y), BLUE, AT(0, 0), d)
    for x in (-.55, .42):                                            # tied down over the cloth
        side = lambda s: [(x, s * .99, .72), (x, s * .945, 1.0), (x, s * .87, 1.11), (x, s * .635, lump(x, .63) + .03)]
        m.tube(side(-1) + [(x, 0, 1.585)] + side(1)[::-1], .020, 4, ROPE)
    return m


def far_cargo(cloth):
    m = Model()
    m.box((-1.17, -.78, 0), (.04, .78, .92), OAK[0])
    m.box((.10, -.76, 0), (1.15, .76, .92), OAK[2] if not cloth else OAK[1])
    if cloth:
        m.box((-1.08, -.74, .92), (1.08, .74, 1.58), BLUE)
    else:
        m.box((-1.02, -.70, .92), (0, .70, 1.6), OAK[1]); m.box((.06, -.74, .92), (1.16, .74, 1.58), SACK)
    return m


def awning(m, colour, cols=6, rows=2):
    """Striped cloth from the low front poles to the high back ones, hanging a little, with a cut edge in front."""
    wide, y0, y1, z0, z1 = 3.0, -1.02, .92, 2.22, 2.86
    for c in range(cols):
        a, b = -wide / 2 + wide * c / cols, -wide / 2 + wide * (c + 1) / cols
        p, f = [], []
        sag = lambda x, t: -.10 * math.sin(math.pi * t) * (1 - .3 * abs(math.sin(math.pi * 2 * (x / wide + .5))))
        line = [(y0 + (y1 - y0) * k / rows, z0 + (z1 - z0) * k / rows, k / rows) for k in range(rows + 1)]
        for up in (.018, -.018):
            for y, z, t in line:
                p += [(a, y, z + sag(a, t) + up), (b, y, z + sag(b, t) + up)]
        n = 2 * (rows + 1)
        for k in range(rows):
            i = 2 * k
            f += [(i, i + 1, i + 3, i + 2), (n + i, n + i + 2, n + i + 3, n + i + 1)] + [(i, i + 2, n + i + 2, n + i)] * (c == 0) + [(i + 1, n + i + 1, n + i + 3, i + 3)] * (c == cols - 1)
        f += [(0, n, n + 1, 1), (n - 2, n - 1, 2 * n - 1, 2 * n - 2)]
        m.part(p, f, colour if c % 2 else CREAM)
        m.plate([(a + .012, 0), (a + .012, -.17), ((a + b) / 2, -.27), (b - .012, -.17), (b - .012, 0)], .03, colour if c % 2 else CREAM, Matrix.Translation((0, y0 + .01, z0 + .015)) @ Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1))))


def stall(goods, colour):
    m, d = Model(), random.Random(goods)
    for s in (-1, 1):
        m.rod((s * 1.38, -.96, 0), (s * 1.38, -.96, 2.24), .045, 5, OAK[2])
        m.rod((s * 1.38, .90, 0), (s * 1.38, .90, 2.86), .045, 5, OAK[2])
        m.beam((s * 1.10, -.85, 0), (s * 1.10, -.60, .84), .09, .06, OAK[0], (1, 0, 0))
        m.beam((s * 1.10, .10, 0), (s * 1.10, -.18, .84), .09, .06, OAK[0], (1, 0, 0))
    m.box((-1.34, -.92, .84), (1.34, .14, .91), OAK[1])
    m.box((-1.30, -.905, .52), (1.30, -.86, .84), OAK[0])
    awning(m, colour)
    top = .91
    if goods == 1:                                                         # bread and cheese
        for i in range(7):
            x, y = -1.08 + .30 * (i % 4), -.66 + .36 * (i // 4)
            m.lathe([(0, 0), (.15, .035), (.105, .125), (0, .155)], 6, [CRUST, CRUST, CRUST_L], AT(x + .13 * (i // 4), y, top, d.uniform(0, 60)) @ Matrix.Scale(1.25, 4, (0, 1, 0)))
        for x, y, z, r in ((.42, -.55, 0, .21), (.42, -.55, .13, .19), (.90, -.62, 0, .22), (.72, -.16, 0, .20), (.72, -.16, .13, .18)):
            m.lathe([(0, 0), (r, 0), (r, .125), (0, .125)], 8, [RIND, RIND, CHEESE], AT(x, y, top + z))
    elif goods == 2:                                                       # pots
        for i, (x, y, k) in enumerate(((-1.02, -.55, 1.1), (-.60, -.24, 1.35), (.16, -.42, 1.25), (.58, -.66, .85), (.98, -.36, 1.15))):
            line = [(0, 0), (.09, 0), (.155, .13), (.075, .30), (.105, .35), (0, .29)]
            m.lathe([(a * k, b * k) for a, b in line], 8, [(CLAY, CLAY_2)[i % 2]] * 4 + [OAK_IN], AT(x, y, top))
    else:                                                                  # cloth: bales and folded pieces
        for i, c in enumerate((BLUE, CREAM, CORAL, OCHRE, BLUE)):
            x, z = (-.98 + .27 * i, 0) if i < 3 else (-.845 + .27 * (i - 3), .235)
            m.rod((x, -.80, top + .135 + z), (x, .04, top + .135 + z), .133, 8, c)
        for x, n in ((.22, 3), (.66, 4), (1.06, 2)):
            for k in range(n):
                m.box((x - .19, -.72 + .02 * (k % 2), top + .075 * k), (x + .19, -.20, top + .075 * k + .068), (OCHRE, CREAM, CORAL, BLUE)[(k + n) % 4])
    return m


def far_stall(colour):
    m = Model()
    m.box((-1.34, -.9, .5), (1.34, .1, .95), OAK[1])
    m.box((-1.42, -.99, 0), (-1.34, -.91, 2.2), OAK[2]); m.box((1.34, -.99, 0), (1.42, -.91, 2.2), OAK[2])
    m.part([(-1.5, -1.0, 2.05), (1.5, -1.0, 2.05), (1.5, .92, 2.86), (-1.5, .92, 2.86), (-1.5, -1.0, 2.24), (1.5, -1.0, 2.24)], [(0, 1, 5, 4), (4, 5, 2, 3), (1, 0, 3, 2), (0, 4, 3), (1, 2, 5)], colour)
    return m


def wheel(m, x):
    turn = Matrix.Translation((x, 0, .52)) @ Matrix.Rotation(math.pi / 2, 4, "Y")
    m.lathe([(.41, -.035), (.52, -.035), (.52, .035), (.41, .035)], 11, [OAK[2], IRON, OAK[2], OAK[2]], turn, ring=True)
    m.lathe([(0, -.09), (.085, -.09), (.085, .09), (0, .09)], 6, OAK[0], turn)
    for k in range(3):
        a = math.pi * k / 3 + .2
        w = Vector((0, math.cos(a), math.sin(a))) * .43
        at = Vector((x, 0, .52))
        m.beam(at - w, at + w, .055, .045, OAK[1], (1, 0, 0))


def cart(full):
    """A handcart; one pulls it by the bar in front. It rests on a prop."""
    m, d = Model(), random.Random(6)
    for x in (-.60, .60):
        wheel(m, x)
    m.rod((-.6, 0, .52), (.6, 0, .52), .035, 6, IRON)
    m.box((-.48, -.72, .60), (.48, 1.02, .67), OAK[1])
    for s in (-1, 1):
        m.beam((s * .40, 1.0, .58), (s * .34, -1.52, .66), .07, .08, OAK[2])
        m.box((s * .50 - .025, -.72, .64), (s * .50 + .025, 1.02, .98), OAK[0])
    m.box((-.52, .99, .64), (.52, 1.04, .98), OAK[2]); m.box((-.52, -.75, .64), (.52, -.70, .90), OAK[2])
    m.beam((-.44, -1.46, .66), (.44, -1.46, .66), .055, .055, OAK[0])
    m.beam((0, -.66, .62), (0, -.80, 0), .07, .06, OAK[2], (1, 0, 0))
    if full:
        for x, y, z, a in ((0, -.34, .67, 2), (0, .22, .67, -3), (.02, .74, .67, 3), (0, .12, .97, -4)):
            lying(m, .92, .56, .32, AT(x, y, z, a), (SACK, SACK_L)[int(a) % 2])
    return m


def far_cart(full):
    m = Model()
    for x in (-.6, .6):
        m.rod((x - .035, 0, .52), (x + .035, 0, .52), .52, 6, OAK[2])
    m.box((-.52, -.74, .58), (.52, 1.04, .92), OAK[0])
    if full:
        m.box((-.44, -.58, .92), (.44, .98, 1.26), SACK)
    return m


NAMES = {"halfloaf_cargo_a": (cargo_a, lambda: far_cargo(False)), "halfloaf_cargo_b": (cargo_b, lambda: far_cargo(True)),
         "halfloaf_stall_a": (lambda: stall(1, OCHRE), lambda: far_stall("#dac296")), "halfloaf_stall_b": (lambda: stall(2, CORAL), lambda: far_stall("#d7ad93")), "halfloaf_stall_c": (lambda: stall(3, BLUE), lambda: far_stall("#b2bab8")),
         "halfloaf_cart": (lambda: cart(True), lambda: far_cart(True)), "halfloaf_cart_empty": (lambda: cart(False), lambda: far_cart(False))}
if __name__ == "__main__":
    for name, (near, away) in NAMES.items():
        start(); near().object(name); away().object("far_" + name); export(name)
