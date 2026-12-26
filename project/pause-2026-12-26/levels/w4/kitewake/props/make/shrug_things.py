"""Everything loose round the potter's house of Shrug. From new-designs/house-shrug-gemini.jpg, by props.
Run: PROPS_OUT=<folder> <python with bpy> shrug_things.py

    shrug_yard       all of it, joined, so that it costs one draw. Origin: as shrug_house. The places are read from MARKS in the
                     house builder's shrug.py: if they move, run this again.
    shrug_row_a to d four arrangements for the row houses, each one draw: seller, tiler, cook, thrower. Let no two neighbours
                     be alike: a, b, c, d in turn does it. Origin: ground, at the wall.
In every thing: along the wall is X, out from the wall is -Y.
"""
import ast
import random
from kit import *

HOUSE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../project/environment/kitewake/shrug-house/shrug.py")
OAK, OAK_D, OAK_L = "#8a6d51", "#755b44", "#a5825f"
WOODS = (OAK, OAK_L, "#967759")
CLAYS = ("#c57a55", "#b86d4b", "#d28c64")             # fired pots; the wall behind them is lighter
INSIDE = "#6f3d2f"
TILES = ("#cd8661", "#bf7552", "#d6956f")
HEAP, HEAP_2 = "#b7613f", "#c77650"
PUMPKIN, PUMPKIN_2, STEM = "#e39238", "#d0802c", "#77804a"
AT = lambda x, y, z: Matrix.Translation((x, y, z))


# ---- pots: each shape as radius and height for a pot 1 high, radius 1 at its widest. The last three lead inside.

SHAPES = {
    "pot": [(0, 0), (.58, 0), (.90, .28), (1, .52), (.90, .74), (.66, .86), (.66, .91), (.80, 1), (.66, 1), (.52, .88), (0, .70)],
    "vase": [(0, 0), (.55, 0), (.92, .24), (1, .42), (.80, .62), (.46, .80), (.46, .88), (.66, 1), (.52, 1), (.33, .88), (0, .70)],
    "bowl": [(0, 0), (.42, 0), (.46, .10), (.80, .46), (.92, .78), (1, .80), (1, 1), (.88, 1), (.80, .80), (0, .34)],
    "cup": [(0, 0), (.80, 0), (.90, .45), (.88, .80), (1, .84), (1, 1), (.84, 1), (.76, .82), (0, .30)],
}


def pot(m, shape, x, y, z, r, h, colour, place, handles=0, sides=10, about=0.0):
    o = [(a * r, b * h) for a, b in SHAPES[shape]]
    inside = 2 if shape in ("bowl", "cup") else 2
    c = [colour] * (len(o) - 1 - inside) + [INSIDE] * inside
    here = place @ AT(x, y, z)
    m.lathe(o, sides, c, here @ Matrix.Rotation(math.radians(about), 4, "Z"))
    for s in (1, -1)[:handles]:
        neck, belly = (.44, .92) if shape == "vase" else (.72, .97)
        # Both ends go into the wall of the pot, so no hole shows.
        m.tube([here @ Vector(p) for p in ((s * r * neck * .92, 0, h * .84), (s * r * 1.12, 0, h * .84), (s * r * 1.16, 0, h * .60), (s * r * belly * .92, 0, h * .50))], .020 + r * .05, 5, colour, r * .16, 2)


# ---- roof tiles

ARCH = [(-.255, .035), (-.215, .10), (-.12, .15), (-.02, .145), (.075, .085), (.125, .025), (.195, .0), (.25, .035)]
THICK, PITCH = .042, .074


def tile(m, place, long, colour):
    n = len(ARCH)
    p = [Vector((x, y, z + t)) for y in (-long / 2, long / 2) for t in (0, THICK) for x, z in ARCH]
    a, b, c, d = 0, n, 2 * n, 3 * n                    # front low, front high, back low, back high
    f = []
    for i in range(n - 1):
        f += [(a + i, a + i + 1, b + i + 1, b + i), (c + i, d + i, d + i + 1, c + i + 1), (b + i, b + i + 1, d + i + 1, d + i), (a + i, c + i, c + i + 1, a + i + 1)]
    f += [(a, b, d, c), (a + n - 1, c + n - 1, d + n - 1, b + n - 1)]
    soft = [(q + i, r + i) for i in range(1, n - 1) for q, r in ((a, c), (b, d))]
    m.part(p, f, colour, soft, place=place)


