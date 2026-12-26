"""Everything loose round the granary and the bell tower of Halfloaf. From new-designs/house-halfloaf-gemini.jpg and halfloaf-bell-tower.jpeg, by props.
Run: PROPS_OUT=<folder> <python with bpy> halfloaf_things.py

    halfloaf_yard          what always stands there, joined: sacks, baskets of grain, barrels, shovel, blank sign, lantern (its light: `lamp`). Origin: as halfloaf_house
    halfloaf_crane         the crane with two sacks in a sling, and the two baskets at its foot. Origin: ground under its post, the arm to +X
    halfloaf_tower_things  barrels, crate, tub and spade of the bell tower, two chests inside. Origin: as halfloaf_belltower
    halfloaf_row_a to c    three arrangements for the row houses, without people. Origin: ground, at the wall, which is behind (+Y)
Places are read from MARKS in the house builder's loaf.py and tower.py: if they move, run this again.
"""
import ast
import random

from kit import *

HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../project/environment/kitewake/halfloaf-house/")
OAK = ("#987657", "#a48261", "#89694d")
OAK_IN = "#5f4736"
IRON, IRON_L = "#54565a", "#6c6e73"
ROPE, ROPE_D = "#a88a5b", "#8f7349"
SACK, SACK_L = ("#bda06b", "#c6aa75", "#b39662"), ("#cdb280", "#d5bb8a", "#c4a975")
WICKER, WICKER_L, WICKER_D = "#b18a56", "#be9862", "#7d5c37"
GRAIN, GRAIN_L = "#d3ad66", "#ddba76"
AT = lambda x, y, z: Matrix.Translation((x, y, z))
TURN = lambda degrees, axis="Z": Matrix.Rotation(math.radians(degrees), 4, axis)


def marks(script):
    known = {"math": math}
    for node in ast.parse(open(HERE + script).read()).body:
        if isinstance(node, ast.Assign):
            names = [e.id for t in node.targets for e in (t.elts if isinstance(t, ast.Tuple) else [t]) if isinstance(e, ast.Name)]
            if set(names) & {"W", "XR", "LEDGE", "ORIGIN", "MARKS"}:
                exec(compile(ast.Module([node], []), HERE + script, "exec"), known)
    return {n: (Vector(p), t, size) for n, p, t, size, _ in known["MARKS"]}, known.get("ORIGIN", (0, 0, 0))


# ---- parts. x along the wall, -y away from it, the origin in the middle on the ground

class Pillow:
    """A full flour sack that lies: four pointed corners, a seam all round, flat where it lies. pinch: how far a rope draws it in at its middle."""
    def __init__(self, x, y, h, r, pinch=0.0, sag=.0):
        self.x, self.y, self.h, self.pinch, self.sag = x, y, h, pinch, sag
        self.lean = [r.uniform(-.05, .05) for _ in range(4)]

    def at(self, u, v, side):
        """u, v from -1 to 1; side 1 above, -1 below, 0 the seam."""
        p = 1 - self.pinch * math.exp(-(u / .16) ** 2)
        x = u * self.x / 2 * (1 - .13 * (1 - v * v) * abs(u) ** 3)              # the sides between the corners draw in
        y = v * self.y / 2 * (1 - .13 * (1 - u * u) * abs(v) ** 3) * (1 - .35 * (1 - p))
        full = ((1 - u ** 4) * (1 - v ** 4)) ** .5
        z = self.h * (.42 + .10 * (u * u * v * v) + (.58 if side > 0 else .42) * side * full * p)
        z += self.h * (self.lean[0] * u + self.lean[1] * v) * (side > 0) * full
        return Vector((x, y, z - self.sag * (u * u + v * v) / 2))

    def add(self, m, place, colour):
        n = [-1, -.86, -.55, -.26, -.10, .10, .26, .55, .86, 1] if self.pinch else [-1, -.86, -.55, -.18, .18, .55, .86, 1]
        k = [-1, -.84, -.45, 0, .45, .84, 1]
        p, top, low, f, soft = [], {}, {}, [], []
        for i, u in enumerate(n):
            for j, v in enumerate(k):
                rim = i in (0, len(n) - 1) or j in (0, len(k) - 1)
                top[i, j] = low[i, j] = len(p)
                p.append(self.at(u, v, 0 if rim else 1))
                if not rim:
                    low[i, j] = len(p)
                    p.append(self.at(u, v, -1))
        for g, s in ((top, 1), (low, -1)):
            for i in range(len(n) - 1):
                for j in range(len(k) - 1):
                    q = (g[i, j], g[i + 1, j], g[i + 1, j + 1], g[i, j + 1])
                    q = q if s > 0 else q[::-1]
                    if i in (0, len(n) - 2) and j in (0, len(k) - 2):          # a pointed corner: cut from its tip to the inside, or above and below share a triangle
                        t = q.index(g[i if i == 0 else i + 1, j if j == 0 else j + 1])
                        q = q[t:] + q[:t]
                        f += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]
                        soft.append((q[0], q[2]))
                    else:
                        f.append(q)
            for i in range(1, len(n) - 1):
                soft += [(g[i, j], g[i, j + 1]) for j in range(len(k) - 1)]
            for j in range(1, len(k) - 1):
                soft += [(g[i, j], g[i + 1, j]) for i in range(len(n) - 1)]
        m.part(p, f, colour, soft, place=place)


