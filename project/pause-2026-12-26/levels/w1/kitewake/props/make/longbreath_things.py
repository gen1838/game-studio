"""Everything loose round the bakery of Long Breath. From new-designs/house-longbreath-gemini.jpg, by props.
Run: PROPS_OUT=<folder> <python with bpy> longbreath_things.py

    longbreath_yard        what always stands there, joined: two piles of split firewood under the shed, basket, barrel, chopping block, crate with lids. Origin: as longbreath_house
    longbreath_sledge      the sledge, apart, because it stands on open ground. Origin: ground, under its middle; its front to +X
    longbreath_row_a to c  three arrangements for the row houses, without people. Origin: ground, at the wall, which is behind (+Y)
Places are read from MARKS in the house builder's breath.py: if they move, run this again. SNOW = False leaves all snow off.
"""
from halfloaf_things import AT, IRON, IRON_L, OAK, OAK_IN, ROPE, ROPE_D, TURN, barrel, basket, box_crate, far_round
from kit import *
import ast
import random

HOUSE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../project/environment/kitewake/longbreath-house/breath.py")
SNOW = True
WHITE, WHITE_D = "#eef3f8", "#dfe8f1"
BARK, CUT, CUT_D = ("#7d5b41", "#8b684a", "#70503a"), ("#d3a468", "#c99a60", "#dbb078"), "#b5834e"
DARK = "#59432f"
PINE = ("#94714f", "#a07c58", "#866546")
CHIPS = ("#a98a63", "#b8986f")
COAL, COAL_L = "#45423f", "#55514d"


def marks():
    known = {"math": math}
    for node in ast.parse(open(HOUSE).read()).body:
        if isinstance(node, ast.Assign):
            names = [e.id for t in node.targets for e in (t.elts if isinstance(t, ast.Tuple) else [t]) if isinstance(e, ast.Name)]
            if set(names) & {"W", "XR", "ORIGIN", "MARKS"}:
                exec(compile(ast.Module([node], []), HOUSE, "exec"), known)
    return {n: (Vector(p), t, size) for n, p, t, size, _ in known["MARKS"]}, known["ORIGIN"]


# ---- parts. x along the wall, -y away from it, the origin in the middle on the ground

def log(m, place, r, long, dice, bark):
    """A split log along -Y, its cut face at y = 0: a wedge with a round back of bark, two rings of growth on the face, painted without ink: many small lines turn black from afar."""
    kind = dice.random()
    if kind < .62:                                                             # a quarter
        shape = [(0, -.95), (.80, .10), (.62, .58), (0, .80), (-.62, .58), (-.80, .10)]
    elif kind < .85:                                                           # a half
        shape = [(-.98, -.42), (.98, -.42), (.86, .25), (.42, .70), (-.42, .70), (-.86, .25)]
    else:                                                                      # a thin round one
        shape = [(.82 * math.cos(math.tau * i / 7), .82 * math.sin(math.tau * i / 7)) for i in range(7)]
    shape = [(a * r * dice.uniform(.92, 1.08), b * r * dice.uniform(.92, 1.08)) for a, b in shape]
    n = len(shape)
    c = (sum(a for a, _ in shape) / n, sum(b for _, b in shape) / n)
    ring = lambda k, y: [(c[0] + (a - c[0]) * k, y, c[1] + (b - c[1]) * k) for a, b in shape]
    p = ring(1, long) + ring(1, 0) + ring(.60, 0) + ring(.26, 0)
    f = [tuple(range(n))[::-1]] + [(k * n + i, k * n + (i + 1) % n, k * n + n + (i + 1) % n, k * n + n + i) for k in range(3) for i in range(n)] + [tuple(3 * n + i for i in range(n))]
    light = dice.choice(CUT)
    m.part(p, f, [bark] + [bark if b > -.3 * r else other(bark, 12) for _, b in shape] + [light] * n + [other(light, -13)] * n + [CUT_D], [(i, n + i) for i in range(2, n - 1)] + [(k * n + i, k * n + n + i) for k in (1, 2) for i in range(n)], range(2 * n, 4 * n), place)