def stack(m, x, y, z, count, place, r, long=.62):
    for k in range(count):
        tile(m, place @ AT(x + r.uniform(-.011, .011), y + r.uniform(-.018, .018), z + k * PITCH), long, TILES[r.choice((0, 0, 1, 1, 2))])


# ---- wooden things

def planks(m, x0, x1, y0, y1, z0, z1, count, place, shift=0, along=True):
    """Boards side by side with a hair between them; along: they run along X."""
    for k in range(count):
        c = WOODS[(k + shift) % 3]
        if along:
            a, b = y0 + (y1 - y0) * k / count, y0 + (y1 - y0) * (k + 1) / count
            m.box((x0 + .02 * (k % 2), a + .004, z0), (x1 - .015 * ((k + 1) % 2), b - .004, z1), c, place)
        else:
            a, b = x0 + (x1 - x0) * k / count, x0 + (x1 - x0) * (k + 1) / count
            m.box((a + .004, y0, z0), (b - .004, y1, z1), c, place)


def shelf(m, place, wide, pots, shift=0):
    planks(m, -wide / 2, wide / 2, -.42, .02, -.07, 0, 2, place, shift)
    for s in (-1, 1):
        x = s * (wide / 2 - .26)
        m.plate([(.02, -.072), (-.34, -.072), (-.34, -.12), (.0, -.36), (.02, -.36)], .07, OAK_D, place @ Matrix.Translation((x - .035, 0, 0)) @ SIDE)
    for i, (shape, r, h, handles) in enumerate(pots):
        x = -wide / 2 + wide * (i + .5) / len(pots)
        pot(m, shape, x * .92, -max(.215, r + .02), .001, r, h, CLAYS[(i + shift) % 3], place, handles, about=17 * i)


SIDE = Matrix(((0, 0, 1, 0), (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1)))   # an outline of (out, up) stands across the wall


def bench(m, place, high):
    planks(m, -.75, .75, -.25, .25, high - .07, high, 2, place)
    for s in (-1, 1):                                  # board legs that stand a little outwards
        a, b = .56, .66
        p = [(s * a - .035, -.17, high - .072), (s * a + .035, -.17, high - .072), (s * a + .035, .17, high - .072), (s * a - .035, .17, high - .072)]
        d = (high + .3) / high * (b - a)
        q = [(s * (a + d) - .035, -.23, -.3), (s * (a + d) + .035, -.23, -.3), (s * (a + d) + .035, .23, -.3), (s * (a + d) - .035, .23, -.3)]
        m.part([Vector(v) for v in p + q], [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], OAK_D, place=place)


def rack(m, place, wide, deep):
    for s in (-1, 1):
        m.box((s * wide * .33 - .07, -deep / 2 + .06, -.3), (s * wide * .33 + .07, deep / 2 - .06, .10), OAK_D, place)
    planks(m, -wide / 2, wide / 2, -deep / 2, deep / 2, .102, .16, 4, place)


def table(m, place):
    w, d, h = 1.15, .55, .85
    planks(m, -w, w, -d, d, h - .07, h, 4, place)
    for x in (-w + .14, w - .14):
        for y in (-d + .13, d - .13):
            m.box((x - .06, y - .06, -.3), (x + .06, y + .06, h - .072), OAK_D, place)
        m.box((x - .035, -d + .192, .20), (x + .035, d - .192, .29), OAK, place)
    for y in (-d + .13, d - .13):
        m.box((-w + .202, y - .035, h - .20), (w - .202, y + .035, h - .074), OAK, place)
    m.box((-w + .177, -.04, .205), (w - .177, .04, .285), OAK, place)
    m.box((-.52, -.24, h + .002), (.02, .22, h + .04), OAK_L, place @ Matrix.Rotation(.10, 4, "Z"))
    pot(m, "pot", -.22, -.03, h + .041, .155, .34, HEAP_2, place)
    m.box((.40, -.20, h + .002), (.92, .28, h + .04), OAK_L, place @ Matrix.Rotation(-.07, 4, "Z"))
    lump(m, place @ AT(.64, -.01, h + .035), .21, .20, 9, random.Random(4))