def over(pillows, u, gap, out, taut=False):
    """The line of a rope round a pile of pillows at u: up the front, over, down the back. pillows: (Pillow, z of its foot).
    taut: straight from seam to seam; otherwise it lies in the gaps between them."""
    def side(s):
        line, last = [], len(pillows) - 1
        for i, (w, z) in enumerate(pillows):
            if i == 0:
                line.append(w.at(u, .72 * s, -1) + Vector((0, out * .6 * s, z)))
            elif not taut:
                under, zz = pillows[i - 1]
                line.append((w.at(u, .74 * s, -1) + Vector((0, 0, z)) + under.at(u, .74 * s, 1) + Vector((0, 0, zz))) / 2 + Vector((0, out * s, 0)))
            for lift in (-.022, .022):                                         # two points, so that it bends round the seam
                line.append(w.at(u, s, 0) + Vector((0, out * s, z + lift)))
            if i == last:
                line.append(w.at(u, .70 * s, 1) + Vector((0, out * .5 * s, z + gap)))
        return line
    top, z = pillows[-1]
    return side(-1) + [top.at(u, v, 1) + Vector((0, 0, z + gap)) for v in (-.3, .3)] + side(1)[::-1]


def pile_tied(m, place, x, y, z, r):
    """Three layers, each drawn in by the rope in its middle."""
    h, pile = z / 3 * 1.13, []
    for i in range(3):
        w = Pillow(x * (.96, 1, .94)[i], y * (1, .96, .95)[i], h, r, .30)
        pile.append((w, i * z / 3 * .97))
        w.add(m, place @ AT((0, .02, -.02)[i], 0, pile[-1][1]), SACK[i])
    for u in (-.05, .05):
        m.tube([place @ p for p in over(pile, u, .020, .022)], .029, 6, ROPE if u < 0 else ROPE_D)


def pile_open(m, place, x, y, z, r, tall=(3, 3)):
    """Two piles side by side."""
    h = z / 3 * 1.13
    for s, many in zip((-1, 1), tall):
        for i in range(many):
            w = Pillow(x * .50, y * r.uniform(.90, .98), h, r)
            here = place @ AT(s * x * .245 + r.uniform(-.02, .02), (.03 if s > 0 else -.02) + r.uniform(-.02, .02), i * z / 3 * .97) @ TURN(r.uniform(-3, 3))
            w.add(m, here, SACK_L[(i + (s > 0)) % 3])


def sack(m, place, wide, high, r, colour=SACK[1]):
    """Stands, tied at its neck: folds run into the tie, the mouth opens above it like a crown."""
    n = 14
    rings = [(.0, .34), (.02, .43), (.20, .50), (.42, .475), (.60, .36), (.70, .22), (.755, .125), (.80, .115), (.87, .20), (.955, .27), (.93, .20), (.84, .06)]
    p, f, soft = [], [], []
    lean = r.uniform(-.04, .04)
    for k, (h, a) in enumerate(rings):
        for i in range(n):
            t = math.tau * i / n
            q = a * wide
            z = h
            if k in (1, 2, 3):
                q *= 1 + .05 * math.sin(2 * t + lean * 60)
            if k in (4, 5, 6):
                q *= 1 + (.09, .15, .10)[k - 4] * (1 if i % 2 else -1)         # the folds
            if k in (8, 9, 10):
                q *= 1 + .15 * math.sin(4 * t + 1)
                z += .028 * math.sin(4 * t + 1) + .015 * math.sin(3 * t)
            p.append((q * math.cos(t) + lean * h * h * wide, q * math.sin(t) * .93, z * high))
    m_ = len(rings)
    for k in range(m_ - 1):
        for i in range(n):
            j = (i + 1) % n
            f.append((k * n + i, k * n + j, k * n + n + j, k * n + n + i))
            if not (k in (4, 5) and i % 2 == 0):
                soft.append((k * n + i, k * n + n + i))
            if k and k != 9:
                soft.append((k * n + i, k * n + j))
    f += [tuple(range(n))[::-1], tuple((m_ - 1) * n + i for i in range(n))]
    m.part(p, f, [colour] * (9 * n) + [other(colour, -24)] * (2 * n) + [colour, other(colour, -40)], soft, place=place)
    neck = place @ AT(lean * .6 * wide, 0, .775 * high)
    m.lathe([(.10 * wide, -.030), (.150 * wide, -.026), (.165 * wide, 0), (.150 * wide, .026), (.10 * wide, .030)], n, ROPE_D, neck, ring=True, soft_all=True)


def braid(m, place, radius, z, thick, n=18):
    """A rim plaited of two strands: the lines run slantwise."""
    p, f, c, soft, g = [], [], [], [], 6
    for i in range(n):
        for j in range(g):
            b = math.tau * j / g
            t = math.tau * (i + .75 * j / g) / n
            a = radius + thick * math.cos(b) * (1.0 if j else 1.08)
            p.append((a * math.cos(t), a * math.sin(t), z + thick * .95 * math.sin(b)))
    for i in range(n):
        for j in range(g):
            i2, j2 = (i + 1) % n, (j + 1) % g
            shift = 0 if j2 else 1                                              # once round the strand is three quarters further; the last quarter closes it
            f.append((i * g + j, i2 * g + j, i2 * g + j2, i * g + j2))
            c.append(WICKER_L if i % 2 else WICKER)
            soft.append((i * g + j, i2 * g + j))
    m.part(p, f, c, soft, place=place)