def pile(m, place, long, deep, height, dice, step=.232):
    """Split logs, cut faces to the front. height(t): how high at t from 0 to 1 along it."""
    rise = step * .86
    for k in range(int(2.2 / rise)):
        z = step * .47 + k * rise
        many = int((long - step * (.95 if k % 2 == 0 else 1.95)) / step) + 1
        start_at = -(many - 1) / 2 * step
        for i in range(many):
            x = start_at + i * step
            if z + step * .42 > height((x + long / 2) / long):
                continue
            q = place @ AT(x + dice.uniform(-.012, .012), dice.uniform(-.045, .045) - deep / 2 + .05, z + dice.uniform(-.008, .008)) @ TURN(dice.choice((0, 0, 180, 60, -60, 120, -120)) + dice.uniform(-16, 16), "Y")
            log(m, q, step * .555, deep - .10, dice, dice.choice(BARK))
    # Behind the faces it is dark: one piece, under the top row.
    top = [((t - .5) * long * .84, max(.05, height(t) - step * 1.15)) for t in [i / 8 for i in range(9)]]
    m.plate([(top[0][0], .02)] + [(top[-1][0], .02)] + top[::-1], deep - .22, DARK, place @ AT(0, deep / 2 - .03, 0) @ TURN(90, "X"))


def drift(m, place, x, y, base, tops, colour=WHITE):
    """Lying snow: a closed patch from height `base`, tops: rows of heights from front to back; its rim runs out thin and wavy."""
    rows, cols = len(tops), len(tops[0])
    p, f, soft = [], [], []
    for j in range(rows):
        for i in range(cols):
            u, v = i / (cols - 1) * 2 - 1, j / (rows - 1) * 2 - 1
            p.append((u * x / 2, v * y / 2, tops[j][i]))
    n = len(p)
    p += [(a, b, base) for a, b, _ in p]
    g = lambda j, i: j * cols + i
    for j in range(rows - 1):
        for i in range(cols - 1):
            q = (g(j, i), g(j, i + 1), g(j + 1, i + 1), g(j + 1, i))
            f += [q, tuple(a + n for a in q[::-1])]
    rim = [g(0, i) for i in range(cols)] + [g(j, cols - 1) for j in range(1, rows)] + [g(rows - 1, i) for i in range(cols - 2, -1, -1)] + [g(j, 0) for j in range(rows - 2, 0, -1)]
    for a, b in zip(rim, rim[1:] + rim[:1]):
        f.append((a, a + n, b + n, b))
    edge = {tuple(sorted(e)) for e in zip(rim, rim[1:] + rim[:1])}
    for q in f:
        for e in zip(q, q[1:] + q[:1]):
            if tuple(sorted(e)) not in edge and tuple(sorted(a % n for a in e)) not in edge:
                soft.append(e)
    m.part(p, f, colour, soft, place=place)


def cap(m, place, r, z, thick, dice, n=11):
    """Snow on a round lid: a flat heap whose rim wanders."""
    rim = [dice.uniform(.74, 1.0) for _ in range(n)]
    p = [(0, 0, z + thick)] + [(r * k * rim[i] * math.cos(math.tau * i / n), r * k * rim[i] * math.sin(math.tau * i / n), z + h * thick) for k, h in ((.5, .9), (.88, .55), (1, -.25)) for i in range(n)]
    f = [(0, 1 + i, 1 + (i + 1) % n) for i in range(n)] + [(1 + k * n + i, 1 + k * n + n + i, 1 + k * n + n + (i + 1) % n, 1 + k * n + (i + 1) % n) for k in (0, 1) for i in range(n)] + [tuple(1 + 2 * n + i for i in range(n))[::-1]]
    soft = [(0, 1 + i) for i in range(n)] + [(1 + k * n + i, 1 + k * n + (i + 1) % n) for k in (0, 1) for i in range(n)] + [(1 + k * n + i, 1 + k * n + n + i) for k in (0, 1) for i in range(n)]
    m.part(p, f, WHITE, soft, place=place)