def lump(m, place, r, h, sides, dice):
    """Clay as it was thrown down: no two sides alike."""
    turn = [dice.uniform(.86, 1.12) for _ in range(sides)]
    p, f, c = [], [], []
    for q, z in ((1, 0), (.90, .30), (.52, .72), (.20, .97)):
        for i in range(sides):
            a = math.tau * i / sides + dice.uniform(-.07, .07)
            k = q * r * turn[i] * dice.uniform(.93, 1.07)
            p.append(Vector((k * math.cos(a), k * math.sin(a), h * z * dice.uniform(.94, 1.06) if z else 0)))
    for j in range(3):
        for i in range(sides):
            n = (i + 1) % sides
            f.append((j * sides + i, j * sides + n, (j + 1) * sides + n, (j + 1) * sides + i))
            c.append((HEAP, HEAP, HEAP_2)[j])
    f += [tuple(reversed(range(sides))), tuple(3 * sides + i for i in range(sides))]
    c += [HEAP, HEAP_2]
    soft = [(j * sides + i, (j + 1) * sides + i) for j in range(3) for i in range(sides) if i % 2]
    m.part(p, f, c, soft, place=place)


def pumpkin(m, place, r, h, seed):
    ribs, dice = 9, random.Random(seed)
    n = ribs * 2
    p, f, c = [], [], []
    rings = ((.45, .02), (.88, .20), (1, .48), (.86, .78), (.42, .95), (.14, .90))
    for q, z in rings:
        for i in range(n):
            a = math.tau * i / n
            k = r * q * (1 if i % 2 else .90)
            p.append(Vector((k * math.cos(a), k * math.sin(a), h * z * (1 if i % 2 else .985))))
    for j in range(len(rings) - 1):
        for i in range(n):
            t = (i + 1) % n
            f.append((j * n + i, j * n + t, (j + 1) * n + t, (j + 1) * n + i))
            c.append(PUMPKIN if (i // 2) % 3 else other(PUMPKIN, 7))
    last = (len(rings) - 1) * n
    f += [tuple(reversed(range(n))), tuple(last + i for i in range(n))]
    c += [PUMPKIN_2, PUMPKIN_2]
    soft = [(j * n + i, j * n + (i + 1) % n) for j in range(1, len(rings) - 1) for i in range(n)] + [(j * n + i, (j + 1) * n + i) for j in range(len(rings) - 1) for i in range(1, n, 2)]
    m.part(p, f, c, soft, place=place)
    lean = dice.uniform(-.08, .08)
    m.tube([place @ Vector(v) for v in ((0, 0, h * .86), (.01, 0, h * .86 + r * .35), (.05 + lean, -.03, h * .86 + r * .62))], .028 + r * .05, 5, STEM, .03, 2)


def rain_barrel(m, place):
    n = 14
    o = [(0, -.12), (.37, -.12), (.385, 0), (.455, .28), (.465, .50), (.43, .74), (.375, .93), (.325, .93), (.37, .76), (0, .76)]
    m.lathe(o, n, [OAK_D] * 6 + [OAK_L, OAK_D, "#5f7f8c"], place)
    points, faces, colours, soft, quiet = m.parts[-1]
    for i, face in enumerate(faces):                   # every second stave lighter; the game draws the seams
        mid = place.inverted() @ (sum((points[q] for q in face), Vector()) / len(face))
        if math.hypot(mid.x, mid.y) > .37 and len(face) == 4 and colours[i] == OAK_D and int((math.atan2(mid.y, mid.x) % math.tau) / math.tau * n) % 2:
            colours[i] = OAK
    for z0, z1, a, b in ((.10, .17, .410, .428), (.44, .51, .463, .464), (.72, .79, .434, .416)):
        m.lathe([(a - .06, z0), (a + .016, z0), (b + .016, z1), (b - .06, z1)], n, IRON, place, ring=True)


def fence(m, place, wall):
    bar = lambda a, b, wide, high, colour: m.beam(place @ Vector(a), place @ Vector(b), wide, high, colour, place.to_3x3() @ Vector((0, 1, 0)))
    for x, lean in ((-.42, .03), (.62, -.02)):
        bar((x, 0, -.4), (x + lean, .02, .95), .12, .12, OAK)
    bar((-.62, -.09, .60), (.86, -.09, .66), .07, .10, OAK_L)
    for k, (x, high) in enumerate(((-.72, 1.15), (-.90, 1.02))):      # two boards against the end of the house
        bar((x, wall + .34 + .06 * k, -.02), (x + .05, wall + .035 + .05 * k, high), .17, .04, WOODS[k])


# ---- the yard

UPPER = [("pot", .17, .36, 0), ("vase", .155, .42, 1), ("vase", .12, .27, 0), ("pot", .17, .33, 0)]
LOWER = [("cup", .145, .27, 0), ("cup", .105, .19, 0), ("cup", .14, .38, 0), ("bowl", .19, .24, 0)]
LONG = ([("bowl", .25, .28, 0), ("vase", .16, .40, 0), ("cup", .20, .34, 0), ("vase", .21, .50, 1)],
        [("bowl", .26, .24, 0), ("vase", .17, .42, 0), ("vase", .15, .38, 0), ("bowl", .26, .22, 0)],
        [("bowl", .25, .34, 0), ("vase", .15, .44, 0), ("vase", .19, .46, 1), ("bowl", .25, .27, 0)])


def bench_left(m, place):
    bench(m, place, .55)
    pot(m, "pot", -.42, -.01, .551, .21, .55, CLAYS[0], place, 2)
    pot(m, "bowl", .05, .0, .551, .22, .27, CLAYS[2], place)
    pot(m, "bowl", .50, -.02, .551, .15, .18, CLAYS[1], place)
    pot(m, "cup", -.24, .0, -.03, .22, .40, CLAYS[1], place)
    pot(m, "cup", .25, .02, -.03, .20, .36, CLAYS[0], place)


def bench_right(m, place):
    bench(m, place, .48)
    pot(m, "bowl", -.40, .0, .481, .26, .32, CLAYS[0], place)
    pot(m, "vase", .10, .0, .481, .17, .52, CLAYS[1], place)
    pot(m, "vase", .48, -.01, .481, .19, .55, CLAYS[2], place)
    r = random.Random(2)
    stack(m, -.27, -.02, -.02, 3, place, r, .44)
    stack(m, .27, .0, -.02, 3, place, r, .44)


def tiles_1(m, place, leaning=True):
    r = random.Random(3)
    rack(m, place, 1.7, 1.0)
    stack(m, -.40, -.12, .163, 7, place, r)
    stack(m, .36, -.10, .163, 5, place, r)
    if leaning:
        tile(m, place @ AT(-.02, .40, .55) @ Matrix.Rotation(math.radians(-82), 4, "X"), .74, TILES[2])


def tiles_2(m, place):
    r = random.Random(8)
    rack(m, place, 2.2, 1.1)
    tile(m, place @ AT(-.70, -.05, .162) @ Matrix.Rotation(.12, 4, "Z"), .62, TILES[0])
    stack(m, -.04, .04, .163, 5, place, r)
    stack(m, .62, .02, .163, 4, place, r)


def jars_floor(m, place):                              # in front of the lowest shelf, which hangs lower than they are high
    for i, (x, h, r) in enumerate(((-.66, .70, .30), (.02, .66, .29), (.64, .62, .27))):
        pot(m, "pot", x, -.29, -.03, r, h, CLAYS[(i + 1) % 3], place, about=11 * i)


def clay(m, place, r, h, seed):
    dice = random.Random(seed)
    lump(m, place @ AT(0, 0, -.06), r, h + .06, 11, dice)
    for a in (dice.uniform(3.4, 4.2), dice.uniform(5.2, 6.0)):       # crumbs
        lump(m, place @ AT(r * 1.25 * math.cos(a), r * 1.25 * math.sin(a), -.03), .075, .09, 5, dice)


def marks():
    text = open(HOUSE).read()
    tree = ast.parse(text)
    known, found = {"math": math}, None
    for node in tree.body:                             # its few plain numbers, then the list
        if isinstance(node, ast.Assign):
            try:
                exec(compile(ast.Module([node], []), HOUSE, "exec"), known)
            except Exception:
                continue
    found = known["MARKS"]
    return {n: (Vector(p), t) for n, p, t, *_ in found}, Vector(known["ORIGIN"]), known


def yard():
    m = Model()
    at, origin, known = marks()
    P = lambda name: Matrix.Translation(at[name][0]) @ Matrix.Rotation(math.radians(at[name][1]), 4, "Z")
    rain_barrel(m, P("barrel"))
    bench_left(m, P("bench_left"))
    bench_right(m, P("bench_right"))
    shelf(m, P("shelf_gable_1"), 1.5, UPPER)
    shelf(m, P("shelf_gable_2"), 1.5, LOWER, 1)
    for k in range(3):
        shelf(m, P(f"shelf_long_{k + 1}"), 3.0, LONG[k], k)
    for k, (r, h) in enumerate(((.36, .50), (.25, .33), (.40, .62), (.215, .34))):
        pumpkin(m, P(f"pumpkin_{k + 1}") @ AT(0, -.19 if k == 2 else 0, 0), r, h, k)   # the largest clears the window sill
    jars_floor(m, P("jars_floor"))
    table(m, P("table"))
    tiles_1(m, P("tiles_1"))
    tiles_2(m, P("tiles_2"))
    clay(m, P("clay_1"), .52, .45, 5)
    clay(m, P("clay_2"), .38, .35, 6)
    fence(m, P("fence"), known["L"] - at["fence"][0].y)
    pot(m, "pot", 0, 0, -.03, .37, .87, CLAYS[0], P("jar_big"), sides=12)
    return m, origin


def far_yard():
    """Beyond 150 m a pot is a pixel: rows of pots are blocks in the pots' colour."""
    m = Model()
    at, origin, known = marks()
    P = lambda name: Matrix.Translation(at[name][0]) @ Matrix.Rotation(math.radians(at[name][1]), 4, "Z")
    m.lathe([(0, 0), (.38, 0), (.46, .5), (.36, .93), (0, .93)], 6, OAK, P("barrel"))
    for name, w, h in (("bench_left", .75, .55), ("bench_right", .75, .48)):
        m.box((-w, -.25, h - .08), (w, .25, h), OAK, P(name))
        m.box((-.6, -.2, 0), (.6, .2, h - .09), CLAYS[1], P(name))
        m.box((-.6, -.16, h + .01), (.6, .16, h + .36), CLAYS[0], P(name))
    for name, w in (("shelf_gable_1", .75), ("shelf_gable_2", .75), ("shelf_long_1", 1.5), ("shelf_long_2", 1.5), ("shelf_long_3", 1.5)):
        m.box((-w, -.42, -.07), (w, 0, 0), OAK, P(name))
        for i in range(4):
            x, r = w * (-.70 + i * .47), .14 * (1.3 if w > 1 else 1)
            m.lathe([(0, .01), (r, .16), (r * .7, .34), (0, .34)], 5, CLAYS[i % 2], P(name) @ AT(x, -.21, 0))
    for k, (r, h) in enumerate(((.36, .50), (.25, .33), (.40, .62), (.215, .34))):
        m.lathe([(0, 0), (r, h * .5), (0, h)], 6, PUMPKIN, P(f"pumpkin_{k + 1}"))
    m.box((-.95, -.25, 0), (.95, .25, .6), CLAYS[0], P("jars_floor"))
    m.box((-1.15, -.55, .72), (1.15, .55, .85), OAK, P("table"))
    for x in (-1, 1):
        m.box((x - .06, -.42, 0), (x + .06, .42, .71), OAK_D, P("table"))
    for name, x0, x1, w in (("tiles_1", -.65, .62, .85), ("tiles_2", -.3, .88, 1.1)):
        m.box((-w, -.5, 0), (w, .5, .16), OAK, P(name))
        m.box((x0, -.4, .17), (x1, .2, .62), TILES[1], P(name))
    for name, r, h in (("clay_1", .5, .45), ("clay_2", .38, .35), ("jar_big", .36, .85)):
        m.lathe([(0, 0), (r, 0), (r * .8, h * .5), (0, h)], 6, HEAP if "clay" in name else CLAYS[0], P(name))
    m.box((-.5, -.06, .5), (.7, .06, .72), OAK, P("fence"))
    return m, origin


# ---- the row houses: four arrangements, each one draw. Origin: ground, at the wall, in their middle. At most 2.6 m wide.

def row_a(m):
    """The seller: a shelf over a bench, roof tiles below."""
    shelf(m, AT(0, 0, 1.62), 1.7, UPPER)
    bench_right(m, AT(-.15, -.36, 0))
    pot(m, "pot", 1.0, -.36, -.03, .24, .56, CLAYS[2], Matrix())


def row_b(m):
    """The tiler: a rack with two stacks, a spare tile and a jar of water."""
    tiles_1(m, AT(-.42, -.66, 0))
    pot(m, "pot", .92, -.42, -.03, .33, .78, CLAYS[1], Matrix(), sides=12)


def row_c(m):
    """The cook: two shelves, pumpkins on the ground."""
    shelf(m, AT(-.45, 0, 1.75), 1.5, LOWER, 1)
    shelf(m, AT(-.45, 0, 1.08), 1.5, [LONG[1][0], LONG[1][2], LONG[2][3]], 2)
    for x, y, r, h, s in ((-.85, -.45, .36, .50, 1), (-.18, -.36, .25, .33, 2), (.80, -.48, .40, .60, 5)):
        pumpkin(m, AT(x, y, -.03), r, h, s)


def row_d(m):
    """The thrower: jars drying, clay on the ground, boards against the wall."""
    for k, (x, high) in enumerate(((.62, 1.75), (.84, 1.60), (1.10, 1.82))):
        m.beam((x, -.42 - .02 * k, -.03), (x + .04, -.035, high), .19, .04, WOODS[k], (0, 1, 0))
    for i, (x, y, h, r) in enumerate(((-.98, -.40, .72, .29), (-.36, -.36, .60, .26), (-.66, -.92, .52, .23))):
        pot(m, "pot" if i else "vase", x, y, -.03, r, h, CLAYS[i], Matrix(), 2 if i == 0 else 0, about=13 * i)
    clay(m, AT(.35, -.95, 0), .42, .36, 9)


ROWS = {"a": row_a, "b": row_b, "c": row_c, "d": row_d}


def far_row(which):
    m = Model()
    shelf_at = lambda x, z, w: (m.box((x - w, -.42, z - .07), (x + w, 0, z), OAK), m.box((x - w * .85, -.34, z + .01), (x + w * .85, -.09, z + .28), CLAYS[0]))
    if which == "a":
        shelf_at(0, 1.62, .85)
        m.box((-.9, -.61, .40), (.6, -.11, .48), OAK)
        m.box((-.7, -.56, -.2), (.4, -.16, .39), TILES[1])
        m.box((-.75, -.5, .49), (.5, -.2, .92), CLAYS[1])
    elif which == "b":
        m.box((-1.27, -1.16, -.2), (.43, -.16, .16), OAK)
        m.box((-1.08, -1.08, .17), (.2, -.45, .66), TILES[1])
        m.lathe([(0, 0), (.32, .4), (.22, .75), (0, .75)], 6, CLAYS[1], AT(.92, -.42, 0))
    elif which == "c":
        shelf_at(-.45, 1.75, .75)
        shelf_at(-.45, 1.08, .75)
        for x, y, r, h in ((-.85, -.45, .36, .5), (-.18, -.36, .25, .33), (.80, -.48, .40, .6)):
            m.lathe([(0, 0), (r, h * .5), (0, h)], 6, PUMPKIN, AT(x, y, 0))
    else:
        m.box((-1.25, -1.1, 0), (-.1, -.12, .6), CLAYS[0])
        m.beam((.85, -.44, 0), (.89, -.05, 1.7), .62, .05, OAK, (0, 1, 0))
        m.lathe([(0, 0), (.42, 0), (0, .36)], 6, HEAP, AT(.35, -.95, 0))
    return m


if __name__ == "__main__":
    assert os.environ.get("PROPS_OUT"), "set PROPS_OUT to a folder outside kitewake/props"
    start()
    near, origin = yard()
    far, _ = far_yard()
    for name, m in (("shrug_yard", near), ("far_shrug_yard", far)):
        m.object(name, origin).location = (0, 0, 0)
    export("shrug_yard.glb")
    for which, build in ROWS.items():
        start()
        m = Model()
        build(m)
        m.object("shrug_row_" + which)
        far_row(which).object("far_shrug_row_" + which)
        export(f"shrug_row_{which}.glb")