def basket(m, place, radius, high, r, handles=False, belly=0.0, full=.10, fill=(GRAIN, GRAIN_L)):
    """Wicker with its weave as short strokes, a plaited rim, grain or another `fill` inside. belly: rounder below than at its rim."""
    n = 18
    if belly:
        out = [(0, 0), (radius * .74, 0), (radius * .93, high * .16), (radius, high * .40), (radius * .95, high * .66), (radius * .84, high * .93)]
    else:
        out = [(0, 0), (radius * .72, 0), (radius * .80, high * .12), (radius * .88, high * .45), (radius * .93, high * .75), (radius * .94, high * .96)]
    rim = out[-1][0]
    inner = rim - .055
    m.lathe(out + [(inner, high * .96), (inner * .97, high * .70), (0, high * .70)], n, [WICKER_D] + [WICKER] * 4 + [WICKER, OAK_IN, OAK_IN], place)
    braid(m, place, rim - .012, high - .035, .046)
    for row in range(5):
        z = high * (.16 + .155 * row)
        k = next(i for i in range(1, 5) if out[i + 1][1] >= z)
        a = out[k][0] + (out[k + 1][0] - out[k][0]) * (z - out[k][1]) / (out[k + 1][1] - out[k][1])
        slope = (out[k + 1][0] - out[k][0]) / (out[k + 1][1] - out[k][1])
        for i in range(row % 2, n, 2):                                         # one stroke in the middle of every second side: flat, its back inside
            t = math.tau * (i + .5) / n
            flat = math.cos(math.pi / n)
            half = a * math.pi / n * r.uniform(.62, .92)
            q = lambda s, up, d: Vector((((a + slope * up) * flat + d) * math.cos(t) - s * math.sin(t), ((a + slope * up) * flat + d) * math.sin(t) + s * math.cos(t), z + up))
            m.part([q(-half, r.uniform(-.003, .003), .003), q(0, -.0052, .003), q(half, r.uniform(-.003, .003), .003), q(0, .0052, .003), q(0, 0, -.03)],
                   [(0, 1, 2, 3), (1, 0, 4), (2, 1, 4), (3, 2, 4), (0, 3, 4)], WICKER_D, quiet=range(5), place=place)
    top = high * (1 - .10)
    m.lathe([(0, high * .72), (inner * .93, high * .72), (inner * .985, top), (inner * .62, top + full * .55), (inner * .22, top + full * .97), (0, top + full)], 14, [fill[0]] * 3 + [fill[1]] * 2, place @ AT(0, 0, 0) @ TURN(9), soft_all=True)
    if handles:
        for s in (-1, 1):
            way = [place @ Vector((s * (rim + d), y, high + z)) for y, z, d in ((-.13, -.14, -.02), (-.135, .02, .03), (-.085, .125, .035), (0, .16, .035), (.085, .125, .035), (.135, .02, .03), (.13, -.14, -.02))]
            m.tube(way, .027, 6, WICKER_L)


def barrel(m, place, radius, high):
    """Staves in two woods, four hoops, open, the lid a hand below the rim."""
    n = 16
    out = [(0, 0), (.76, 0), (.89, .20), (.985, .40), (1, .52), (.975, .65), (.87, .85), (.77, 1), (.68, 1), (.68, .93), (0, .93)]
    out = [(a * radius, b * high) for a, b in out]
    m.lathe(out, n, [OAK[2]] + [OAK[0]] * 6 + [OAK[1], OAK[2], OAK[2]], place)
    points, faces, colours, soft, quiet = m.parts[-1]
    back = place.inverted()
    for i, f in enumerate(faces):
        mid = back @ (sum((points[q] for q in f), Vector()) / len(f))
        if math.hypot(mid.x, mid.y) > radius * .74 and len(f) == 4 and colours[i] == OAK[0] and int((math.atan2(mid.y, mid.x) % math.tau) / math.tau * n) % 2:
            colours[i] = OAK[1]

    def at(h):
        k = next(i for i in range(1, 7) if out[i + 1][1] >= h - 1e-6)
        return out[k][0] + (out[k + 1][0] - out[k][0]) * (h - out[k][1]) / (out[k + 1][1] - out[k][1])
    for lo, hi in ((.015, .085), (.235, .305), (.70, .77), (.915, .985)):
        a, b = at(lo * high), at(hi * high)
        m.lathe([(a - .022, lo * high), (a + .016, lo * high), (b + .016, hi * high), (b - .022, hi * high)], n, IRON_L, place, ring=True)


def tub(m, place, radius, high):
    n = 12
    m.lathe([(0, 0), (radius * .82, 0), (radius * .90, high * .5), (radius * .94, high), (radius * .80, high), (radius * .74, high * .72), (0, high * .72)], n, [OAK[2], OAK[0], OAK[0], OAK[1], OAK_IN, OAK_IN], place)
    points, faces, colours, soft, quiet = m.parts[-1]
    for i in range(len(faces)):
        if colours[i] == OAK[0] and i % 2:
            colours[i] = OAK[1]
    for lo, hi in ((.10, .24), (.74, .88)):
        a, b = radius * (.82 + .14 * lo), radius * (.82 + .13 * hi)
        m.lathe([(a - .03, lo * high), (a + .012, lo * high), (b + .012, hi * high), (b - .03, hi * high)], n, IRON_L, place, ring=True)