def lid(m, place, radius, high):
    """A flat lid over the open barrel."""
    m.lathe([(0, high - .06), (radius * .66, high - .06), (radius * .66, high - .012), (0, high - .012)], 16, OAK[1], place)


def stump(m, place, radius, high, dice):
    """Chopping block: roots spread at its foot, bark in ridges, rings on top."""
    n = 16
    p, f, c, soft = [], [], [], []
    for k, (h, a) in enumerate(((0, 1.0), (.30, .84), (.85, .74), (1.0, .76))):
        for i in range(n):
            t = math.tau * i / n
            w = a * (1 + (.09, .045, .02, 0)[k] * (1 if i % 2 else -1))
            p.append((radius * w * math.cos(t), radius * w * math.sin(t), high * h))
    for q in (.62, .28):
        p += [(radius * .76 * q * math.cos(math.tau * i / n) + .01, radius * .76 * q * math.sin(math.tau * i / n), high) for i in range(n)]
    for k in range(5):
        for i in range(n):
            j = (i + 1) % n
            f.append((k * n + i, k * n + j, k * n + n + j, k * n + n + i))
            c.append((BARK[(i // 2) % 2] if k < 3 else CUT[1] if k == 3 else other(CUT[1], -14)))
            if k in (0, 1, 2):
                if i % 2:                                                      # every second ridge gets its line
                    soft.append((k * n + i, k * n + n + i))
                if k:
                    soft.append((k * n + i, k * n + j))
            else:
                soft.append((k * n + i, k * n + n + i))
    f += [tuple(range(n))[::-1], tuple(5 * n + i for i in range(n))]
    m.part(p, f, c + [BARK[2], CUT_D], soft, place=place)


def lids(m, place, radius, many, high=.062):
    """Round lids of the bread tubs, one on the other."""
    for i in range(many):
        q = place @ AT((0, .018, -.012)[i % 3], (0, -.014, .010)[i % 3], i * high)
        m.lathe([(0, 0), (radius * .97, 0), (radius, high * .82), (radius * .96, high * .96), (0, high * .96)], 14, (PINE[1], PINE[0], PINE[2])[i % 3], q)


def board(m, a, b, c, d, thick, colour, inward):
    """A plank with the corners a, b (below) and c, d (above b and a), its thickness towards `inward`."""
    a, b, c, d = (Vector(q) for q in (a, b, c, d))
    n = (b - a).cross(d - a).normalized()
    n = n if n.dot(Vector(inward)) > 0 else -n
    m.part([a, b, c, d] + [q + n * thick for q in (a, b, c, d)], [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], colour)
    m._outward()


def sledge():
    """Two bent runners, a box of planks that opens upwards, posts from the runners to its rim."""
    m, V = Model(), Vector
    RUN = .34
    way = [(-.92, .045), (-.45, .040), (.15, .040), (.52, .050), (.74, .095), (.90, .190), (.965, .320), (.955, .420)]
    n = len(way)
    wide = .036
    up, low = [], []
    for i, (x, z) in enumerate(way):
        a, b = way[max(0, i - 1)], way[min(n - 1, i + 1)]
        t = V((b[0] - a[0], b[1] - a[1])).normalized()
        up.append((x - t.y * wide, z + t.x * wide))
        low.append((x + t.y * wide, z - t.x * wide))
    for s in (-1, 1):
        m.plate(low + up[::-1], .062, PINE[0], AT(0, s * RUN + .031, 0) @ TURN(90, "X"), soft_round=32)
    for x, z in ((-.52, .27), (.34, .27)):                                     # two cross timbers carry the box
        m.box((x - .035, -RUN - .06, z - .035), (x + .035, RUN + .06, z + .035), PINE[2])
        for s in (-1, 1):
            m.beam((x, s * RUN, .07), (x, s * RUN, z - .02), .07, .055, PINE[1], (0, 1, 0))
    m.rod((.80, -RUN - .05, .20), (.80, RUN + .05, .20), .024, 8, PINE[1])       # the bar in front, for the rope
    # The box: foot and rim, three planks a side.
    L0, L1, W0, W1, Z0, Z1 = (-.70, .52), (-.86, .68), .27, .41, .31, .80
    at = lambda t: (L0[0] + (L1[0] - L0[0]) * t, L0[1] + (L1[1] - L0[1]) * t, W0 + (W1 - W0) * t, Z0 + (Z1 - Z0) * t)
    m.box((L0[0] + .01, -W0, .307), (L0[1] - .01, W0, .342), PINE[2])
    for i in range(3):
        a, b = at(i / 3 + .008), at((i + 1) / 3 - .008)
        for s in (-1, 1):
            m_colour = PINE[(i + (s > 0)) % 3]
            board(m, (a[0], s * a[2], a[3]), (a[1], s * a[2], a[3]), (b[1], s * b[2], b[3]), (b[0], s * b[2], b[3]), .030, m_colour, (0, -s, 0))
            e, g = (a[0], b[0]) if s < 0 else (a[1], b[1])
            board(m, (e, -a[2] + .031, a[3]), (e, a[2] - .031, a[3]), (g, b[2] - .031, b[3]), (g, -b[2] + .031, b[3]), .030, PINE[(i + 1 + (s > 0)) % 3], (-s, 0, 0))
    for x in (-.52, .34):
        for s in (-1, 1):
            lean = V((0, s * (W1 - W0), Z1 - Z0)).normalized()
            foot, head = V((x, s * (W0 + .026), Z0 - .01)), V((x, s * (W1 + .026), Z1)) + lean * .035
            m.beam(foot, head, .066, .044, PINE[1], (0, s, 0))
    for x, k in ((L0[0], 0), (L0[1], 1)):
        s = 1 if k else -1
        for y in (-1, 1):                                                      # posts at the ends, inside the corners' line
            a, b = V((x + s * .022, y * (W0 - .05), Z0 + .005)), V(((L1[1] if k else L1[0]) + s * .022, y * (W1 - .06), Z1 + .012))
            m.beam(a, b, .055, .036, PINE[2], (s, 0, 0))
    if SNOW:
        heights = [[Z0 + .09 + q for q in row] for row in ((.16, .20, .23, .20, .15, .13), (.20, .27, .32, .27, .21, .15), (.21, .30, .34, .30, .22, .16), (.17, .23, .27, .25, .19, .14))]
        drift(m, AT(-.09, 0, 0), 1.26, .56, Z0 + .18, heights)
        dice = random.Random(4)
        for s in (-1, 1):                                                      # and on the rim of the box
            for x0, x1 in (((-.84, -.05),) if s < 0 else ((-.60, .66),)):
                cx, k = (x0 + x1) / 2, 7
                rim = [Z1 + dice.uniform(.026, .062) for _ in range(k)]
                drift(m, AT(cx, s * (W1 - .012), 0), x1 - x0, .088, Z1 - .012, [[Z1 + .004] * k, [Z1 + .008] + rim[1:-1] + [Z1 + .008], [Z1 + .004] * k])
        drift(m, AT(L1[0] + .012, 0, 0), .088, .60, Z1 - .012, [[Z1 + .004, Z1 + .010, Z1 + .004], [Z1 + .008, Z1 + .042, Z1 + .008], [Z1 + .006, Z1 + .030, Z1 + .006], [Z1 + .004, Z1 + .010, Z1 + .004]])
    return m


def far_sledge():
    m = Model()
    for s in (-1, 1):
        m.plate([(-.92, .01), (.6, .01), (.98, .30), (.92, .42), (.55, .09), (-.92, .09)], .06, PINE[0], AT(0, s * .34 + .03, 0) @ TURN(90, "X"))
        for x in (-.52, .34):
            m.box((x - .04, s * .34 - .025, .092), (x + .04, s * .34 + .025, .305), PINE[2])
    p = [(-.70, -.27, .31), (.52, -.27, .31), (.52, .27, .31), (-.70, .27, .31), (-.86, -.41, .80), (.68, -.41, .80), (.68, .41, .80), (-.86, .41, .80)]
    m.part(p, [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], [PINE[2], WHITE if SNOW else PINE[2]] + [PINE[0]] * 4)
    return m


# ---- the yard

HEIGHTS = (lambda t: .72 + .60 * min(t / .62, 1) - .34 * max(0, (t - .72) / .28), lambda t: 1.02 + .54 * min(t / .60, 1) - .26 * max(0, (t - .78) / .22))


STUMP, CRATE = AT(-.25, .02, 0), AT(-.16, .10, 0)                             # a little further out than their marks: as drawn, both show beside the corner


def turned_out(place):
    """The piles' marks run along the long wall: what is in front of a thing here looks to +X there."""
    return place @ TURN(90)


def yard(P, at):
    m, r = Model(), random.Random(11)
    for n, h in zip(("logs_1", "logs_2"), HEIGHTS):
        x, y, z = at[n][2]
        pile(m, turned_out(P(n)) @ AT(0, .07, 0), y, .78, h, r)
    basket(m, P("basket") @ TURN(35), .365, .53, r, True, full=.05, fill=CHIPS)
    place = P("barrel")
    barrel(m, place, .36, 1.05)
    lid(m, place, .36, 1.05)
    if SNOW:
        cap(m, place @ AT(.02, .01, 0), .215, 1.036, .055, r)
    stump(m, P("stump") @ STUMP, .33, .44, r)
    box_crate(m, P("crate") @ CRATE, 1.02, 1.05, .80)
    lids(m, P("crate") @ CRATE @ AT(.10, -.22, .803), .25, 3)
    return m


def far_yard(P, at):
    m = Model()
    for n, h in zip(("logs_1", "logs_2"), HEIGHTS):
        x, y, z = at[n][2]
        top = [((t - .5) * y, h(t)) for t in (0, .35, .65, 1)]
        m.plate([(-y / 2, 0), (y / 2, 0)] + top[::-1], .78, CUT_D, turned_out(P(n)) @ AT(0, .46, 0) @ TURN(90, "X"))
    far_round(m, P("basket"), .36, .55, "#b18a56", CHIPS[0])
    far_round(m, P("barrel"), .36, 1.05, OAK[0], WHITE if SNOW else OAK[2])
    m.lathe([(0, 0), (.33, 0), (.25, .44), (0, .44)], 6, [BARK[0], BARK[0], CUT[1]], P("stump") @ STUMP)
    m.box((-.51, -.525, 0), (.51, .525, .80), OAK[1], P("crate") @ CRATE)
    m.lathe([(0, .79), (.25, .79), (.25, .98), (0, .98)], 6, PINE[1], P("crate") @ CRATE @ AT(.10, -.22, 0))
    return m


# ---- the rows. Within 1.3 m of the wall, like the other islands'

def ribs(m, place, many, long, dice):
    """Ribs for kites: split from pines that the wind has bent, tied where they touch, leaning on the wall."""
    for i in range(many):
        x = (i - (many - 1) / 2) * .062
        off = dice.uniform(-.02, .02)
        line = [place @ Vector((x * (1 + .9 * abs(t - .4)) + off * t, -.62 + .56 * t ** 1.5 + .05 * (i % 2) - (.05 * (i % 2)) * t, .01 + long * t + .02 * (i % 3))) for t in [k / 6 for k in range(7)]]
        m.tube(line, .021, 5, (CUT[0], CUT[1], PINE[1])[i % 3])
    for t in (.36, .74):
        c = Vector((0, -.62 + .56 * t ** 1.5 + .025 * (1 - t), .01 + long * t))
        w = many * .031 * (1 + .9 * abs(t - .4)) + .03
        m.lathe([(.80, -.030), (1, -.022), (1.05, 0), (1, .022), (.80, .030)], 12, (ROPE, ROPE_D)[t > .5], place @ Matrix.Translation(c) @ TURN(-20, "X") @ Matrix.Diagonal((w, .062, 1, 1)), ring=True, soft_all=True)


def row_a(m):
    """Firewood at the wall, and the block to split it on."""
    r = random.Random(3)
    pile(m, AT(-.42, -.46, 0), 1.45, .62, lambda t: .98 - .30 * abs(t - .4), r)
    stump(m, AT(.80, -.62, 0), .30, .42, r)
    # The axe stands in it: the edge is sunk into the wood.
    place = AT(.80, -.62, .42) @ TURN(35) @ TURN(-28, "Y")
    m.rod(place @ Vector((.02, 0, .085)), place @ Vector((.70, 0, .075)), .020, 8, PINE[1])
    m.plate([(-.035, .125), (-.055, .02), (-.075, -.055), (.095, -.055), (.075, .02), (.060, .125)], .040, IRON_L, place @ AT(.03, .020, 0) @ TURN(90, "X"))


def row_b(m):
    """Bent ribs for kites, a basket of charcoal."""
    r = random.Random(8)
    ribs(m, AT(-.72, 0, 0), 9, 2.05, r)
    ribs(m, AT(.02, 0, 0), 7, 1.80, r)
    basket(m, AT(.84, -.52, 0), .36, .56, r, True, full=.06, fill=(COAL, COAL_L))
    for i in range(9):
        a, d = math.tau * i / 7, .19 if i < 7 else .06
        q = AT(.84 + d * math.cos(a), -.52 + d * math.sin(a), .555 + (.04 if i > 6 else 0)) @ TURN(i * 47) @ TURN(18, "X")
        m.box((-.062, -.045, -.04), (.062, .045, .045), COAL if i % 2 else COAL_L, q)


def row_c(m):
    """A saw horse with a trunk on it, a barrel."""
    r = random.Random(5)
    for x in (-.95, -.05):
        for s in (-1, 1):
            m.beam((x + s * .032, -.62 + s * .33, 0), (x + s * .032, -.62 - s * .20, .90), .058, .07, PINE[1 + (s > 0)], (1, 0, 0))
    m.rod((-.90, -.62, .20), (-.10, -.62, .20), .028, 7, PINE[0])
    m.lathe([(0, 0), (.040, 0), (.105, 0), (.135, .0), (.128, .8), (.120, 1.62), (.09, 1.62), (.035, 1.62), (0, 1.62)], 12, [CUT_D, CUT[1], BARK[1], BARK[0], BARK[0], BARK[1], CUT[1], CUT_D], turned("X", (-1.24, -.655, .735)))
    barrel(m, AT(.86, -.48, 0), .36, 1.0)


def far_row(which):
    m = Model()
    if which == "a":
        m.box((-1.14, -.77, 0), (.30, -.15, .92), CUT_D)
        m.lathe([(0, 0), (.30, 0), (.23, .42), (0, .42)], 6, [BARK[0], BARK[0], CUT[1]], AT(.80, -.62, 0))
    elif which == "b":
        for x, w, h in ((-.72, .30, 2.05), (.02, .24, 1.8)):
            m.beam((x, -.60, 0), (x, -.09, h), w * 2, .06, CUT[1], (0, 1, 0))
        far_round(m, AT(.84, -.52, 0), .36, .60, "#b18a56", COAL)
    else:
        m.box((-1.22, -.77, .62), (.36, -.53, .86), BARK[0])
        for x in (-.95, -.05):
            m.box((x - .06, -.90, 0), (x + .06, -.34, .61), PINE[1])
        far_round(m, AT(.86, -.48, 0), .36, 1.0, OAK[0], OAK[2])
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
    write("longbreath_yard", yard(P, at), far_yard(P, at), origin)
    write("longbreath_sledge", sledge(), far_sledge())
    for which, build in (("a", row_a), ("b", row_b), ("c", row_c)):
        m = Model()
        build(m)
        write("longbreath_row_" + which, m, far_row(which))