def shovel(m, foot, top, blade=True):
    """A wooden grain shovel, leaning: blade below, its hollow to the front."""
    foot, top = Vector(foot), Vector(top)
    d = (top - foot).normalized()
    side = d.cross(Vector((0, 0, 1))).normalized()
    side = Vector((1, 0, 0)) if abs(d.y) > abs(d.x) else Vector((0, 1, 0))
    face = side.cross(d).normalized()
    m.rod(foot + d * .27, top, .024, 8, OAK[1])
    m.lathe([(0, 0), (.032, 0), (.034, .05), (0, .065)], 8, OAK[0], turned(d, top - d * .03))
    place = Matrix.Translation(foot) @ Matrix((side, d, side.cross(d))).transposed().to_4x4()
    m.plate([(-.105, 0), (.105, 0), (.118, .22), (.085, .33), (.035, .37), (-.035, .37), (-.085, .33), (-.118, .22)], .026, OAK[2], place @ AT(0, 0, -.013))
    m.beam(foot + d * .30, foot + d * .47, .058, .058, OAK[0], face)


# ---- on the wall

def sign(m, at):
    """A blank board on a rod between two arms from the wall."""
    x, y, z = at
    for s in (-1, 1):
        a = Vector((x + s * .37, y, z))
        m.rod(a + Vector((0, -.02, 0)), (a.x, .02, z), .022, 7, IRON)
        m.lathe([(0, -.03), (.062, -.03), (.07, .0), (.052, .024), (0, .03)], 9, IRON_L, turned("Y", (a.x, -.012, z)))
        m.lathe([(0, -.055), (.03, -.05), (.047, -.02), (.047, .02), (.03, .05), (0, .055)], 8, IRON_L, turned("X", a), soft_all=True)
    m.rod((x - .36, y, z), (x + .36, y, z), .027, 8, IRON)
    low, high = z - .83, z - .15
    for i in range(3):                                                         # three boards, not quite of one length
        a, b = low + (high - low) * i / 3, low + (high - low) * (i + 1) / 3 - .006
        m.box((x - .385 + (.0, .012, .004)[i], y - .032, a), (x + .385 - (.01, .0, .006)[i], y + .032, b), OAK[i])
    for s in (-1, 1):
        h = x + s * .24
        m.box((h - .035, y - .043, high - .13), (h + .035, y + .043, high + .012), IRON)
        ring = [(h, y + .046 * math.cos(q), z - .012 + .046 * math.sin(q)) for q in [math.tau * i / 10 for i in range(11)]]
        m.tube(ring, .013, 5, IRON_L)
        m.tube([(h, y, z - .055), (h, y, high)], .014, 5, IRON)


def lantern(m, at):
    """Four-sided, like the drawn one: arm and strut from a plate on the corner stones."""
    hook = Vector(at)
    plate = Vector((hook.x + .40, -.035, 0))
    m.box((plate.x - .045, -.075, 1.75), (plate.x + .045, -.02, 2.25), IRON)
    for z in (1.80, 2.20):
        m.lathe([(0, 0), (.02, 0), (.012, .016), (0, .018)], 6, IRON_L, turned(Vector((0, -1, 0)), (plate.x, -.074, z)))
    root, end = Vector((plate.x, -.05, 2.13)), Vector((hook.x, hook.y, 2.10))
    way = (end - root).normalized()
    m.beam(root, end + way * .03, .034, .044, IRON)
    m.beam(Vector((plate.x, -.05, 1.83)), root.lerp(end, .62) - Vector((0, 0, .012)), .030, .034, IRON)
    m.lathe([(0, -.045), (.026, -.04), (.04, -.012), (.04, .012), (.026, .04), (0, .045)], 8, IRON_L, turned(way, end + way * .04), soft_all=True)
    x, y, z = hook.x, hook.y, 2.10
    m.tube([(x, y + .040 * math.cos(q), z - .030 + .046 * math.sin(q)) for q in [math.tau * i / 10 for i in range(11)]], .011, 5, IRON_L)
    here = AT(x, y, 0) @ TURN(20)
    s = lambda r: r * math.sqrt(2)
    m.lathe([(0, 2.03), (.022, 2.03), (.03, 1.995), (.045, 1.985), (.05, 1.955), (0, 1.955)], 8, IRON_L, here)
    m.lathe([(0, 1.965), (s(.045), 1.965), (s(.150), 1.845), (s(.150), 1.820), (0, 1.820)], 4, [IRON, IRON_L, IRON, IRON], here, about=45)
    m.lathe([(0, 1.83), (s(.108), 1.83), (s(.076), 1.545), (0, 1.545)], 4, "lamp:#f6dc9c", here, about=45)
    for a in range(4):
        q = math.radians(45 + 90 * a)
        u = Vector((math.cos(q), math.sin(q), 0))
        m.beam(here @ (u * s(.112) + Vector((0, 0, 1.825))), here @ (u * s(.079) + Vector((0, 0, 1.545))), .022, .022, IRON, here.to_3x3() @ u)
    m.lathe([(0, 1.56), (s(.098), 1.56), (s(.098), 1.53), (s(.05), 1.505), (0, 1.505)], 4, [IRON_L, IRON, IRON, IRON], here, about=45)
    m.lathe([(0, 1.51), (.024, 1.505), (.03, 1.485), (0, 1.46)], 8, IRON_L, here)


# ---- the yard

def yard(P, at):
    m, r = Model(), random.Random(5)
    size = lambda n: at[n][2]
    sign(m, at["sign"][0] - Vector((.10, 0, 0)))
    lantern(m, at["lamp"][0])
    pile_tied(m, P("sacks_1") @ AT(.16, 0, 0), 1.16, .98, .93, r)               # narrower than its mark: the sack beside it shows, as drawn
    sack(m, P("sack_1") @ TURN(20), .72, 1.0, r, SACK[1])
    sack(m, P("sack_2") @ AT(-.13, -.03, 0), .60, 1.2, r, SACK[2])
    pile_open(m, P("sacks_2"), *size("sacks_2"), r)
    for n, handles in (("basket_1", False), ("basket_2", True), ("basket_3", True), ("basket_4", False)):
        x, y, z = size(n)
        basket(m, P(n) @ TURN(18 if handles else 0), (x - (.10 if handles else 0)) / 2, z - (.17 if handles else 0), r, handles)
    for n in ("barrel_1", "barrel_2", "barrel_3"):
        barrel(m, P(n), size(n)[0] / 2 - .016, size(n)[2])
    p = P("shovel")
    shovel(m, p @ Vector((0, -.22, .01)), p @ Vector((-.10, .085, 1.22)))
    return m


def far_pile(m, place, x, y, z, colour):
    m.box((-x / 2 * .92, -y / 2 * .9, 0), (x / 2 * .92, y / 2 * .9, z), colour, place)


def far_round(m, place, radius, high, colour, top=None, sides=6):
    m.lathe([(0, 0), (radius * .85, 0), (radius, high * .6), (radius * .85, high), (0, high)], sides, [colour, colour, colour, top or colour], place)


def far_yard(P, at):
    m = Model()
    size = lambda n: at[n][2]
    x, y, z = at["sign"][0]
    m.box((x - .47, y - .03, z - .83), (x + .47, y + .03, z - .15), OAK[0])
    x, y, z = at["lamp"][0]
    m.lathe([(0, 1.5), (.12, 1.5), (.18, 1.83), (0, 2.03)], 4, ["lamp:#f6dc9c", "lamp:#f6dc9c", IRON], AT(x, y, 0))
    far_pile(m, P("sacks_1"), *size("sacks_1"), SACK[0])
    far_pile(m, P("sacks_2"), *size("sacks_2"), SACK_L[0])
    for n in at:
        if n.startswith("sack_"):
            m.lathe([(0, 0), (size(n)[0] * .5, 0), (size(n)[0] * .42, size(n)[2] * .55), (0, size(n)[2])], 6, SACK[1], P(n))
        if n.startswith(("basket", "barrel")):
            far_round(m, P(n), size(n)[0] / 2, size(n)[2] * (.95 if n[1:3] == "ar" and n[0] == "b" else .85), OAK[0] if n.startswith("barrel") else WICKER, OAK[2] if n.startswith("barrel") else GRAIN)
    return m


# ---- the crane. Heights measured in the picture: post 3.7, end of the arm 4.1

POST, HALF, HANG, TIP, TAIL = 3.66, .14, 1.80, 2.16, -.84
SLOPE = math.atan2(3.95 - 2.80, TIP - TAIL)
arm = lambda x: 3.12 + math.tan(SLOPE) * x                                      # height of the arm's middle


def wound(m, x, turns=4, r=.026):
    """Rope wound round the arm, square to it."""
    way = Vector((math.cos(SLOPE), 0, math.sin(SLOPE)))
    up = Vector((-way.z, 0, way.x))
    for i in range(turns):
        c = Vector((x, 0, arm(x))) + way * (i - (turns - 1) / 2) * r * 2.02
        a, b = .10 + r, .125 + r
        p, f = [], []
        for s, t in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
            n = (Vector((0, s, 0)) + up * t).normalized()
            for j in range(5):
                q = math.tau * j / 5
                p.append(c + Vector((0, s * a, 0)) + up * t * b + n * r * 1.41 * math.cos(q) + way * r * math.sin(q))
        for k in range(4):
            f += [(k * 5 + j, (k + 1) % 4 * 5 + j, (k + 1) % 4 * 5 + (j + 1) % 5, k * 5 + (j + 1) % 5) for j in range(5)]
        m.part(p, f, ROPE if i % 2 else ROPE_D)


def crane():
    m, r = Model(), random.Random(12)
    V = Vector
    # Foot: a cross of beams, four struts.
    m.box((-.90, -.13, -.10), (.90, .13, .20), OAK[0])
    for s in (-1, 1):
        m.box((-.125, min(s * .134, s * .90), -.10), (.125, max(s * .134, s * .90), .20), OAK[2])
        m.beam((s * .70, 0, .16), (s * .10, 0, .98), .13, .15, OAK[1], (0, 1, 0))
        m.beam((0, s * .70, .16), (0, s * .10, .98), .13, .15, OAK[1], (1, 0, 0))
    m.beam((0, 0, .15), (0, 0, POST), HALF * 2, HALF * 2, OAK[0], (0, 1, 0))
    m.lathe([(0, 0), (.165, 0), (.11, .055), (0, .06)], 4, OAK[1], AT(0, 0, POST - .012), about=45)
    # The arm goes through the post; two struts below it.
    m.beam((TAIL, 0, arm(TAIL)), (TIP, 0, arm(TIP)), .20, .25, OAK[1])
    m.beam((.10, 0, 1.92), (1.36, 0, arm(1.36) - .07), .13, .17, OAK[2])
    m.beam((-.10, 0, 2.12), (-.62, 0, arm(-.62) - .07), .13, .15, OAK[2])
    for x, y, z in ((0, HALF, POST - .22), (0, HALF, 3.12), (-.68, .10, arm(-.68)), (0, HALF, 2.02)):
        for s in (-1, 1):
            m.lathe([(0, 0), (.036, 0), (.028, .018), (0, .024)], 8, IRON_L, turned(V((0, s, 0)), (x, s * (y - .003), z)))
    # Winch behind the post: two irons hold the drum, the crank is in front.
    ax = V((-.40, 0, 1.36))
    for s in (-1, 1):
        m.box((-.52, min(s * .148, s * .185), 1.27), (.10, max(s * .148, s * .185), 1.45), OAK[2])
        m.lathe([(0, 0), (.21, 0), (.225, .016), (.225, .036), (.20, .050), (0, .050)], 16, [IRON_L, IRON_L, IRON, IRON_L, IRON_L], turned(V((0, s, 0)), ax + V((0, s * .20, 0))))
        m.lathe([(0, 0), (.055, 0), (.045, .03), (0, .035)], 8, IRON, turned(V((0, s, 0)), ax + V((0, s * .249, 0))))
    m.lathe([(0, -.146), (.085, -.146), (.085, .146), (0, .146)], 12, OAK[1], turned("Y", ax))
    m.rod(ax - V((0, .34, 0)), ax + V((0, .26, 0)), .028, 8, IRON)
    for i in range(5):
        y = -.112 + i * .056
        m.lathe([(.075, -.027), (.125, -.014), (.137, 0), (.125, .014), (.075, .027)], 12, ROPE if i % 2 else ROPE_D, turned("Y", ax + V((0, y, 0))), ring=True)
    end = ax + V((-.17, -.33, -.25))
    m.beam(ax - V((0, .33, 0)) + V((.03, 0, .044)), end + V((-.012, 0, -.018)), .034, .06, IRON, (0, 1, 0))
    m.rod(end + V((0, .01, 0)), end - V((0, .20, 0)), .030, 8, OAK[1])
    # The rope: from the drum round the tail of the arm, through the head of the post, to the winding.
    tail = V((TAIL, 0, arm(TAIL)))
    m.lathe([(0, -.115), (.075, -.115), (.075, -.045), (.05, -.03), (.05, .03), (.075, .045), (.075, .115), (0, .115)], 10, IRON, turned("Y", tail + V((-.045, 0, .01))))
    m.tube([ax + V((-.128, 0, .03)), tail + V((-.128, 0, -.01)), tail + V((-.090, 0, .085)), (-.10, 0, POST - .20)], .024, 6, ROPE)
    m.tube([(.10, 0, POST - .20), (HANG - .07, 0, arm(HANG - .07) + .150)], .024, 6, ROPE)
    wound(m, HANG)
    # Block and hook.
    top = V((HANG, 0, 2.93))
    for s in (-1, 1):
        m.tube([(HANG + s * .098, 0, arm(HANG + s * .098) - .13), (HANG + s * .098, 0, top.z)], .024, 6, ROPE)
        m.plate([(.125 * math.cos(q) * (1 if math.sin(q) > 0 else .92), .15 * math.sin(q) - (.05 if math.sin(q) < -.5 else 0)) for q in [math.tau * (i + .5) / 14 for i in range(14)]], .035, OAK[2], AT(HANG, s * .048 + .0175, top.z - .03) @ TURN(90, "X"), soft_round=40)
        m.lathe([(0, 0), (.036, 0), (.028, .018), (0, .022)], 8, IRON_L, turned(V((0, s, 0)), (HANG, s * .062, top.z - .03)))
    m.lathe([(0, -.03), (.118, -.03), (.092, -.012), (.092, .012), (.118, .03), (0, .03)], 14, IRON, turned("Y", (HANG, 0, top.z - .03)))
    m.rod((HANG, 0, 2.77), (HANG, 0, 2.64), .024, 7, IRON)
    hook = [(HANG + .085 * math.cos(q), 0, 2.565 + .085 * math.sin(q)) for q in [math.radians(a) for a in (75, 45, 15, -15, -45, -75, -105, -135, -165, -195)]]
    m.tube([(HANG, 0, 2.67)] + hook, .022, 6, IRON_L)
    # Two sacks in a sling.
    a, b = Pillow(1.20, .96, .44, r, sag=.05), Pillow(1.14, .92, .44, r, sag=.03)
    z0 = 1.24
    pile = [(a, z0), (b, z0 + .35)]
    for (w, z), c in zip(pile, (SACK_L[2], SACK_L[0])):
        w.add(m, AT(HANG, 0, z), c)
    middle, eye = V((HANG, 0, 0)), V((HANG, 0, 2.482))
    for u in (-.42, .42):
        round_it = over(pile, u, .018, .016, True)
        half = len(round_it) // 2
        front = round_it[:half - 1]                                            # the rope leaves the upper sack near its edge and goes to the hook
        back = round_it[half + 1:]
        under = [a.at(u, v, -1) + V((0, 0, z0 - .014)) for v in (.25, -.25)]
        lift = lambda y: eye + V((.02 if u > 0 else -.02, y, 0))
        m.tube([lift(-.022)] + [middle + p for p in front[::-1]] + [middle + p for p in under[::-1]] + [middle + p for p in back[::-1]] + [lift(.022)], .026, 6, ROPE if u < 0 else ROPE_D)
    m.lathe([(0, -.035), (.046, -.03), (.052, 0), (.046, .03), (0, .035)], 8, ROPE_D, AT(*(eye - V((0, 0, .055)))), soft_all=True)
    basket(m, AT(-.98, -1.28, 0), .39, .62, r, belly=1, full=.20)
    basket(m, AT(-.77, -.52, 0) @ TURN(40), .36, .66, r, full=.18)
    return m


def far_crane():
    m = Model()
    m.box((-.9, -.13, -.1), (.9, .13, .2), OAK[0])
    m.box((-.125, -.9, -.09), (.125, .9, .19), OAK[2])
    m.box((-.14, -.14, .1), (.14, .14, POST + .04), OAK[0])
    m.beam((TAIL, 0, arm(TAIL)), (TIP, 0, arm(TIP)), .2, .25, OAK[1])
    m.beam((.1, 0, 1.92), (1.36, 0, arm(1.36) - .07), .13, .17, OAK[2])
    m.box((HANG - .09, -.05, 2.0), (HANG + .09, .05, arm(HANG)), ROPE)
    m.box((HANG - .53, -.42, 1.26), (HANG + .53, .42, 1.99), SACK_L[0])
    m.lathe([(0, -.24), (.2, -.24), (.2, .24), (0, .24)], 6, IRON_L, turned("Y", (-.40, 0, 1.36)))
    for x, y in ((-.98, -1.28), (-.77, -.52)):
        far_round(m, AT(x, y, 0), .37, .68, WICKER, GRAIN)
    return m


# ---- the bell tower

def box_crate(m, place, x, y, z):
    """Closed crate: boards, a frame on every side, one slanting board each."""
    m.box((-x / 2 + .03, -y / 2 + .03, .02), (x / 2 - .03, y / 2 - .03, z - .035), OAK[0], place)
    t, w = .035, .11
    for turn, long, deep in ((0, x, y), (90, y, x), (180, x, y), (270, y, x)):
        q = place @ TURN(turn) @ AT(0, -deep / 2 + .03, 0)
        F = Matrix(((1, 0, 0, 0), (0, 0, 1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
        half = long / 2 - (0 if turn % 180 == 0 else .032)
        for a in (-1, 1):
            m.box((min(a * half, a * (half - w)), -t, 0), (max(a * half, a * (half - w)), .004, z - .04), OAK[1], q)
        for a, b in ((0, w), (z - .04 - w, z - .04)):
            m.box((-half + w + .003, -t + .004, a + .002), (half - w - .003, .004, b), OAK[1], q)
        u, v = half - w - .006, z - .04 - w
        s = 1 if turn in (0, 90) else -1
        n = Vector((v - w, 0, 2 * u)).normalized() * .05
        a, b = Vector((-u * s, 0, w + .004)), Vector((u * s, 0, v - .004))
        line = [(-u * s, w + .006), (-u * s + .10 * s, w + .006), (u * s, v - .10), (u * s, v - .006), (u * s - .10 * s, v - .006), (-u * s, w + .10)]
        m.plate(line, .024, OAK[2], q @ AT(0, .002, 0) @ TURN(90, "X"))
    for i in range(5):
        a = -x / 2 - .012 + (x + .024) * i / 5
        m.box((a + .002, -y / 2 - .012, z - .038), (a + (x + .024) / 5 - .002, y / 2 + .012, z), OAK[(i * 2) % 3], place)


def open_crate(m, place, x, y, z):
    m.box((-x / 2 + .04, -y / 2 + .04, .02), (x / 2 - .04, y / 2 - .04, z * .5), OAK_IN, place)
    for i in range(3):
        a, b = .02 + (z - .03) * i / 3, .02 + (z - .03) * (i + 1) / 3 - .02
        for s in (-1, 1):
            m.box((-x / 2, min(s * y / 2, s * (y / 2 - .042)), a), (x / 2, max(s * y / 2, s * (y / 2 - .042)), b), OAK[(i + (s > 0)) % 3], place)
            m.box((min(s * x / 2, s * (x / 2 - .042)), -y / 2 + .044, a), (max(s * x / 2, s * (x / 2 - .042)), y / 2 - .044, b), OAK[(i + 1 + (s > 0)) % 3], place)
    for sx in (-1, 1):
        for sy in (-1, 1):
            cx, cy = sx * (x / 2 - .06), sy * (y / 2 + .012)
            m.box((cx - .05, cy - .018, 0), (cx + .05, cy + .018, z + .012), OAK[1], place)


def chest(m, place, x, y, z):
    """Tools of the bell keeper: a flat lid that stands over, two iron bands, a hasp."""
    m.box((-x / 2 + .03, -y / 2 + .03, .05), (x / 2 - .03, y / 2 - .03, z - .13), OAK[0], place)
    for s in (-1, 1):
        m.box((s * x * .34 - .06, -y / 2 + .05, 0), (s * x * .34 + .06, y / 2 - .05, .06), OAK[2], place)
        m.box((s * x * .30 - .035, -y / 2 + .012, .055), (s * x * .30 + .035, y / 2 - .012, z - .135), IRON, place)
        m.box((s * x * .30 - .035, -y / 2 - .012, z - .120), (s * x * .30 + .035, y / 2 + .012, z + .012), IRON, place)
    m.box((-x / 2, -y / 2, z - .13), (x / 2, y / 2, z), OAK[1], place)
    m.box((-.05, -y / 2 - .012, z - .21), (.05, -y / 2 + .035, z - .06), IRON_L, place)


def tower_things(P, at):
    m = Model()
    size = lambda n: at[n][2]
    for n in ("barrel_1", "barrel_2"):
        barrel(m, P(n), size(n)[0] / 2 - .016, size(n)[2])
    tub(m, P("bucket"), size("bucket")[0] / 2, size("bucket")[2])
    box_crate(m, P("crate"), *size("crate"))
    shovel(m, *SPADE)
    open_crate(m, P("inside_1"), *size("inside_1"))
    chest(m, P("inside_2"), *size("inside_2"))
    return m


SPADE = ((6.21, -3.70, .01), (5.51, -3.70, 1.50))


def far_tower_things(P, at):
    m = Model()
    for n in ("barrel_1", "barrel_2", "bucket"):
        far_round(m, P(n), at[n][2][0] / 2, at[n][2][2], OAK[0], OAK[2])
    for n in ("crate", "inside_1", "inside_2"):
        x, y, z = at[n][2]
        m.box((-x / 2, -y / 2, 0), (x / 2, y / 2, z), OAK[1], P(n))
    return m


# ---- the rows. Within 1.3 m of the wall, like the other islands'

def row_a(m):
    """Flour ready for the kite: two piles, one lower, and a tied sack."""
    r = random.Random(3)
    pile_open(m, AT(-.42, -.60, 0), 1.55, .90, .98, r, (3, 2))
    sack(m, AT(.82, -.50, 0), .66, .96, r, SACK[1])


def row_b(m):
    """A barrel and two baskets of grain."""
    r = random.Random(6)
    barrel(m, AT(-.80, -.48, 0), .38, 1.02)
    basket(m, AT(.02, -.56, 0) @ TURN(24), .40, .60, r, True)
    basket(m, AT(.90, -.50, 0), .36, .58, r, belly=1, full=.17)


def row_c(m):
    """A barrow with one sack on it, a shovel at the wall."""
    r = random.Random(9)
    for s in (-1, 1):
        y = -.66 + s * .24
        m.beam((-1.02, y - s * .13, .44), (.98, y + s * .02, .50), .055, .075, OAK[1])
        m.beam((.40, y, .47), (.52, y + s * .02, .0), .055, .065, OAK[2], (1, 0, 0))
        m.rod((.95, y + s * .02, .50), (1.18, y + s * .035, .507), .026, 7, OAK[0])
    m.lathe([(0, -.03), (.23, -.03), (.25, -.03), (.25, .03), (.23, .03), (0, .03)], 14, [OAK[0], IRON, IRON, IRON, OAK[0]], turned("Y", (-.86, -.66, .25)))
    m.rod((-.86, -.80, .25), (-.86, -.52, .25), .03, 7, IRON)
    for s in (-1, 1):
        m.beam((-.86, -.66 + s * .10, .22), (-.86, -.66 + s * .112, .45), .05, .035, IRON, (0, 1, 0))
    for i in range(4):
        x = -.50 + i * .265
        m.box((x, -.98, .500 + i * .007), (x + .255, -.34, .530 + i * .007), OAK[(i * 2) % 3])
    m.beam((-.55, -.98, .66), (-.55, -.34, .66), .035, .30, OAK[1])
    w = Pillow(1.00, .62, .36, r)
    here = AT(.02, -.66, .525) @ TURN(-1.5, "Y")
    w.add(m, here, SACK_L[0])
    shovel(m, (1.10, -.20, .01), (1.06, -.035, 1.30))


def far_row(which):
    m = Model()
    if which == "a":
        m.box((-1.15, -1.0, 0), (-.42, -.2, .98), SACK_L[0])
        m.box((-.41, -1.0, 0), (.32, -.2, .66), SACK_L[1])
        m.lathe([(0, 0), (.33, 0), (.28, .5), (0, .95)], 6, SACK[1], AT(.82, -.5, 0))
    elif which == "b":
        far_round(m, AT(-.80, -.48, 0), .38, 1.0, OAK[0], OAK[2])
        for x, y in ((.02, -.56), (.90, -.50)):
            far_round(m, AT(x, y, 0), .37, .62, WICKER, GRAIN)
    else:
        m.box((-1.0, -.95, .40), (1.0, -.37, .52), OAK[1])
        m.box((-.45, -.95, .53), (.48, -.37, .87), SACK_L[0])
        m.box((-1.1, -.69, 0), (-.62, -.63, .5), OAK[0])
        for y in (-.9, -.42):
            m.box((.42, y - .03, 0), (.50, y + .03, .41), OAK[2])
    return m


if __name__ == "__main__":
    assert os.environ.get("PROPS_OUT"), "set PROPS_OUT to a folder outside kitewake/props"
    only = os.sys.argv[1:]

    def write(name, near, far, origin=(0, 0, 0)):
        if only and name not in only:
            return
        start()
        for called, m in ((name, near), ("far_" + name, far)):
            m.object(called, origin).matrix_world = Matrix()
        export(name + ".glb")
    at, origin = marks("loaf.py")
    P = lambda name: Matrix.Translation(at[name][0]) @ TURN(at[name][1])
    write("halfloaf_yard", yard(P, at), far_yard(P, at), origin)
    write("halfloaf_crane", crane(), far_crane())
    tower, _ = marks("tower.py")
    T = lambda name: Matrix.Translation(tower[name][0]) @ TURN(tower[name][1])
    write("halfloaf_tower_things", tower_things(T, tower), far_tower_things(T, tower))
    for which, build in (("a", row_a), ("b", row_b), ("c", row_c)):
        m = Model()
        build(m)
        write("halfloaf_row_" + which, m, far_row(which))
