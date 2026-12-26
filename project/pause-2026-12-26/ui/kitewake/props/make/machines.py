"""The islands' machines, in the shapes the owner chose (D30). By props.
Run: PROPS_OUT=<folder> <python with bpy> machines.py [clock hoist belt furnace tally]

Every moving part is a file of its own with its origin on its axle, and turns round its own Z in the game (Y in Blender).
Two kinds of motion: `spin`, and `swing` for a pendulum or a beam: to and fro in five seconds, as `breath`.
Origin of what stands still: ground, middle. Front -Y. Hit boxes are written to boxes.json, from the same numbers.
"""
import json
import random
import sys

from kit import *
from harbour_things import FLAT, STONES, WOODS, BRASS_LIGHT, hull, pulley, stone, thatch
from wheel import GREEN, GREEN_2

WALL, WALL_2, ROOF, ROOF_2 = "wall:#ffffff", "wall:#e9e3da", "roof:#ffffff", "roof:#e8dccb"
BARE = "#cfc7b6"
BOXES = {}


def place(m, before, by):
    """Moves every part made since `before`."""
    m.parts[before:] = [([by @ p for p in q[0]], *q[1:]) for q in m.parts[before:]]


def cog(m, teeth, module, y, thick, colour, about=0.0, hole=None):
    m.plate(gear(teeth, module, about), thick, colour, Matrix.Translation((0, y + thick, 0)) @ FLAT, [circle(hole, 16)] if hole else ())


def spokes(m, n, r0, r1, wide, y, thick, colour, about=0.0):
    for i in range(n):
        a = math.tau * i / n + about
        o = Vector((math.cos(a), 0, math.sin(a)))
        m.beam(o * r0 + Vector((0, y, 0)), o * r1 + Vector((0, y, 0)), wide, thick, colour, (0, 1, 0))


def rim(m, r0, r1, y0, y1, colour, sides, at=(0, 0, 0)):
    m.lathe([(r0, y0), (r1, y0), (r1, y1), (r0, y1)], sides, colour, Matrix.Translation(Vector(at)) @ turned("Y"), ring=True)


def disc(m, r, y0, y1, colour, sides=16, at=(0, 0, 0)):
    m.lathe([(0, y0), (r, y0), (r, y1), (0, y1)], sides, colour, Matrix.Translation(Vector(at)) @ turned("Y"))


def quoins(m, x, y, z0, z1, r, big=1.0, stones=(BARE, "#c2b9a7", "#d5cdb9"), middle=(0, 0)):
    """Bare corner stones, long and short in turn. x, y: the corner; they stand out by 7 cm, away from `middle`."""
    z, k = z0, 0
    while z < z1 - .3:
        h = min(z1 - z, r.uniform(.75, 1.0) * big)
        a, b = ((1.25, .75) if k % 2 else (.75, 1.25))
        sx, sy = (1 if x > middle[0] else -1), (1 if y > middle[1] else -1)
        lo = (min(x + sx * .07, x - sx * a * big), min(y + sy * .07, y - sy * b * big), z + .02)
        hi = (max(x + sx * .07, x - sx * a * big), max(y + sy * .07, y - sy * b * big), z + h - .02)
        m.box(lo, hi, stones[k % 3])
        z += h
        k += 1


def save(name, near, far=None, pictures=None):
    start()
    near.object(name, pictures=pictures)
    if far:
        far.object("far_" + name, pictures=pictures)
    export(name + ".glb")


# ---- walls that carry the pictures of the island's houses, so that a machine house and its neighbours are one family
# The pictures belong to the house builder: project/environment/kitewake/<island>-house/. What stands in them is written in pictures.py there.

HOUSES = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../project/environment/kitewake")
CLAY, CLAY_2, CLAY_3 = "#c57a55", "#b86d4b", "#d28c64"   # fired, as Shrug's pots


def fold(z, lo, hi):
    """Up to hi as it is, then down to lo and up again: a picture goes on without a seam, and its foot comes only once."""
    if z <= hi:
        return z
    k = (z - hi) % (2 * (hi - lo))
    return hi - k if k < hi - lo else 2 * lo - hi + k


def along(p, n):
    return p.y if abs(n.x) > abs(n.y) else p.x


PATCH = {}                                             # worn places: origin, along, up, name in worn.py, how many times as large


FLOOR_2, GABLE_AT = 5.12, 11.01                        # brick courses hide where the picture starts afresh


def plaster(p, n, c, mid):
    u = along(p, n)
    if mid.z < 0:
        return u / 5.5 + .37, .01
    if mid.z < FLOOR_2:
        return u / 5.5 + .37, p.z / 5.5
    if mid.z < GABLE_AT:
        return u / 7 + .71, (.8 + (p.z - FLOOR_2) / 1.41) / 5
    return u / 5 + .12, (.9 + p.z - GABLE_AT) / 5


def worn_uv(p, n, c, mid):
    o, a, up, name, k = PATCH[c.split("@")[1]]
    return worn_places().field(name, (p - o).dot(a) / k, (p - o).dot(up) / k)


def worn_places():
    if "worn" not in sys.modules:
        sys.path.insert(0, os.path.join(HOUSES, "shrug-house"))
    import worn
    return worn


def worn_corner(m, at, side, front, k):
    """Bare stone round a corner, painted: two flat skins a hair before the wall, without ink. side, front: which way each wall looks."""
    for name, way, out, keep in (("corner_gable", Vector((side, 0, 0)), Vector((0, front, 0)), -1), ("corner_long", Vector((0, -front, 0)), Vector((side, 0, 0)), 1)):
        key = "%d" % len(PATCH)
        PATCH[key] = (Vector(at), way, Vector((0, 0, 1)), name, k)
        line = [(min(a * k, .006) if keep < 0 else max(a * k, -.004), b * k) for a, b in worn_places().WORN[name][2]]
        line = [q for i, q in enumerate(line) if q != line[i - 1]]
        n = len(line)
        pts = [Vector(at) + way * a + Vector((0, 0, b)) + out * d for d in (.006, -.02 - .004 * keep) for a, b in line]
        flat = tessellate_polygon([[Vector((a, b, 0)) for a, b in line]])
        f = [tuple(q) for q in flat] + [tuple(n + i for i in q)[::-1] for q in flat] + [(i, n + i, n + (i + 1) % n, (i + 1) % n) for i in range(n)]
        # One way round for all of them.
        area = sum(line[q[0]][0] * (line[q[1]][1] - line[q[2]][1]) + line[q[1]][0] * (line[q[2]][1] - line[q[0]][1]) + line[q[2]][0] * (line[q[0]][1] - line[q[1]][1]) for q in flat)
        ring = sum(line[i - 1][0] * line[i][1] - line[i][0] * line[i - 1][1] for i in range(n))
        if area * ring < 0:
            f[:len(flat)], f[len(flat):2 * len(flat)] = [q[::-1] for q in f[:len(flat)]], [q[::-1] for q in f[len(flat):2 * len(flat)]]
        m.part(pts, f, "worn:#ffffff@" + key, [(a, b) for q in flat for a, b in zip(q, (*q[1:], q[0]))], quiet=range(2 * n))


SHRUG_WALLS = lambda: {"wall": (os.path.join(HOUSES, "shrug-house/plaster.png"), plaster, (0, FLOOR_2, GABLE_AT)), "worn": (os.path.join(HOUSES, "harbour-house/worn.png"), worn_uv, ())}

# Sunday's rubble, half as large again as on the houses: the clock is the island's great work.
STONE_K, STONE_P, STONE_H, STONE_STRIP, STONE_W = 1.5, 3.3, 3.9, (3.96, 4.52), .46


def rubble(p, n, c, mid):
    z, middle = p.z / STONE_K, mid.z / STONE_K
    if "@" in c:                                       # a strip of large stones beside the corner x, y
        x, y = (float(q) for q in c.split("@")[1].split(","))
        side = abs(n.x) > abs(n.y)
        away = abs(p.y - y) if side else abs(p.x - x)
        return fold(z, .6, 4.9) / 5, (STONE_STRIP[side] + min(away / STONE_K, STONE_W - .01)) / 5
    k = max(0, math.ceil((middle - STONE_H) / STONE_P)) if middle > 0 else math.floor(middle / STONE_P)
    return along(p, n) / STONE_K / 5 + .13, (z - STONE_P * k) / 5


SUNDAY_WALLS = lambda: {"wall": (os.path.join(HOUSES, "sunday-house/stone.png"), rubble, sorted(
    [STONE_K * STONE_P * k for k in (-2, -1, 0)] + [STONE_K * (STONE_H + STONE_P * k) for k in range(6)] + [STONE_K * (4.9 + 4.3 * k) for k in range(4)]))}


def corner_stones(m, x, y, z0, z1, middle):
    """Painted, not modelled: a skin round the corner, a hair before the wall. middle: a point inside the wall."""
    w, sx, sy = STONE_W * STONE_K, (1 if x > middle[0] else -1), (1 if y > middle[1] else -1)
    a, b, c, d = x + sx * .012, x - sx * w, y + sy * .012, y - sy * w
    m.box((min(a, b), min(c, d), z0), (max(a, b), max(c, d), z1), "wall:#ffffff@%.3f,%.3f" % (x, y), quiet=True)


def tiles_round(m, ridge, eave, y0, y1, rows, pitch, tones, dice):
    """Half-round tiles in columns down one side of a roof, each lying on the next. ridge, eave: (x, z)."""
    a, b = Vector((ridge[0], 0, ridge[1])), Vector((eave[0], 0, eave[1]))
    down, long = (b - a).normalized(), (b - a).length
    up = Vector((down.z, 0, -down.x)) * (1 if down.x < 0 else -1)
    up = up if up.z > 0 else -up
    cols = round((y1 - y0) / pitch)
    pitch, step = (y1 - y0) / cols, long / rows
    arch5 = ((-1, 0), (-.72, .72), (0, 1), (.72, .72), (1, 0))
    for i in range(cols):
        for k in range(rows):
            y = y0 + pitch * (i + .5) + dice.uniform(-.012, .012)
            pts = []
            for d, w, h, lift in ((step * k, .40, .105, .0), (step * (k + 1) + .07, .47, .15, .055)):
                pts += [a + down * d + up * (lift + q * h) + Vector((0, y + s * w * pitch, 0)) for s, q in arch5]
            f = [(j, j + 1, j + 6, j + 5) for j in range(4)] + [(0, 5, 9, 4), (0, 4, 3, 2, 1), (5, 6, 7, 8, 9)]
            m.part(pts, f, tones[dice.choice((0, 0, 1, 1, 2, 3))], [(j, j + 5) for j in (1, 2, 3)])


def slates(m, ridge, eave, y0, y1, rows, cols, tones, dice, thick=.10):
    """Real slates, one closed wedge each, half a slate shifted in every other row."""
    a, b = Vector((ridge[0], 0, ridge[1])), Vector((eave[0], 0, eave[1]))
    down, long = (b - a).normalized(), (b - a).length
    up = Vector((-down.z, 0, down.x))
    up = up if up.z > 0 else -up
    wide, step = (y1 - y0) / cols, long / rows
    for k in range(rows):
        edges = [y0 + wide * i for i in range(cols + 1)] if k % 2 else [y0] + [y0 + wide * (i + .5) for i in range(cols)] + [y1]
        for l, h in zip(edges, edges[1:]):
            q, w = dice.uniform(-.05, .05), dice.uniform(-.05, .05)
            top, low = a + down * (step * k), a + down * (step * (k + 1) + .16)
            pts = [top + Vector((0, l + .006, 0)), top + Vector((0, h - .006, 0)), low + down * q + up * thick + Vector((0, l + .006, 0)), low + down * w + up * thick + Vector((0, h - .006, 0)),
                   low + down * (q - .02) + up * .02 + Vector((0, l + .006, 0)), low + down * (w - .02) + up * .02 + Vector((0, h - .006, 0))]
            m.part(pts, [(0, 1, 3, 2), (0, 4, 5, 1), (2, 3, 5, 4), (0, 2, 4), (1, 5, 3)], tones[dice.choice((0, 0, 0, 1, 1, 2, 2, 3, 4))])


# ---- the clock of Sunday: a gate

SPRING, HALF = 7.2, 3.4                                # the opening: 6.8 m wide, 10.6 m high in the middle
DEEP = 2.5
FACE = 17.8
SLATE, SLATE_2 = "#94938c", "#a5a297"                  # cut stone, as the sills and steps of the dyers' house
S_OAK = ("#82735f", "#72644f")                        # their oak
SLATES = ("roof:#ffffff", "roof:#e9ebec", "roof:#f6f4ec", "roof:#dcdfe1", "roof:#d0dae6")


def arch(half, spring, n):
    return [(half * math.cos(math.pi * i / n), spring + half * math.sin(math.pi * i / n)) for i in range(n + 1)]


def clock():
    m, r = Model(), random.Random(12)
    body = [(-7, -8), (-7, 25), (0, 27.6), (7, 25), (7, -8), (HALF, -8)] + arch(HALF, SPRING, 12) + [(-HALF, -8)]
    m.plate(body, 2 * DEEP, WALL, Matrix.Translation((0, DEEP, 0)) @ FLAT, soft_round=20)
    n = 11                                             # the arch stones, on both sides, one by one
    for y0, y1 in ((-DEEP - .12, -DEEP + .3), (DEEP - .3, DEEP + .12)):
        for i in range(n):
            a, b = math.pi * i / n + .012, math.pi * (i + 1) / n - .012
            out = 4.45 if i != n // 2 else 4.75
            q = [(rr * math.cos(t), SPRING + rr * math.sin(t)) for rr, t in ((HALF - .05, a), (out, a), (out, b), (HALF - .05, b))]
            m.plate(q, y1 - y0, (SLATE, SLATE_2)[i % 2], Matrix.Translation((0, y1, 0)) @ FLAT)
        for s in (-1, 1):
            m.box((min(s * (HALF - .10), s * 4.75), y0, SPRING - .50), (max(s * (HALF - .10), s * 4.75), y1, SPRING - .03), SLATE_2)
    for x in (-7, 7):
        for y in (-DEEP, DEEP):
            corner_stones(m, x, y, .56, 24.75, (0, 0))
            corner_stones(m, math.copysign(HALF, x), y, .56, SPRING - .51, (math.copysign(5, x), 0))
        s = 1 if x > 0 else -1
        m.box((min(s * 3.25, s * 7.25), -DEEP - .25, -8), (max(s * 3.25, s * 7.25), DEEP + .25, .55), SLATE)
    # The face. Its brass is polished: the only bright metal on a left island.
    front = -DEEP
    rim(m, 5.25, 6.05, front - .62, front + .2, BRASS_LIGHT, 32, (0, 0, FACE))
    rim(m, 5.98, 6.22, front - .36, front + .2, "#b99a58", 32, (0, 0, FACE))
    disc(m, 5.27, front - .22, front + .2, "#f1e6cd", 32, (0, 0, FACE))
    for i in range(12):
        a = math.tau * i / 12
        o = Vector((math.sin(a), 0, math.cos(a)))
        long, wide = (1.25, .52) if i % 3 == 0 else (.80, .32)
        at = Vector((0, front - .24, FACE))
        m.beam(at + o * (4.95 - long), at + o * 4.95, wide, .10, "#3b3833", (0, 1, 0))
    disc(m, .55, front - .42, front, BRASS_LIGHT, 14, (0, 0, FACE))
    # Real slates on boards. At the back they reach out over the works.
    for s in (-1, 1):
        a, b = Vector((s * 7.52, 0, 24.96)), Vector((s * .01, 0, 27.95))
        up = Vector((s * .37, 0, .93))
        pts = [Vector((v.x, y, v.z)) + w for v, w in ((a, up * -.01), (b, up * -.01), (b, -up * .24), (a, -up * .24)) for y in (-3.25, 5.25)]
        m.part(pts, [(0, 1, 3, 2), (2, 3, 5, 4), (4, 5, 7, 6), (6, 7, 1, 0), (0, 2, 4, 6), (1, 7, 5, 3)], S_OAK[1])
        slates(m, (s * .06, 27.96), (s * 7.58, 24.95), -3.35, 5.35, 7, 7, SLATES, r)
    m.beam((0, -3.5, 28.0), (0, 5.5, 28.0), .62, .42, SLATE)
    for x in (-6.6, 6.6):                              # brackets under the long eave
        m.beam((x, DEEP, 21.7), (x, 4.9, 24.7), .34, .36, S_OAK[1])
        m.beam((x, DEEP, 24.75), (x, 5.1, 24.75), .34, .34, S_OAK[0])
    works(m)
    return m


# The works hang on the back wall, where Fergus can reach them. Weight, rope, barrel, great wheel, small gear, scape wheel,
# pendulum. 6.2 m of pendulum swing once in five seconds: a slow tick every 2.5.
GREAT, SMALL, GEAR_M = 40, 8, .105
SCAPE_AT = Vector((-4.6, 0, 18.9))
GREAT_AT = SCAPE_AT + Vector((math.cos(math.radians(-14)), 0, math.sin(math.radians(-14)))) * GEAR_M * (GREAT + SMALL) / 2
PIVOT = Vector((-4.6, 0, 20.55))
LEDGE = 13.0
SHEAVE = Vector((5.35, 4.05, 22.6))


def works(m):
    y0, y1 = DEEP, 4.35
    for x, z in ((SCAPE_AT.x, SCAPE_AT.z), (GREAT_AT.x, GREAT_AT.z)):
        m.rod((x, y0, z), (x, y1, z), .10, 8, IRON)
    m.rod((PIVOT.x, y0, PIVOT.z), (PIVOT.x, y1, PIVOT.z), .08, 6, IRON)
    # A frame of two iron bars carries the outer ends.
    m.beam((-6.0, 4.42, 17.0), (.4, 4.42, 17.0), .16, .26, WOODS[1])
    m.beam((-6.0, 4.42, 21.05), (.4, 4.42, 21.05), .16, .26, WOODS[1])
    for x in (-5.9, .3):
        m.beam((x, 4.42, LEDGE), (x, 4.42, 21.3), .22, .16, WOODS[0], (0, 1, 0))
        m.beam((x, y0, 21.05), (x, 4.42, 21.05), .18, .18, WOODS[0])
    m.beam((SCAPE_AT.x, 4.42, 17.0), (SCAPE_AT.x, 4.42, 21.05), .24, .10, IRON, (0, 1, 0))
    m.beam((GREAT_AT.x, 4.42, 17.0), (GREAT_AT.x, 4.42, 21.05), .24, .10, IRON, (0, 1, 0))
    # The ledge and its ladder: he climbs up every day to wind it.
    for i in range(4):
        m.box((-6.6, y0 + .02 + i * .55, LEDGE - .12), (2.6, y0 + .53 + i * .55, LEDGE), WOODS[i % 3])
    for x in (-5.9, -2.0, 2.0):
        m.beam((x, y0, LEDGE - .24), (x, 4.65, LEDGE - .24), .26, .24, WOODS[1])
        m.beam((x, y0, LEDGE - 2.1), (x, 4.4, LEDGE - .3), .22, .22, WOODS[1])
    lx = -5.2
    for x in (lx - .35, lx + .35):
        m.beam((x, 5.15, -.6), (x, 4.75, LEDGE + 1.0), .10, .14, WOODS[2], (0, 1, 0))
    for i in range(24):
        z = .35 + i * .54
        y = 5.15 - .4 * (z + .6) / (LEDGE + 1.6)
        m.rod((lx - .35, y, z), (lx + .35, y, z), .035, 5, WOODS[0])
    # He winds from the ledge: a loop of rope over the barrel's outer rim.
    hub = GREAT_AT + Vector((0, 4.27, 0))
    loop = [hub + Vector((.83 * math.cos(t), 0, .83 * math.sin(t))) for t in [math.pi * k / 6 for k in range(7)]]
    m.tube([Vector((hub.x + .55, 4.27, 14.5)), Vector((hub.x + .80, 4.27, 15.2)), *loop, Vector((hub.x - .80, 4.27, 15.2)), Vector((hub.x - .55, 4.27, 14.5)), Vector((hub.x, 4.27, 14.2)), Vector((hub.x + .54, 4.27, 14.48))], .035, 4, ROPE)
    # Rope and weight.
    big = .62 + .05
    hub = GREAT_AT + Vector((0, 3.95, 0))
    top = Vector((SHEAVE.x, 3.95, SHEAVE.z))
    small = .50
    d = top - hub
    way, long = math.atan2(d.z, d.x), math.hypot(d.x, d.z)
    a = way + math.acos((big - small) / long)
    o = Vector((math.cos(a), 0, math.sin(a)))
    arc = [top + Vector((math.cos(t), 0, math.sin(t))) * small for t in [a - a * k / 4 for k in range(5)]]
    m.tube([hub + o * big, *arc, (top.x + small, 3.95, 8.4)], .05, 5, ROPE)
    pulley(m, top, .46, .24)
    m.rod(top - Vector((0, 1.5, 0)), top + Vector((0, .5, 0)), .07, 6, IRON)
    m.box((top.x - .14, 4.12, top.z - .3), (top.x + .14, 4.26, 24.6), WOODS[1])
    x = top.x + small
    m.lathe([(0, 8.55), (.12, 8.45), (.12, 8.25), (.52, 8.15), (.60, 7.95), (.60, 5.6), (.48, 5.4), (0, 5.4)], 12, [IRON] * 3 + [SLATE_2, SLATE_2, SLATE, SLATE], Matrix.Translation((x, 3.95, 0)))
    rim_at = Matrix.Translation((x, 3.95, 0))
    for z in (7.3, 6.1):
        m.lathe([(.58, z), (.65, z), (.65, z + .16), (.58, z + .16)], 12, IRON, rim_at, ring=True)


def far_clock():
    m = Model()
    body = [(-7, -8), (-7, 25), (0, 27.6), (7, 25), (7, -8), (HALF, -8)] + arch(HALF, SPRING, 5) + [(-HALF, -8)]
    m.plate(body, 2 * DEEP, WALL, Matrix.Translation((0, DEEP, 0)) @ FLAT)
    m.plate([(-7.75, 24.8), (0, 27.9), (7.75, 24.8), (7.75, 25.2), (0, 28.3), (-7.75, 25.2)], 8.7, ROOF, Matrix.Translation((0, 5.35, 0)) @ FLAT)
    disc(m, 6.1, -DEEP - .5, -DEEP, BRASS_LIGHT, 14, (0, 0, FACE))
    disc(m, 5.2, -DEEP - .56, -DEEP - .4, "#f1e6cd", 14, (0, 0, FACE))
    for i in range(12):
        a = math.tau * i / 12
        o = Vector((math.sin(a), 0, math.cos(a)))
        at = Vector((0, -DEEP - .56, FACE))
        m.beam(at + o * 3.9, at + o * 4.9, .5, .08, "#3b3833", (0, 1, 0))
    m.box((-6.6, DEEP, LEDGE - .3), (2.6, 4.7, LEDGE), WOODS[1])
    return m


def hand(long, wide, tail, y, thick, colour, sides=False):
    """Points up at rest. Its axle is the origin."""
    m = Model()
    q = [(-wide * .55, -tail), (wide * .55, -tail), (wide * .5, 0), (wide, long * .66), (0, long), (-wide, long * .66), (-wide * .5, 0)]
    m.plate(q, thick, colour, Matrix.Translation((0, y + thick / 2, 0)) @ FLAT)
    disc(m, wide * 1.05, y - thick * .8, y + thick * .5 + .02, colour, 12)
    return m


def far_hand(long, wide, tail, y, colour):
    m = Model()
    m.box((-wide * .7, y - .05, -tail), (wide * .7, y + .05, long), colour)
    return m


def sweep_hand(far=False):
    """The slim one that everybody sees moving: a step for every tick."""
    m = Model()
    if far:
        m.box((-.12, -.05, -1.6), (.12, .05, 4.9), "#a8752f")
        return m
    m.beam((0, 0, -1.7), (0, 0, 4.95), .17, .09, "#b98a3e", (0, 1, 0), .6)
    rim(m, .30, .52, -.06, .06, "#b98a3e", 12, (0, 0, -1.75))
    disc(m, .30, -.14, .08, BRASS_LIGHT, 12)
    return m


def great_wheel():
    m = Model()
    # A gap looks at the small gear. 1.5 degrees more, because a step counts from below for a wheel that turns back.
    cog(m, GREAT, GEAR_M, -.10, .20, BRASS_LIGHT, 180 - 14 + 4.5 + 1.5, 1.62)
    spokes(m, 6, .3, 1.75, .26, 0, .16, "#b99a58")
    disc(m, .42, -.24, .24, BRASS_LIGHT, 12)
    # The barrel, with the rope in seven turns, and the square for the winding crank.
    turns = 6
    m.lathe([(0, .30)] + [(.62, .30 + .9 * i / turns) for i in range(turns + 1)] + [(0, 1.2)], 14, [ROPE] + [ROPE if i % 2 else other(ROPE, 9) for i in range(turns)] + [ROPE], turned("Y"))
    disc(m, .78, .22, .30, WOODS[1], 14)
    disc(m, .78, 1.2, 1.28, WOODS[1], 14)
    return m


def scape_wheel():
    m = Model()
    n, out, foot = 24, 1.12, .92
    pts = []
    for i in range(n):                                 # pointed teeth that lean: only one kind of wheel has them
        a = math.tau * i / n
        for rr, t in ((foot, a), (out, a + .20), (out, a + .225), (foot, a + .235)):
            pts.append((rr * math.cos(t), rr * math.sin(t)))
    m.plate(pts, .14, BRASS_LIGHT, Matrix.Translation((0, .52, 0)) @ FLAT, [circle(.74, 16)])
    spokes(m, 4, .12, .80, .15, .45, .12, "#b99a58")
    disc(m, .20, .30, .60, BRASS_LIGHT, 10)
    cog(m, SMALL, GEAR_M, -.14, .28, WOODS[2], -14)
    disc(m, .16, -.2, .5, IRON, 8)
    return m


def pendulum():
    """Hangs from its origin, with the anchor that lets the scape wheel go tooth by tooth."""
    m = Model()
    L = 6.2
    disc(m, .17, .24, .66, IRON, 10)
    low = SCAPE_AT.z - PIVOT.z
    pts = [(-1.0, low + .80), (-1.12, low + .98), (-.72, -.40), (0, .16), (.72, -.40), (1.12, low + .98), (1.0, low + .80), (.62, -.62), (0, -.17), (-.62, -.62)]
    m.plate(pts, .13, IRON, Matrix.Translation((0, .52, 0)) @ FLAT)
    # The rod opens into an eye where the scape wheel's shaft goes through it: 14 cm of swing to each side there.
    m.beam((0, .85, .1), (0, .85, low + .50), .13, .07, WOODS[2], (0, 1, 0))
    m.beam((0, .85, low - .50), (0, .85, -L), .13, .07, WOODS[2], (0, 1, 0))
    eye = lambda a, b: [(a * math.cos(math.tau * k / 14), low + b * math.sin(math.tau * k / 14)) for k in range(14)]
    m.plate(eye(.44, .56), .09, IRON, Matrix.Translation((0, .895, 0)) @ FLAT, [eye(.32, .43)])
    m.rod((0, .4, 0), (0, .95, 0), .09, 6, IRON)
    m.lathe([(0, -.17), (.30, -.15), (.62, 0), (.30, .15), (0, .17)], 18, BRASS_LIGHT, Matrix.Translation((0, .85, -L)) @ turned("Y"))
    return m


def clock_boxes():
    b = []
    full = lambda x0, x1, y0, y1, z0, z1: b.append([[round((x0 + x1) / 2, 3), round((y0 + y1) / 2, 3), round((z0 + z1) / 2, 3)], [round(x1 - x0, 3), round(y1 - y0, 3), round(z1 - z0, 3)]])
    for s in (-1, 1):                                  # game axes: y up, z to the front
        full(*sorted((s * HALF, s * 7.0)), -4, SPRING, -DEEP, DEEP)
        n = 5
        for k in range(n):                             # the arch, in steps that stay within 0.35 m of the stone
            lo, hi = HALF * k / n, HALF * (k + 1) / n
            at = math.sqrt(HALF ** 2 - ((lo + hi) / 2) ** 2)
            full(*sorted((s * at, s * 7.0)), SPRING + lo, SPRING + hi, -DEEP, DEEP)
    full(-7.0, 7.0, SPRING + HALF, 25.0, -DEEP - .3, DEEP)
    full(-5.6, 5.6, 25.0, 26.2, -5.2, 3.2)
    full(-2.6, 2.6, 26.2, 27.6, -5.2, 3.2)
    full(-6.6, 2.6, LEDGE - .3, 21.2, -4.6, -DEEP)
    full(5.2, 6.5, 5.4, 22.9, -4.6, -DEEP)
    return b


def make_clock():
    BOXES["clock"] = clock_boxes()
    save("clock", clock(), far_clock(), SUNDAY_WALLS())
    save("clock_hand", sweep_hand(), sweep_hand(True))
    save("clock_hand_minute", hand(4.7, .30, 1.2, 0, .10, "#3b3833"), far_hand(4.7, .30, 1.2, 0, "#3b3833"))
    save("clock_hand_hour", hand(3.2, .42, .9, 0, .10, "#3b3833"), far_hand(3.2, .42, .9, 0, "#3b3833"))
    save("clock_great", great_wheel())
    save("clock_scape", scape_wheel())
    save("clock_pendulum", pendulum())
    y = DEEP + 1.0
    print("PARTS clock", json.dumps({"clock_hand_hour": [0, FACE, DEEP + .52], "clock_hand_minute": [0, FACE, DEEP + .70], "clock_hand": [0, FACE, DEEP + .86],
          "clock_great": [round(GREAT_AT.x, 3), round(GREAT_AT.z, 3), -(DEEP + .55)], "clock_scape": [round(SCAPE_AT.x, 3), round(SCAPE_AT.z, 3), -(DEEP + .55)], "clock_pendulum": [round(PIVOT.x, 3), round(PIVOT.z, 3), -(DEEP + .55)]}))


# ---- the honey hoist of Doorstep: a flat wheel under a hat

RING, PINION, RING_M = 30, 10, .16
FLOOR, WHEEL_AT = 6.0, 8.45                            # the wheel lies in this height, and so does the cable
CASE_AT = RING_M * (RING + PINION) / 2                 # 3.2 m from the mast, on +X, where the pipe comes in
CABLE, BIG = 1.4, 6.35                                 # half the distance of the two cables; the wheel's groove
STRUT = (4.75, 5.45)                                  # where the hat's struts stand and end, in x and y
GUIDE = 9.0                                            # how far behind the mast the cables pass their rollers
LAY = turned((0, -1, 0))                               # what will be up in the game looks to the front in the file


def lying(m, before):
    """A thing that turns round an upright axle stands on edge in its file; the game lays it down."""
    place(m, before, Matrix.Rotation(math.radians(90), 4, "X"))


def octagon(m, rings, colours, n=8):
    m.lathe(rings, n, colours, None, about=22.5)


def hoist_house():
    m, r = Model(), random.Random(21)
    w = 4.5
    m.box((-w, -w, -9), (w, w, FLOOR), WALL)
    for x in (-w, w):
        for y in (-w, w):
            quoins(m, x, y, .1, FLOOR - .1, r)
    m.box((-w - .12, -w - .12, -9), (w + .12, w + .12, .35), BARE)
    for i in range(8):                                 # beam ends carry the flat roof
        x = -w + .55 + i * 1.128
        for y in (-w - .28, w):
            m.box((x - .14, y, FLOOR - .52), (x + .14, y + .28, FLOOR - .22), WOODS[1])
    m.box((-w - .52, -w - .52, FLOOR - .2), (w + .52, w + .52, FLOOR + .14), WOODS[0])
    # The front: a wide door for boxes, two windows.
    m.box((-1.45, -w - .10, 0), (1.45, -w + .1, 3.15), BARE)
    for i in range(6):
        m.box((-1.15 + i * .385, -w - .17, .06), (-1.15 + i * .385 + .37, -w - .02, 2.85), ("#557287", "#5c798e")[i % 2])
    m.box((-1.75, -w - .22, 2.88), (1.75, -w + .1, 3.26), WOODS[1])
    for s in (-1, 1):
        m.box((s * 3.0 - .52, -w - .06, 2.0), (s * 3.0 + .52, -w + .1, 3.4), "#51606b")
        m.beam((s * 3.0, -w - .09, 2.0), (s * 3.0, -w - .09, 3.4), .10, .06, WOODS[1], (0, 1, 0))
        m.box((s * 3.0 - .72, -w - .20, 1.80), (s * 3.0 + .72, -w + .1, 2.0), BARE)
        for q in (-1, 1):
            m.box((s * 3.0 + q * .82 - .27, -w - .14, 1.98), (s * 3.0 + q * .82 + .27, -w - .02, 3.42), HIVE)
        m.box((s * 3.0 - .75, -w - .16, 3.42), (s * 3.0 + .75, -w + .1, 3.66), WOODS[1])
    # The mast stands still. The wheel turns round it, and the hat rests on it.
    m.lathe([(0, FLOOR), (.62, FLOOR), (.50, 13.3), (0, 13.3)], 12, WOODS[1])
    m.lathe([(0, 7.15), (1.0, 7.15), (1.0, 7.38), (0, 7.38)], 12, IRON)
    # The hat stands on four struts, one on each corner of the house. There they pass outside the wheel's rim (6.62) and the cable.
    for x in (-1, 1):
        for y in (-1, 1):
            foot, head = Vector((x * STRUT[0], y * STRUT[0], FLOOR + .10)), Vector((x * STRUT[1], y * STRUT[1], 11.32))
            m.beam(foot, head, .34, .34, WOODS[1], (x, y, 0))
            m.box((foot.x - .24, foot.y - .24, FLOOR + .12), (foot.x + .24, foot.y + .24, FLOOR + .42), IRON)
            m.beam(head * .97 + UP3(.18), (x * .30, y * .30, 13.05), .28, .30, WOODS[0])
    for s in (-1, 1):
        q = STRUT[1] - .08
        m.beam((-q - .35, s * q, 10.98), (q + .35, s * q, 10.98), .28, .30, WOODS[2])
        m.beam((s * q, -q - .30, 10.70), (s * q, q + .30, 10.70), .28, .26, WOODS[0])
    hat(m, r)
    # The dead line: the island's longest pipe ends here. It went green, and its needle lies at nothing.
    x, y = w + .34, 0
    m.tube([(7.2, y, 1.5), (7.2, y, 3.0), (x + .5, y, 3.0), (x + .5, y, FLOOR + .55), (CASE_AT, y, FLOOR + .55)], .27, 8, GREEN, .5, 3)
    for z in (3.9, 5.2):
        m.lathe([(0, z), (.36, z), (.36, z + .16), (0, z + .16)], 10, GREEN_2, Matrix.Translation((x + .5, y, 0)))
        m.box((w, y - .10, z + .02), (x + .5, y + .10, z + .14), IRON)
    m.dial(.42, .14, CREAM, (-120, 0, 120), INKY, Matrix.Translation((x + .5, y - .32, 4.6)) @ Matrix.Rotation(math.radians(90), 4, "X"))
    m.beam((x + .5, y - .48, 4.6), (x + .5 - .26, y - .48, 4.45), .07, .03, INKY, (0, 1, 0))
    m.rod((x + .5, y - .34, 4.6), (x + .5, y, 4.6), .10, 6, GREEN)
    m.lathe([(.26, -.05), (.36, -.05), (.36, .05), (.26, .05)], 10, IRON, turned("X", (x + 1.12, y, 3.62)), ring=True)
    m.rod((x + .5, y, 3.62), (x + 1.16, y, 3.62), .06, 6, IRON)
    for q in ((0, .3, 0), (0, 0, .3)):
        m.rod(Vector((x + 1.12, y, 3.62)) - Vector(q), Vector((x + 1.12, y, 3.62)) + Vector(q), .04, 5, IRON)
    # The round engine case, lying: its shaft carries the small gear.
    m.lathe([(0, FLOOR + .14), (.98, FLOOR + .14), (1.08, FLOOR + .30), (1.08, FLOOR + .92), (.92, FLOOR + 1.06), (0, FLOOR + 1.06)], 16, [GREEN_2, GREEN_2, GREEN, COPPER_DULL, GREEN_2], Matrix.Translation((CASE_AT, 0, 0)))
    m.rod((CASE_AT, 0, FLOOR + 1.0), (CASE_AT, 0, 7.98), .14, 8, IRON)
    # Rollers at the back bring the two cables together and hold them down where they start to climb.
    for s in (-1, 1):
        m.beam((s * 3.1, GUIDE + .1, -9), (s * 3.1, GUIDE + .1, 9.9), .46, .46, WOODS[1], (0, 1, 0))
        m.beam((s * 3.1, GUIDE - .1, 5.2), (s * 3.1, w, 2.6), .30, .30, WOODS[0], (1, 0, 0))
        m.lathe([(0, WHEEL_AT - .30), (.62, WHEEL_AT - .30), (.50, WHEEL_AT), (.62, WHEEL_AT + .30), (0, WHEEL_AT + .30)], 12, WOODS[2], Matrix.Translation((s * (CABLE + .58), GUIDE - .55, 0)))
        m.rod((s * (CABLE + .58), GUIDE - .55, 7.6), (s * (CABLE + .58), GUIDE - .55, 9.4), .10, 6, IRON)
    m.beam((-3.5, GUIDE + .1, 9.72), (3.5, GUIDE + .1, 9.72), .42, .36, WOODS[0])
    m.beam((-3.3, GUIDE - .5, 9.35), (3.3, GUIDE - .5, 9.35), .34, .24, WOODS[2])
    m.beam((-3.3, GUIDE - .5, 7.65), (3.3, GUIDE - .5, 7.65), .34, .24, WOODS[2])
    m.rod((-3.1, GUIDE + .25, WHEEL_AT + .26), (3.1, GUIDE + .25, WHEEL_AT + .26), .20, 10, WOODS[2])
    # The cable's lower loop: round the wheel, past the rollers. From there on the island draws it.
    line = .13
    run = []
    p = Vector((CABLE + .08, GUIDE - .55, 0))
    reach = p.length
    lean = math.atan2(p.y, p.x) - math.acos((BIG + line) / reach)
    start_a = lean
    for k in range(13):
        a = start_a - (math.pi + 2 * start_a) * k / 12
        run.append(Vector((math.cos(a), math.sin(a), 0)) * (BIG + line) + UP3(WHEEL_AT))
    ends = [Vector((s * CABLE, GUIDE + d, WHEEL_AT)) for s, d in ((1, .25), (1, -.55), (-1, -.55), (-1, .25))]
    m.tube([ends[0], ends[1], *run, ends[2], ends[3]], line, 6, "#4d4a45")
    return m


COPPER_DULL = "#8f8a72"
UP3 = lambda z: Vector((0, 0, z))


def hat(m, r):
    """A round straw hat with eight sides, two pitches and a ragged brim."""
    n = 16
    rows = []
    for k, (rad, z) in enumerate(((7.95, 11.30), (7.5, 11.80), (4.4, 14.3), (2.15, 15.75), (.42, 17.9), (.0, 18.05))):
        rows.append([(rad * math.cos(math.tau * i / n), rad * math.sin(math.tau * i / n), z - (.34 if k == 0 and i % 2 else 0) + (r.uniform(-.06, .06) if k == 0 else 0)) for i in range(n)])
    under = [(6.6 * math.cos(math.tau * i / n), 6.6 * math.sin(math.tau * i / n), 11.62) for i in range(n)]
    p = [q for row in rows[:5] for q in row] + [(0, 0, 18.05)] + under + [(0, 0, 13.6)]
    f, c, soft = [], [], set()
    for k in range(4):
        for i in range(n):
            j = (i + 1) % n
            f.append((k * n + i, k * n + j, (k + 1) * n + j, (k + 1) * n + i))
            c.append(ROOF)
            soft.add((k * n + i, (k + 1) * n + i))
            if k in (0, 2):
                soft.add(((k + 1) * n + i, (k + 1) * n + j))
    top, u = 5 * n, 5 * n + 1
    for i in range(n):
        j = (i + 1) % n
        f += [(4 * n + i, 4 * n + j, top), (i, u + i, u + j, j), (u + i, u + n, u + j)]
        c += [ROOF, "roof:#c9b48a", "roof:#c9b48a"]
        soft |= {(4 * n + i, top), (u + i, u + n)}
    m.part(p, f, c, soft)
    for z, rad in ((13.05, 5.86), (15.08, 3.28)):      # two ropes round it, and four down with stones
        m.lathe([(rad - .10, z - .09), (rad + .07, z - .09), (rad + .07, z + .09), (rad - .10, z + .09)], n, ROPE, ring=True)
    for i in range(4):
        a = math.tau * (i + .25) / 4                    # clear of the struts
        o = Vector((math.cos(a), math.sin(a), 0))
        m.tube([o * .5 + UP3(17.95), o * 2.25 + UP3(15.82), o * 4.48 + UP3(14.36), o * 7.55 + UP3(11.88), o * 8.12 + UP3(11.25), o * 8.12 + UP3(10.5)], .07, 5, ROPE)
        stone(m, tuple(o * 8.12 + UP3(10.25)), (.52, .48, .32), 45 * i, STONES[i % 3], r)


def far_hoist_house():
    m = Model()
    m.box((-4.5, -4.5, -9), (4.5, 4.5, 6.1), WALL)
    m.box((-1.2, -4.56, 0), (1.2, -4.4, 2.9), "#557287")
    m.rod((0, 0, 6), (0, 0, 12), .6, 6, WOODS[1])
    for x in (-1, 1):
        for y in (-1, 1):
            m.beam((x * STRUT[0], y * STRUT[0], 6.1), (x * STRUT[1], y * STRUT[1], 11.6), .36, .36, WOODS[1], (x, y, 0))
    m.lathe([(0, 11.9), (7.8, 11.35), (4.4, 14.3), (2.1, 15.75), (0, 18.05)], 8, [ROOF_2, ROOF, ROOF, ROOF])
    for s in (-1, 1):
        m.beam((s * 3.1, GUIDE + .1, -9), (s * 3.1, GUIDE + .1, 9.9), .46, .46, WOODS[1], (0, 1, 0))
    m.beam((-3.5, GUIDE + .1, 9.72), (3.5, GUIDE + .1, 9.72), .42, .36, WOODS[0])
    m.rod((5.3, 0, 3), (5.3, 0, 6.5), .3, 6, GREEN)
    return m


def hoist_wheel():
    m = Model()
    up = LAY
    n = 24
    # Two rings of planks with a groove between them for the cable.
    for z0, z1, k in ((-.45, -.14, 0), (.14, .45, 1)):
        for i in range(8):
            a0, a1 = math.tau * i / 8 + k * .39 + .002, math.tau * (i + 1) / 8 + k * .39 - .002
            pts = [(5.55 * math.cos(a0 + (a1 - a0) * q / 3), 5.55 * math.sin(a0 + (a1 - a0) * q / 3)) for q in range(4)]
            out = [(6.62 * math.cos(a0 + (a1 - a0) * q / 3), 6.62 * math.sin(a0 + (a1 - a0) * q / 3)) for q in range(3, -1, -1)]
            m.plate(pts + out, z1 - z0 - .01, WOODS[(i + k) % 3], up @ Matrix.Translation((0, 0, z0)), soft_round=25)
    m.lathe([(5.62, -.16), (6.34, -.16), (6.34, .16), (5.62, .16)], n, WOODS[1], up, ring=True)
    for i in range(8):
        a = math.tau * (i + .5) / 8
        o = Vector((math.cos(a), 0, math.sin(a)))
        m.beam(o * .95, o * 5.75, .44, .46, WOODS[i % 2], (0, 1, 0))
        m.rod(o * 5.95 + Vector((0, -.50, 0)), o * 5.95 + Vector((0, .50, 0)), .10, 6, "#c9b48a")
    m.lathe([(.68, -.50), (1.30, -.50), (1.30, .50), (.68, .50)], 16, WOODS[1], up, ring=True)
    # The driven ring below its spokes. Y is down here: the file's back becomes the underside.
    m.plate(gear(RING, RING_M, 180 / RING), .30, BRASS_LIGHT, up @ Matrix.Translation((0, 0, -.92)), [circle(1.75, 20)])
    for i in range(8):
        a = math.tau * (i + .5) / 8
        o = Vector((math.cos(a), 0, math.sin(a))) * 1.95
        m.rod(o + Vector((0, .15, 0)), o + Vector((0, .66, 0)), .13, 6, IRON)
    return m


def far_hoist_wheel():
    m = Model()
    m.lathe([(5.6, -.42), (6.6, -.42), (6.6, .42), (5.6, .42)], 14, WOODS[0], LAY, ring=True)
    spokes(m, 8, .5, 5.8, .44, 0, .44, WOODS[1], math.tau / 16)
    return m


def hoist_pinion():
    m = Model()
    m.plate(gear(PINION, RING_M), .40, WOODS[2], LAY @ Matrix.Translation((0, 0, -.20)))
    m.lathe([(0, -.28), (.42, -.28), (.42, .30), (0, .30)], 12, BRASS_LIGHT, LAY)
    return m


HEAD_AT = 7.0


def hoist_head():
    """The upper end, among the hives. Its little flat wheel turns the cable back."""
    m, r = Model(), random.Random(5)
    for s in (-1, 1):
        m.beam((s * 2.9, 0, -4), (s * 2.35, 0, 8.3), .50, .50, WOODS[1], (0, 1, 0))
        m.beam((s * 2.75, 2.9, -4), (s * 2.42, .2, 6.0), .36, .36, WOODS[0], (1, 0, 0))   # against the pull
        stone(m, (s * 2.75, .75, .15), (1.1, .9, .5), 10 * s, STONES[1], r)
    for z, c in ((8.05, 0), (5.95, 2)):
        m.beam((-2.95, 0, z), (2.95, 0, z), .46, .40, WOODS[c])
    m.rod((0, 0, 5.8), (0, 0, 8.35), .14, 8, IRON)
    for x in (-2.35, 2.35):                            # rafters, then the same thatch as the harbour bell's
        m.beam((x, 0, 8.2), (x, 0, 9.55), .30, .30, WOODS[1], (0, 1, 0))
        for d in (-1, 1):
            m.beam((x, d * .1, 8.35), (x, d * 1.25, 8.72), .20, .20, WOODS[0])
    thatch(m, 3.5, (1.75, 8.55), (0, 10.15), .34, r, 10)
    for x in (-1.7, 1.75):
        m.tube([(x, -1.92, 7.75), (x, -1.92, 8.53), (x, -.94, 9.55), (x, -.31, 10.18), (x, .31, 10.18), (x, .94, 9.55), (x, 1.92, 8.53), (x, 1.92, 7.75)], .055, 5, ROPE)
        for d in (-1, 1):
            stone(m, (x, d * 1.92, 7.55), (.40, .36, .26), 25 * d + 30 * x, STONES[1], r)
    return m


def far_hoist_head():
    m = Model()
    for s in (-1, 1):
        m.beam((s * 2.9, 0, -4), (s * 2.35, 0, 8.3), .50, .50, WOODS[1], (0, 1, 0))
    m.beam((-2.95, 0, 5.95), (2.95, 0, 5.95), .46, .4, WOODS[2])
    m.plate([(-1.8, 8.4), (1.8, 8.4), (0, 10.15)], 7, ROOF, Matrix(((0, 0, 1, -3.5), (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1))))
    return m


def hoist_head_wheel():
    m = Model()
    m.lathe([(0, -.30), (1.55, -.30), (1.55, -.13), (1.27, -.05), (1.27, .05), (1.55, .13), (1.55, .30), (0, .30)], 18, [WOODS[0], WOODS[1], WOODS[2], WOODS[2], WOODS[2], WOODS[1], WOODS[0]], LAY)
    m.boards(1.42, .06, WOODS, LAY @ Matrix.Translation((0, 0, .31)))
    m.lathe([(0, -.42), (.32, -.42), (.32, .46), (0, .46)], 10, BRASS_LIGHT, LAY)
    return m


CABLE = 58.3                                           # measured on the finished island, sky/baked/doorstep.res


def hoist_car():
    """Hangs from its origin, on one cable. For boxes only. One corner is new wood: Tam flew into it."""
    m, r = Model(), random.Random(8)
    # One wheel, right over the load, so the car hangs upright. Doorstep's cable climbs at CABLE degrees and is .3 thick:
    # the axle stands so high that the groove rests on it.
    axle = (.46 + .16) / math.cos(math.radians(CABLE))
    m.lathe([(0, -.24), (.62, -.24), (.62, -.20), (.46, -.17), (.46, .17), (.62, .20), (.62, .24), (0, .24)], 18, BRASS_LIGHT, turned("X", (0, 0, axle)))
    m.rod((-.42, 0, axle), (.42, 0, axle), .10, 8, IRON)
    for s in (-1, 1):
        m.box((s * .33 - .05, -.14, -.72), (s * .33 + .05, .14, axle + .21), IRON)
    m.box((-.44, -.18, -.90), (.44, .18, -.70), IRON)
    m.beam((0, 0, -.88), (0, 0, -2.0), .16, .16, IRON, (0, 1, 0))
    m.beam((-1.5, 0, -2.0), (1.5, 0, -2.0), .24, .22, WOODS[1])
    for s in (-1, 1):
        m.beam((s * 1.42, 0, -1.95), (s * 1.42, 0, -5.0), .16, .10, IRON, (0, 1, 0))
    m.box((-1.40, -1.25, -5.05), (1.40, 1.25, -4.86), WOODS[1])
    new = "#cdb58a"
    for k in range(3):
        z = -4.84 + k * .46
        for s in (-1, 1):
            broken = s < 0 and k > 0
            if broken:                                 # the front planks were replaced on one side, and one is short
                m.box((-1.40, s * 1.25 - .05, z), (.28, s * 1.25 + .05, z + .43), WOODS[k % 3])
                m.box((.30, s * 1.25 - .09, z - .03 * k), (1.44, s * 1.25 + .03, z + .43 - .05 * k), new)
            else:
                m.box((-1.40, s * 1.25 - .05, z), (1.40, s * 1.25 + .05, z + .43), WOODS[k % 3])
            m.box((s * 1.34 - .05, -1.19, z), (s * 1.34 + .05, 1.19, z + .43), WOODS[(k + 1) % 3])
    m.tube([(1.44, -1.36, -4.62), (1.50, -.95, -4.55), (1.47, -.9, -4.0), (1.40, -1.37, -3.9), (.95, -1.40, -4.3)], .045, 4, ROPE)
    for x, y, z, c in ((-.72, -.55, -4.85, HIVE), (.15, -.5, -4.85, other(HIVE, 9)), (-.70, .45, -4.85, other(HIVE, 9)), (.62, .52, -4.85, HIVE), (-.35, .0, -4.02, HIVE)):
        m.box((x - .40, y - .44, z), (x + .40, y + .44, z + .66), c)
        m.box((x - .44, y - .48, z + .66), (x + .44, y + .48, z + .76), WOODS[2])
    return m


def far_hoist_car():
    m = Model()
    m.beam((0, 0, 0), (0, 0, -2.1), .2, .2, IRON, (0, 1, 0))
    m.box((-1.4, -1.25, -5.05), (1.4, 1.25, -3.46), WOODS[0])
    m.box((-1.0, -.9, -3.46), (.9, .9, -3.2), HIVE)
    return m


def box(x0, x1, y0, y1, z0, z1):
    """A hit box in the game's axes: y up, z to the front."""
    return [[round((x0 + x1) / 2, 3), round((y0 + y1) / 2, 3), round((z0 + z1) / 2, 3)], [round(x1 - x0, 3), round(y1 - y0, 3), round(z1 - z0, 3)]]


def make_hoist():
    BOXES["hoist_house"] = [box(-4.6, 4.6, -4, 6.1, -4.6, 4.6), box(-6.1, 6.1, 8.0, 8.9, -6.1, 6.1), box(-7.2, 7.2, 11.3, 13.1, -7.2, 7.2), box(-4.4, 4.4, 13, 14.6, -4.4, 4.4), box(-1.8, 1.8, 14.6, 17.6, -1.8, 1.8),
                            box(-1.0, 1.0, 6.1, 11.4, -1.0, 1.0), box(2.8, 3.4, -4, 9.9, -GUIDE - .4, -GUIDE + .2), box(-3.4, -2.8, -4, 9.9, -GUIDE - .4, -GUIDE + .2),
                            *(box(x * 5.1 - .55, x * 5.1 + .55, 6.0, 11.4, z * 5.1 - .55, z * 5.1 + .55) for x in (-1, 1) for z in (-1, 1))]
    BOXES["hoist_head"] = [box(-3.5, 3.5, 5.7, 10.1, -1.8, 1.8)]
    save("hoist_house", hoist_house(), far_hoist_house())
    save("hoist_wheel", hoist_wheel(), far_hoist_wheel())
    save("hoist_pinion", hoist_pinion())
    save("hoist_head", hoist_head(), far_hoist_head())
    save("hoist_head_wheel", hoist_head_wheel())
    save("hoist_car", hoist_car(), far_hoist_car())


# ---- the belt house of Shrug: a tower, a belt, a stand, nine wheels

ROW = .6                                               # height of the row's belt
STAND_X, JACK_HIGH, JACK_R = 1.6, 2.75, .95
BACK = -1.3                                            # the belt runs this far behind the row, in the game's z
TOWER_AT = Vector((-13.2, 8.05, 0))                     # x and height of the great pulley
GREAT_R = 1.9
PEGS, STAVES, PEG_R = 16, 8, .64
LANTERN_R = PEG_R * STAVES / PEGS
BELT = "#6b4a36"


def strap(m, loop, wide, thick, colour, at_y):
    """A closed belt: a band along a loop of (x, z), counterclockwise, its middle in the plane y = at_y."""
    n, p, f, soft = len(loop), [], [], set()
    for i in range(n):
        a, b = Vector(loop[i - 1]), Vector(loop[(i + 1) % n])
        d = (b - a).normalized()
        out = Vector((d.y, -d.x)) * thick
        x, z = loop[i]
        p += [(x, at_y - wide / 2, z), (x, at_y + wide / 2, z), (x + out.x, at_y + wide / 2, z + out.y), (x + out.x, at_y - wide / 2, z + out.y)]
    for i in range(n):
        j = (i + 1) % n
        for k in range(4):
            l = (k + 1) % 4
            f.append((i * 4 + k, i * 4 + l, j * 4 + l, j * 4 + k))
        soft |= {(i * 4 + k, i * 4 + (k + 1) % 4) for k in range(4)}
    m.part(p, f, colour, soft)


def belt_loop():
    """Round both pulleys, as (x, height). Also the two straight runs."""
    a, b = Vector((TOWER_AT.x, TOWER_AT.y)), Vector((STAND_X, JACK_HIGH))
    d = b - a
    way, long = math.atan2(d.y, d.x), d.length
    n = math.acos((GREAT_R - JACK_R) / long)
    up, low = way + n, way - n
    arc = lambda o, r, t0, t1, k: [(o.x + r * math.cos(t0 + (t1 - t0) * i / k), o.y + r * math.sin(t0 + (t1 - t0) * i / k)) for i in range(k + 1)]
    e = .01
    great = arc(a, GREAT_R + e, up, low + math.tau, 12)
    small = arc(b, JACK_R + e, low, up, 8)
    return great + small, (great[0], small[-1]), (great[-1], small[0])


def belt_house():
    m, r = Model(), random.Random(31)
    y = -BACK                                          # the belt's plane in the file
    x0, x1, half, top = -19.5, -12.5, 3.5, 11.0
    slot0, slot1 = y - .55, y + .55
    m.box((x0, y - half, -8), (x1, y + half, 5.11), WALL)
    m.box((x0, y - half, 5.13), (x1, slot0, top), WALL)
    m.box((x0, slot1, 5.13), (x1, y + half, top), WALL)
    m.box((x0, slot0 - .02, 5.13), (-15.7, slot1 + .02, top - .02), WALL_2)
    # The gables, over the slot too.
    m.plate([(x0, top + .02), (x1, top + .02), (x1, 11.34), ((x0 + x1) / 2, 14.78), (x0, 11.34)], 2 * half - .1, WALL, Matrix.Translation((0, y + half - .05, 0)) @ FLAT)
    m.box((x1 - .3, slot0 - .5, 5.24), (x1 + .16, slot1 + .5, 5.80), WOODS[0])
    m.box((x1 - .3, slot0 - .5, top - .45), (x1 + .12, slot1 + .5, top - .05), WOODS[0])
    f, mid = y - half, (x0 + x1) / 2
    # Two courses of brick, one at the upper floor all round, one under each gable.
    for a, b in ((x0 - .07, x0 + .1), (x1 - .1, x1 + .07)):
        m.box((a, f + .102, 5.024), (b, y + half - .102, 5.226), "#cf8f69")
    for a, b in ((f - .07, f + .1), (y + half - .1, y + half + .07)):
        m.box((x0 - .07, a, 5.02), (x1 + .07, b, 5.23), "#cf8f69")
        m.box((x0 - .07, a, 10.92), (x1 + .07, b, 11.12), "#cf8f69")
    worn_corner(m, (x1, f, 0), 1, -1, 1.7)
    worn_corner(m, (x0, f, 6.5), -1, -1, 1.9)
    worn_corner(m, (x1, y + half, 7.0), 1, 1, 1.6)
    # Boards, and on them the potter's round tiles. Purlins and verge boards carry them past the gables.
    for s in (-1, 1):
        a, b = Vector((mid + s * 4.40, 0, 10.58)), Vector((mid + s * .01, 0, 14.88))
        up = Vector((s * .70, 0, .714))
        pts = [Vector((v.x, yy, v.z)) + w for v, w in ((a, up * 0), (b, up * 0), (b, -up * .16), (a, -up * .16)) for yy in (f - .66, y + half + .66)]
        m.part(pts, [(0, 1, 3, 2), (2, 3, 5, 4), (4, 5, 7, 6), (6, 7, 1, 0), (0, 2, 4, 6), (1, 7, 5, 3)], WOODS[1])
        tiles_round(m, (mid + s * .03, 14.90), (mid + s * 4.42, 10.60), f - .68, y + half + .68, 6, .47, ("roof:#ffffff", "roof:#f7ece6", "roof:#fff6ea", "roof:#eedcd4"), r)
        for yy in (f - .74, y + half + .69):
            low, high = Vector((mid + s * 4.42, yy + .025, 10.50)), Vector((mid + s * .02, yy + .025, 14.80))
            m.beam(low, high, .05, .30, WOODS[0], up)
        for q in (.12, .52, .90):
            v = b.lerp(a, q) - up * .30
            for y2, y3 in ((f - .60, f + .10), (y + half - .10, y + half + .60)):
                m.beam((v.x, y2, v.z), (v.x, y3, v.z), .24, .24, WOODS[2], up)
    for k in range(8):                                 # ridge tiles, one over the next
        q = (2 * half + 1.44) / 8
        yy = f - .72 + k * q
        pts = [Vector((mid + w * c, yy + d, 14.90 + h * e)) for d, w, h in ((0, .27, .27), (q + .06, .24, .23)) for c, e in ((-1, 0), (-.7, .72), (0, 1), (.7, .72), (1, 0))]
        m.part(pts, [(j, j + 1, j + 6, j + 5) for j in range(4)] + [(0, 5, 9, 4), (0, 4, 3, 2, 1), (5, 6, 7, 8, 9)], ("roof:#ffffff", "roof:#eedcd4")[k % 2], [(j, j + 5) for j in (1, 2, 3)])
    # An arched door with its ring of stones, and windows, as on the potter's house.
    dx, dr, dz = -16.0, .92, 1.85
    m.plate([(dx - dr, -.1), (dx + dr, -.1)] + [(dx + a, dz + b) for a, b in arch(dr, 0, 8)], .12, "#5b4336", Matrix.Translation((0, f + .10, 0)) @ FLAT)
    for i in range(5):
        a, b = dx - dr + .05 + (2 * dr - .1) * i / 5, dx - dr + .05 + (2 * dr - .1) * (i + 1) / 5
        z2 = lambda v: dz + math.sqrt(max(0, (dr - .05) ** 2 - (v - dx) ** 2))
        m.plate([(a + .006, -.05), (b - .006, -.05), (b - .006, z2(b - .006)), (a + .006, z2(a + .006))], .06, WOODS[i % 3], Matrix.Translation((0, f - .015, 0)) @ FLAT)
    for z in (.45, 1.70):
        m.box((dx - .80, f - .11, z), (dx + .35, f - .078, z + .11), IRON)
    for i in range(9):
        a, b = math.pi * i / 9 + .01, math.pi * (i + 1) / 9 - .01
        m.plate([(dx + q * math.cos(v), dz + q * math.sin(v)) for q, v in ((dr + .005, a), (dr + .40, a), (dr + .40, b), (dr + .005, b))], .20, ("#d99a72", "#cf8f69")[i % 2], Matrix.Translation((0, f + .10, 0)) @ FLAT)
    m.box((dx - 1.25, f - .75, -.6), (dx + 1.25, f + .1, .07), "#a59a8e")
    for x, z in ((-18.1, 3.22), (-13.9, 3.22), (-17.3, 7.9)):
        m.box((x - .458, f - .05, z), (x + .458, f + .1, z + 1.25), "#4d5155")
        m.beam((x, f - .07, z + .01), (x, f - .07, z + 1.24), .08, .06, WOODS[1], (0, 1, 0))
        m.beam((x - .45, f - .07, z + .66), (x + .45, f - .07, z + .66), .055, .08, WOODS[1])
        for s in (-1, 1):
            m.box((x + s * .51 - .05, f - .10, z), (x + s * .51 + .05, f + .1, z + 1.25), WOODS[0])
        m.box((x - .68, f - .20, z - .18), (x + .68, f + .1, z - .005), "#cdb698")
        m.box((x - .74, f - .14, z + 1.255), (x + .74, f + .1, z + 1.50), WOODS[2])
    # Twelve vessels of clay tiles (drum_clay) stand on this shelf. Their steam goes along the wall into the round engine case; its shaft is the pulley's.
    sx0, sx1, sy0, sy1, shelf = -27.6, -21.4, y - 2.1, y + 2.1, 3.1
    m.box((sx0 - .15, sy0 - .15, -8), (sx1 + .15, sy1 + .15, .0), "#a87452")
    for x in (sx0 + .16, (sx0 + sx1) / 2, sx1 - .16):
        for yy in (sy0 + .16, sy1 - .16):
            m.beam((x, yy, 0), (x, yy, shelf - .40), .30, .30, WOODS[1], (1, 0, 0))
    for yy in (sy0 + .16, sy1 - .16):
        m.box((sx0, yy - .16, shelf - .40), (sx1, yy + .16, shelf - .13), WOODS[0])
    for k in range(6):
        a = sx0 + (sx1 - sx0) * k / 6
        m.box((a + .012, sy0 - .08, shelf - .128), (a + (sx1 - sx0) / 6 - .012, sy1 + .08, shelf - .005), WOODS[k % 3])
    pipe = CLAY_2                                      # fired clay, in lengths, with a collar at each joint
    for x in (-26.5, -24.5, -22.5):
        for yy in (y - 1, y + 1):
            m.rod((x, yy, 2.12), (x, yy, shelf - .13), .11, 5, pipe)
            m.tube([(x, yy, shelf + 2.1), (x, yy, 5.85), (x, y, 5.85)], .11, 5, pipe, .25, 2)
    ex, ez, wall = TOWER_AT.x, TOWER_AT.y, y - half
    m.tube([(-26.7, y, 5.85), (-20.4, y, 5.85), (-20.4, wall - .55, 5.85), (ex - 1.9, wall - .55, 5.85), (ex - 1.9, wall - .55, ez), (ex - .9, wall - .55, ez)], .20, 8, pipe, .5, 3)
    for x in (-25.5, -23.5, -21.7):
        m.rod((x - .10, y, 5.85), (x + .10, y, 5.85), .27, 8, CLAY_3)
    for x in (-19.2, -17.4, -15.8):
        m.rod((x - .10, wall - .55, 5.85), (x + .10, wall - .55, 5.85), .27, 8, CLAY_3)
    m.rod((ex - 1.9, wall - .55, 6.75), (ex - 1.9, wall - .55, 6.95), .27, 8, CLAY_3)
    for x in (-18.6, -16.6):
        m.box((x - .09, wall - .55, 5.56), (x + .09, wall + .05, 5.70), IRON)
    # The engine case: a drum of timber, as a barrel is made, with two thin hoops and a cap of brass.
    case = turned((0, -1, 0), (ex, wall, ez))
    m.lathe([(0, .16), (1.0, .16), (1.08, .60), (1.0, 1.04), (.93, 1.04), (.93, .99), (0, .99)], 16, [WOODS[1], WOODS[0], WOODS[2], WOODS[1], WOODS[1], WOODS[0]], case)
    for z in (.30, .82):
        m.lathe([(1.0, z), (1.075, z), (1.075, z + .09), (1.0, z + .09)], 16, BRASS_LIGHT, case, ring=True)
    m.boards(.90, .04, WOODS, case @ Matrix.Translation((0, 0, .995)))
    m.lathe([(0, 1.03), (.30, 1.03), (.30, 1.20), (0, 1.20)], 10, BRASS_LIGHT, case)
    m.box((ex - .9, wall - 1.05, ez - 1.36), (ex + .7, wall, ez - 1.10), WOODS[0])
    for x in (ex - .7, ex + .5):
        m.beam((x, wall, ez - 2.5), (x, wall - .95, ez - 1.3), .20, .20, WOODS[1], (1, 0, 0))
    m.rod((ex, wall, ez), (ex, slot1 + .6, ez), .14, 8, IRON)
    # Used steam leaves over the roof.
    m.rod((-18.3, y + 1.8, 11.2), (-18.3, y + 1.8, 15.2), .28, 8, pipe)
    m.lathe([(0, 15.1), (.40, 15.1), (.40, 15.36), (.26, 15.36), (.26, 15.22), (0, 15.22)], 8, CLAY_3, Matrix.Translation((-18.3, y + 1.8, 0)))
    # The belt, and two posts with rollers that keep it from flapping.
    loop, high, low = belt_loop()
    strap(m, loop, .46, .07, BELT, y)
    at = lambda run, x: run[0][1] + (run[1][1] - run[0][1]) * (x - run[0][0]) / (run[1][0] - run[0][0])
    slope = (high[1][1] - high[0][1]) / (high[1][0] - high[0][0])
    for x in (-8.6, -4.2):
        tall = at(high, x) + .7
        for yy in (y - .55, y + .55):
            m.beam((x, yy, -8), (x, yy, tall), .24, .20, WOODS[1], (0, 1, 0))
        m.box((x - .2, y - .75, tall), (x + .2, y + .75, tall + .16), WOODS[0])
        for run in (high, low):                        # under each run, so that it lies on them
            z = at(run, x) - .17 * math.sqrt(1 + slope * slope) - (.07 if run is low else 0)
            m.rod((x, y - .62, z), (x, y + .62, z), .16, 10, WOODS[2])
    stand(m)
    return m


def stand(m):
    """Shaft, peg wheel and lantern wheel turn the pull round the corner, as millwrights did before cast teeth."""
    x = STAND_X
    for yy in (1.95, -1.75):
        for s in (-1, 1):
            m.beam((x + s * .95, yy, -1.2), (x + s * .10, yy, JACK_HIGH + .25), .22, .24, WOODS[1], (0, 1, 0))
        m.box((x - .30, yy - .16, JACK_HIGH - .22), (x + .30, yy + .16, JACK_HIGH + .30), WOODS[0])
    m.beam((x, -1.75, 1.42), (x, 1.95, 1.42), .24, .20, WOODS[0])
    m.beam((x - .62, -1.75, 1.30), (x + .62, -1.75, 1.30), .16, .16, WOODS[0])
    m.beam((x - .62, 1.95, 1.30), (x + .62, 1.95, 1.30), .16, .16, WOODS[0])
    m.lathe([(0, -4), (.50, -4), (.38, ROW - .30), (0, ROW - .30)], 8, "#a87452", Matrix.Translation((x, 0, 0)))
    m.rod((x, -1.95, JACK_HIGH), (x, 2.15, JACK_HIGH), .08, 8, IRON)


def far_belt_house():
    m = Model()
    y = -BACK
    m.box((-19.5, y - 3.5, -8), (-12.5, y + 3.5, 11), WALL)
    m.box((-19.58, y - 3.58, 5.0), (-12.42, y + 3.58, 5.24), "#cf8f69")
    m.plate([(-20.4, 10.6), (-11.6, 10.6), (-16, 15)], 8.4, ROOF, Matrix.Translation((0, y + 4.2, 0)) @ FLAT)
    m.box((-27.6, y - 2.1, 2.7), (-21.4, y + 2.1, 3.1), WOODS[0])
    m.box((-27.7, y - 2.2, -8), (-21.3, y + 2.2, 0), "#a87452")
    loop, high, low = belt_loop()
    for run in (high, low):
        m.beam((run[0][0], y, run[0][1]), (run[1][0], y, run[1][1]), .46, .10, BELT)
    for x in (-8.6, -4.2, STAND_X):
        m.beam((x, y, -4), (x, y, {-8.6: 9.3, -4.2: 7.4}.get(x, 3)), .3, 1.1, WOODS[1], (0, 1, 0))
    return m


def belt_pulley():
    m = Model()
    rim(m, 1.52, GREAT_R, -.32, .32, WOODS[0], 20)
    for y in (-.36, .30):
        rim(m, GREAT_R - .16, GREAT_R + .10, y, y + .06, WOODS[1], 20)
    spokes(m, 5, .2, 1.6, .28, 0, .30, WOODS[2])
    disc(m, .40, -.42, .42, BRASS_LIGHT, 12)
    return m


def belt_jack():
    """On one shaft: the pulley that the belt pulls, and the peg wheel. Origin: over the row's drive wheel."""
    m = Model()
    y = -BACK
    disc(m, JACK_R, y - .30, y + .30, WOODS[0], 16)
    for a in (y - .36, y + .30):
        disc(m, JACK_R + .09, a, a + .06, WOODS[1], 16)
    for i in range(3):                                 # painted boards show that it turns
        a = math.tau * i / 3
        m.beam((0, y - .37, 0), (math.cos(a) * .9, y - .37, math.sin(a) * .9), .16, .05, WOODS[2], (0, 1, 0))
    disc(m, PEG_R + .13, LANTERN_R + .20, LANTERN_R + .34, WOODS[1], 16)
    disc(m, .22, LANTERN_R + .10, LANTERN_R + .44, BRASS_LIGHT, 10)
    for i in range(PEGS):
        a = math.tau * i / PEGS + math.pi / PEGS - math.pi / 2
        m.rod((math.cos(a) * PEG_R, LANTERN_R + .24, math.sin(a) * PEG_R), (math.cos(a) * PEG_R, LANTERN_R - .06, math.sin(a) * PEG_R), .052, 6, BRASS_LIGHT)
    return m


def belt_drive():
    """Lies flat: the wheel that pulls the row's belt, with the lantern wheel on top of its shaft. Origin: middle of the belt."""
    m = Model()
    up = LAY
    m.lathe([(0, -.36), (1.5, -.36), (1.5, -.26), (1.4, -.26), (1.4, .26), (1.5, .26), (1.5, .32), (0, .32)], 24, [WOODS[1], WOODS[1], WOODS[0], WOODS[2], WOODS[0], WOODS[1], WOODS[1]], up)
    m.boards(1.46, .06, WOODS, up @ Matrix.Translation((0, 0, .33)))
    c = JACK_HIGH - PEG_R - ROW                        # where pegs and staves meet
    m.lathe([(0, .3), (.09, .3), (.09, c + .38), (0, c + .38)], 8, IRON, up)
    for z in (c - .33, c + .23):
        m.lathe([(0, z), (LANTERN_R + .09, z), (LANTERN_R + .09, z + .09), (0, z + .09)], 12, WOODS[1], up)
    for i in range(STAVES):
        a = math.tau * i / STAVES
        o = Vector((math.cos(a) * LANTERN_R, 0, math.sin(a) * LANTERN_R))
        m.rod(o + Vector((0, -(c - .28), 0)), o + Vector((0, -(c + .26), 0)), .045, 6, "#c9b48a")
    return m


def make_belt():
    BOXES["belt_house"] = [box(-19.6, -12.4, -4, 11, BACK - 3.6, BACK + 3.6), box(-19, -13, 11, 13, BACK - 4.1, BACK + 4.1), box(-17.5, -14.5, 13, 14.9, BACK - 4.1, BACK + 4.1), box(-27.6, -21.4, -2, 5.3, BACK - 2.1, BACK + 2.1),
                           box(.5, 2.7, 0, 3.1, -2.1, 1.9), box(-8.8, -8.4, -2, belt_top(-8.6), BACK - .7, BACK + .7), box(-4.4, -4.0, -2, belt_top(-4.2), BACK - .7, BACK + .7)]
    save("belt_house", belt_house(), far_belt_house(), SHRUG_WALLS())
    save("drum_clay", drum_clay(), far_drum_clay())
    save("belt_pulley", belt_pulley())
    save("belt_jack", belt_jack())
    save("belt_drive", belt_drive())


def belt_top(x):
    _, high, _ = belt_loop()
    return round(high[0][1] + (high[1][1] - high[0][1]) * (x - high[0][0]) / (high[1][0] - high[0][0]) + .8, 2)


def drum_clay():
    """The boiler of islands without copper: tiles of fired clay round a pot. Steam and water part in it, no fire. Size of `drum`."""
    m, n = Model(), 12
    rows = [(.0, .02), (.60, .02), (.69, .20), (.72, .56), (.72, .94), (.67, 1.28), (.52, 1.58), (.30, 1.80), (.17, 1.88), (.14, 2.20), (0, 2.20)]
    p = [Vector((q * math.cos(math.tau * i / n), q * math.sin(math.tau * i / n), z)) for q, z in rows[1:-1] for i in range(n)]
    f, c = [], []
    for k in range(len(rows) - 3):
        for i in range(n):
            e = (i + 1) % n
            f.append((k * n + i, k * n + e, (k + 1) * n + e, (k + 1) * n + i))
            c.append("#8f5a45" if k in (0, 7) else "#e3cdb0" if k == 6 else ("#c98763", "#b0694d", "#e0b08f", "#bd7a59")[(i * 3 + k * 2 + (i * k) // 3) % 4])
    last = (len(rows) - 3) * n
    f += [tuple(range(n))[::-1], tuple(last + i for i in range(n))]
    soft = [(6 * n + i, 7 * n + i) for i in range(n)] + [(7 * n + i, 8 * n + i) for i in range(n)]
    m.part(p, f, c + [CLAY_2, CLAY_2], soft)
    for z, q in ((.36, .70), (1.10, .70)):             # two iron hoops, against the steam
        m.lathe([(q - .02, z - .03), (q + .035, z - .03), (q + .035, z + .03), (q - .02, z + .03)], n, IRON, ring=True)
    m.box((-.20, -.76, .50), (.20, -.62, .92), "#7a5a47")      # the small door for scraping
    m.box((-.03, -.775, .66), (.03, -.755, .76), IRON)
    return m


def far_drum_clay():
    m = Model()
    m.lathe([(0, 0), (.68, .1), (.72, .9), (0, 2.2)], 6, CLAY)
    return m


# ---- the bell furnace of Ladle: granite, a wide hood in Shrug's tiles, no wood where sparks fly

GRANITE, GRANITE_2, GRANITE_3 = "#aba69c", "#9e9a92", "#b9b4a8"
SOOT = "#40352f"
MOUTH, MOUTH_SPRING = 2.4, 3.1                         # half the width of the mouth; where its round top begins
ROOT2 = math.sqrt(2)


def square(m, outline, colours, wide=1.0, deep=1.0):
    """A four-sided lathe with sharp corners. outline: (half the width, height)."""
    m.lathe([(x * ROOT2, z) for x, z in outline], 4, colours, Matrix.Diagonal((wide, deep, 1, 1)), about=45)
    p, f, c, _, quiet = m.parts[-1]
    m.parts[-1] = (p, f, c, set(), quiet)


def furnace():
    m, r = Model(), random.Random(41)
    w, d, top = 8.3, 7.0, 6.5
    front = [(-w, -9), (-w, top), (w, top), (w, -9), (MOUTH, -9)] + arch(MOUTH, MOUTH_SPRING, 10) + [(-MOUTH, -9)]
    m.plate(front, 2.4, GRANITE, Matrix.Translation((0, -d + 2.4, 0)) @ FLAT, soft_round=22)
    m.box((-w, -d + 2.41, -9), (w, d, top), GRANITE)
    m.box((-MOUTH - .2, -d + 2.3, -.5), (MOUTH + .2, -d + 2.40, MOUTH_SPRING + MOUTH + .1), SOOT)      # the black inside
    m.box((-MOUTH + .01, -d - .55, -1.5), (MOUTH - .01, -d + 2.3, .34), GRANITE_2)                    # the hearth
    n = 9
    for i in range(n):
        a, b = math.pi * i / n + .014, math.pi * (i + 1) / n - .014
        out = 3.55 if i != n // 2 else 3.95
        q = [(rr * math.cos(t), MOUTH_SPRING + rr * math.sin(t)) for rr, t in ((MOUTH - .06, a), (out, a), (out, b), (MOUTH - .06, b))]
        m.plate(q, .40, (GRANITE_3, GRANITE_2)[i % 2], Matrix.Translation((0, -d + .22, 0)) @ FLAT)
    for s in (-1, 1):
        for k in range(3):
            z = .02 + k * 1.02
            x0, x1 = MOUTH - .06, (3.7, 3.3, 3.7)[k]
            m.box((min(s * x0, s * x1), -d - .18, z), (max(s * x0, s * x1), -d + .22, z + .98), (GRANITE_2, GRANITE_3)[k % 2])
        for y in (-d, d):
            quoins(m, s * w, y, .1, top - .05, r, 1.35, (GRANITE_3, GRANITE_2, "#c1bbae"))
    for x, z, a in ((-5.1, 1.0, 1.2), (-4.9, 4.4, 1.0), (5.3, 2.6, 1.2), (4.7, 5.0, .9), (-5.5, 2.9, .8), (5.5, .9, .8)):
        m.box((x - a, -d - .06, z), (x + a * .9, -d + .1, z + .62), (GRANITE_2, GRANITE_3)[int(z * 10) % 2])
    for s in (-1, 1):
        for y, z, a in ((-3.6, 4.2, 1.2), (.6, 2.4, 1.4), (3.4, 4.9, 1.0), (3.0, .8, 1.2)):
            m.box((min(s * (w - .1), s * (w + .06)), y - a, z), (max(s * (w - .1), s * (w + .06)), y + a, z + .66), GRANITE_2)
    m.box((-w - .35, -d - .35, top + .01), (w + .35, d + .35, top + .48), GRANITE_3)
    # The oven's neck breathes into the hood. Between them one sees through.
    m.lathe([(0, top + .4), (3.3, top + .4), (2.1, top + 1.25), (2.1, 8.45), (1.55, 8.45), (1.55, 7.6), (0, 7.6)], 14, [GRANITE_2, GRANITE_2, GRANITE_3, GRANITE_3, SOOT, SOOT])
    for sx in (-1, 1):
        for sy in (-1, 1):
            square_at = Matrix.Translation((sx * 7.45, sy * 6.15, 0))
            m.box((-.58, -.58, top + .45), (.58, .58, 8.36), GRANITE, square_at)
            m.box((-.78, -.78, top + .44), (.78, .78, top + .86), GRANITE_2, square_at)
    for s in (-1, 1):
        m.box((-8.2, s * 6.15 - .55, 8.37), (8.2, s * 6.15 + .55, 9.02), GRANITE_2)
        m.box((s * 7.45 - .55, -5.58, 8.38), (s * 7.45 + .55, 5.58, 9.0), GRANITE_2)
    # The hood: tiles in six courses, soot inside.
    n, low, high, w0, w1 = 6, 9.1, 17.9, 9.0, 1.95
    row = [(0, 15.5), (8.5, 9.03), (w0, 8.88)]
    for k in range(n):
        t0, t1 = k / n, (k + 1) / n
        curve = lambda t: w0 + (w1 - w0) * t ** .88
        row += [(curve(t0) + (.0 if k == 0 else .16), low + (high - low) * t0 + (.0 if k == 0 else -.02)), (curve(t1), low + (high - low) * t1)]
    row += [(0, high)]
    c = [SOOT, GRANITE_2, "roof:#e2d3c6"] + [q for k in range(n) for q in (("roof:#ffffff", "roof:#eadfd6")[k % 2], "roof:#d9c7ba")]
    square(m, row, c[:len(row) - 1], 1, .86)
    for sx in (-1, 1):                                 # one long row of ridge tiles down each corner
        for sy in (-1, 1):
            at = [Vector((sx * x, sy * x * .86, z + .06)) for x, z in row[3:-1:2]] + [Vector((sx * w1, sy * w1 * .86, high))]
            for a, b in zip(at, at[1:]):
                m.beam(a, b + (b - a) * .04, .46, .34, "roof:#cdb8aa")
    # The flue.
    square(m, [(0, 17.5), (2.05, 17.5), (1.72, 26.5), (2.15, 26.5), (2.15, 27.25), (1.85, 27.95), (1.25, 27.95), (1.25, 26.9), (0, 26.9)],
           [GRANITE, GRANITE, GRANITE_2, GRANITE_3, GRANITE_3, GRANITE_2, SOOT, SOOT])
    for z, x in ((18.0, 2.14), (21.1, 2.02), (24.0, 1.91)):
        square(m, [(0, z), (x, z), (x - .01, z + .42), (0, z + .42)], IRON)
    for k in range(9):                                 # single stones, lying flush but for a thumb's width
        z = 18.7 + k * .86
        if any(abs(z + .2 - b) < .62 for b in (18.2, 21.3, 24.2)):
            continue
        s, x = (-1, 1)[k % 2], 2.05 - (z + .5 - 17.5) * .0367
        m.box((-.2 + s * .75 - .72, -x - .05, z), (-.2 + s * .75 + .72, -x + .3, z + .5), GRANITE_2)
        m.box((-.75 * s - .6, x - .3, z), (-.75 * s + .6, x + .05, z + .5), GRANITE_3)
        m.box((x - .3, s * .7 - .65, z), (x + .05, s * .7 + .65, z + .5), GRANITE_3)
        m.box((-x - .05, -s * .7 - .65, z), (-x + .3, -s * .7 + .65, z + .5), GRANITE_2)
    # Where the air comes in, from the bellows.
    m.lathe([(0, 0), (.86, 0), (.86, .26), (0, .26)], 14, BRASS_LIGHT, turned((-1, 0, 0), (-w, LUNG_Y, AIR_Z)))
    # Tools a founder needs, all iron: a long ladle and a poker, on two hooks.
    for x in (4.3, 6.6):
        m.box((x - .06, -d - .5, 3.62), (x + .06, -d + .1, 3.74), IRON)
    m.rod((3.7, -d - .36, 3.80), (7.4, -d - .36, 3.80), .055, 6, IRON)
    m.lathe([(0, -.32), (.24, -.26), (.34, .04), (.27, .04), (.0, -.1)], 10, IRON, Matrix.Translation((7.62, -d - .36, 3.78)))
    return m


def far_furnace():
    m = Model()
    m.box((-8.3, -7, -9), (8.3, 7, 6.9), GRANITE)
    m.box((-MOUTH, -7.06, 0), (MOUTH, -6.8, 5.2), SOOT)
    m.rod((0, 0, 6.8), (0, 0, 9), 2.1, 6, GRANITE_2)
    for x in (-7.45, 7.45):
        for y in (-6.15, 6.15):
            m.box((x - .58, y - .58, 6.8), (x + .58, y + .58, 9), GRANITE)
    square(m, [(0, 8.9), (9.0, 8.9), (4.6, 14.2), (1.95, 17.9), (0, 17.9)], ROOF, 1, .86)
    square(m, [(0, 17.5), (2.05, 17.5), (1.72, 26.5), (2.15, 26.5), (2.15, 27.9), (0, 27.9)], GRANITE)
    return m


def furnace_fire():
    """Lies in the mouth. A piece of its own, so that it can go out. Orange and straw, never red."""
    m, r = Model(), random.Random(6)
    y0 = -7.0
    for i in range(15):                                # coals, some of them glowing
        x = -1.9 + (i % 5) * .95 + r.uniform(-.12, .12)
        y = y0 + .55 + (i // 5) * .62
        stone(m, (x, y, .52 + (i // 5) * .16), (.95, .72, .50), r.uniform(0, 90), ("#4a3d36", "lamp:#e8a24e", "#5b483d")[(i * 2 + i // 5) % 3], r)
    def tongue(x, y, high, wide, lean, colour):
        half = [(0, .0), (.42, .10), (.50, .30), (.30, .58), (.12, .80), (0, 1)]
        right = [(x + a * wide + lean * b * b, .5 + b * high) for a, b in half]
        left = [(x - a * wide * .9 + lean * b * b, .5 + b * high * .97) for a, b in half[-2:0:-1]]
        m.plate(right + left, .10, colour, Matrix.Translation((0, y, 0)) @ FLAT)
    for x, high, wide, lean in ((-1.35, 2.5, 1.35, .25), (-.2, 3.9, 1.8, -.30), (1.15, 3.0, 1.5, .22)):
        tongue(x, y0 + 1.75, high, wide, lean, "lamp:#e9a04a")
        tongue(x + .04, y0 + 1.60, high * .62, wide * .62, lean * .4, "lamp:#f3d08a")
    for x, high, wide, lean in ((-1.85, 1.5, .8, -.15), (.55, 1.9, 1.0, .2), (1.8, 1.6, .8, .12)):
        tongue(x, y0 + 1.40, high, wide, lean, "lamp:#efb55f")
    return m


GLOW = ("lamp:#c98f60", "lamp:#dba066", "lamp:#ecb876")   # far from the fire, nearer, in the mouth


def furnace_glow():
    """The fire's light on the stones: thin shells a finger before them, flat like all light in this game, no ink of its own.
    A piece of its own, so that it can fade with the fire. Origin as furnace."""
    m, d, dice = Model(), 7.0, random.Random(12)
    r0, s0, n = MOUTH - .06, MOUTH_SPRING, 14
    way = lambda q: [(q, .36)] + [(q * math.cos(math.pi * i / n), s0 + q * math.sin(math.pi * i / n)) for i in range(n + 1)] + [(-q, .36)]
    for y0, y1, back, colour in ((-7.20, -6.30, r0 - .012, GLOW[1]), (-6.295, -4.73, r0 - .012, GLOW[2])):
        m.plate(way(back) + way(back - .02)[::-1], y1 - y0, colour, Matrix.Translation((0, y1, 0)) @ FLAT, quiet=True)
    m.box((-MOUTH + .10, -d - .52, .342), (MOUTH - .10, -d + 2.2, .36), GLOW[1], quiet=True)          # the hearth
    m.box((-MOUTH + .25, -d - .575, -.18), (MOUTH - .25, -d - .552, .335), GLOW[0], quiet=True)
    # On the front only each stone's inner edge is lit, one more, one less. The seams between the stones stay dark.
    face, nine = -d - .182, 9
    for i in range(nine):
        a, b = math.pi * i / nine + .03, math.pi * (i + 1) / nine - .03
        for k, (deep, colour) in enumerate(((dice.uniform(.50, .74), GLOW[0]), (dice.uniform(.20, .32), GLOW[1]))):
            cut = [r0 + deep * dice.uniform(.8, 1.1) for _ in range(3)]
            mid = (a + b) / 2
            q = [((r0 + .01) * math.cos(t), s0 + (r0 + .01) * math.sin(t)) for t in (a, mid, b)] + [(c * math.cos(t), s0 + c * math.sin(t)) for c, t in zip(cut, (b, mid, a))]
            y = face - .012 * k
            m.plate(q, .010, colour, Matrix.Translation((0, y, 0)) @ FLAT, quiet=True)
    for s in (-1, 1):
        for j in range(3):
            z = .02 + j * 1.02
            for k, (deep, colour) in enumerate(((dice.uniform(.50, .74), GLOW[0]), (dice.uniform(.20, .32), GLOW[1]))):
                q = [(s * (r0 + .01), z + .05), (s * (r0 + deep * dice.uniform(.85, 1.1)), z + .05), (s * (r0 + deep), z + .93), (s * (r0 + .01), z + .93)]
                m.plate(q if s > 0 else q[::-1], .010, colour, Matrix.Translation((0, face - .012 * k, 0)) @ FLAT, quiet=True)
    return m


def far_furnace_glow():
    m = Model()
    way = lambda q: [(q, .36)] + [(q * math.cos(math.pi * i / 6), MOUTH_SPRING + q * math.sin(math.pi * i / 6)) for i in range(7)] + [(-q, .36)]
    m.plate(way(MOUTH + .35) + way(MOUTH - .1)[::-1], .04, GLOW[1], Matrix.Translation((0, -7.2, 0)) @ FLAT, quiet=True)
    m.box((-2.2, -7.58, -.18), (2.2, -7.56, .36), GLOW[1], quiet=True)
    return m


def far_furnace_fire():
    m = Model()
    m.plate([(-2.0, .4), (2.0, .4), (1.7, 2.6), (.2, 4.2), (-1.6, 2.8)], .4, "lamp:#efb55f", Matrix.Translation((0, -5.2, 0)) @ FLAT)
    return m


# The bellows: two lungs that breathe in turn, under one beam. The height of a lung is 1 + b sin(t), the beam's angle a sin(t),
# so rope off a round head of radius ARM follows the lung exactly when a = LUNG * b / ARM.
LUNG_Y, AIR_Z = -1.2, .5
ARM, LUNG, BREATH, BEAM_Z = 4.2, 4.5, .33, 11.0
SWING = LUNG * BREATH / ARM / math.tau                 # .0563 turns to each side
LEATHER, LEATHER_2 = "#93613f", "#754a31"


def bellows():
    m, r = Model(), random.Random(43)
    m.box((-8, -4.5, -8), (8, 4.5, .72), GRANITE)
    m.box((-8.2, -4.7, .73), (8.2, 4.7, 1.0), GRANITE_3)
    for x in (-8, 8):
        for y in (-4.5, 4.5):
            m.box((min(x, x - (1.3 if x > 0 else -1.3)) - (.06 if x < 0 else 0), y - (.06 if y < 0 else .9), .02), (max(x, x - (1.3 if x > 0 else -1.3)) + (.06 if x > 0 else 0), y + (.06 if y > 0 else .9), .70), GRANITE_2)
    # The air goes through the plinth and this pipe into the oven.
    m.tube([(7.9, LUNG_Y, AIR_Z), (9.78, LUNG_Y, AIR_Z)], .62, 12, COPPER)      # the copper throat, the only copper left here
    for x0, x1, a0, a1, c in ((8.42, 8.98, 100, 175, "#a27253"), (8.62, 9.22, 20, 80, "#9a7a5e"), (8.36, 8.70, -70, -10, "#a27253")):   # patched, patch over patch
        ends = [(LUNG_Y + rr * math.cos(math.radians(a)), AIR_Z + rr * math.sin(math.radians(a))) for rr in (.655, .59) for a in ([a0 + (a1 - a0) * k / 3 for k in range(4)] if rr > .6 else [a1 - (a1 - a0) * k / 3 for k in range(4)])]
        m.plate(ends, x1 - x0, c, Matrix(((0, 0, 1, x0), (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1))), soft_round=30)
        for x in (x0 + .08, x1 - .08):
            for a in (a0 + 10, a1 - 10):
                q = Vector((0, math.cos(math.radians(a)), math.sin(math.radians(a))))
                m.rod(Vector((x, LUNG_Y, AIR_Z)) + q * .60, Vector((x, LUNG_Y, AIR_Z)) + q * .685, .032, 5, BRASS_LIGHT)
    for x in (8.05, 9.40):
        m.lathe([(0, 0), (.80, 0), (.80, .2), (0, .2)], 12, BRASS_LIGHT, turned((1, 0, 0), (x, LUNG_Y, AIR_Z)))
    # Two granite pillars, and between them the beam's shaft.
    for y in (LUNG_Y - 1.05, LUNG_Y + 1.05):
        m.lathe([(0, .95), (.72 * ROOT2, .95), (.46 * ROOT2, 11.75), (0, 11.75)], 4, GRANITE, Matrix.Translation((0, y, 0)), about=45)
        p, f, c, _, q = m.parts[-1]
        m.parts[-1] = (p, f, c, set(), q)
        for z in (3.4, 6.2, 9.0):
            x = .72 - .26 * (z - .95) / 10.8
            m.box((-x - .05, y - x - .05, z), (x + .05, y + x + .05, z + .20), GRANITE_2)
    m.box((-.62, LUNG_Y - 1.62, 11.76), (.62, LUNG_Y + 1.62, 12.08), IRON)
    m.rod((0, LUNG_Y - 1.75, BEAM_Z), (0, LUNG_Y + 1.62, BEAM_Z), .20, 10, IRON)
    m.lathe([(0, 0), (.42, 0), (.42, .16), (0, .16)], 10, BRASS_LIGHT, turned((0, 1, 0), (0, LUNG_Y + 1.5, BEAM_Z)))
    # The ropes hang from the round heads. Each goes on inside its lung, so the lung may rise past its end.
    for s in (-1, 1):
        m.rod((s * ARM, LUNG_Y, 3.85), (s * ARM, LUNG_Y, BEAM_Z + .02), .10, 6, ROPE)
    # Three drums stand at the back. Their steam goes over the top into the round engine case at the front.
    pipe = CLAY_2                                      # fired in Shrug: metal is too scarce for pipes
    y = DRUMS_Y
    for x in (-2.3, 0, 2.3):
        m.tube([(x, y, 3.1), (x, y, 4.3)], .11, 6, pipe)
        m.rod((x, y, 3.80), (x, y, 3.98), .17, 8, CLAY_3)
    m.tube([(-2.55, y, 4.3), (2.55, y, 4.3)], .20, 8, pipe)
    m.tube([(0, y, 4.3), (0, y, 12.75), (0, LUNG_Y - 2.35, 12.75), (0, LUNG_Y - 2.35, 11.6)], .20, 8, pipe, .55, 3)
    for z in (6.6, 9.6):
        m.box((-.10, LUNG_Y + 1.4, z), (.10, y - .1, z + .16), IRON)
        m.rod((0, y, z - .04), (0, y, z + .20), .28, 8, IRON)
    m.lathe([(0, 0), (1.05, 0), (1.18, .14), (1.18, .82), (1.02, .98), (0, .98)], 18, ["#5f5b59", "#5f5b59", "#6a6562", "#787370", "#5f5b59"], turned((0, -1, 0), (0, LUNG_Y - 1.86, BEAM_Z)))
    m.lathe([(0, .9), (.52, .9), (.52, 1.04), (.36, 1.20), (0, 1.26)], 12, BRASS_LIGHT, turned((0, -1, 0), (0, LUNG_Y - 1.86, BEAM_Z)))
    for i in range(8):
        a = math.tau * (i + .5) / 8
        q = Vector((.84 * math.cos(a), LUNG_Y - 1.86, BEAM_Z + .84 * math.sin(a)))
        m.rod(q - Vector((0, .9, 0)), q - Vector((0, 1.06, 0)), .075, 6, IRON)
    m.box((-1.0, LUNG_Y - 2.9, BEAM_Z - 1.42), (1.0, LUNG_Y - 1.5, BEAM_Z - 1.16), IRON)
    for s in (-1, 1):
        m.beam((s * .42, LUNG_Y - 1.5, BEAM_Z - 2.7), (s * .72, LUNG_Y - 2.75, BEAM_Z - 1.40), .16, .16, IRON, (1, 0, 0))
    return m


DRUMS_Y = 3.35


def far_bellows():
    m = Model()
    m.box((-8.2, -4.7, -8), (8.2, 4.7, 1.0), GRANITE)
    for y in (LUNG_Y - 1.05, LUNG_Y + 1.05):
        m.beam((0, y, .9), (0, y, 12), 1.1, 1.1, GRANITE, (0, 1, 0))
    for s in (-1, 1):
        m.rod((s * ARM, LUNG_Y, 3.85), (s * ARM, LUNG_Y, BEAM_Z), .12, 4, ROPE)
    m.rod((0, LUNG_Y - 2.8, BEAM_Z), (0, LUNG_Y - 1.5, BEAM_Z), 1.15, 8, "#6a6562")
    m.beam((0, DRUMS_Y, 4), (0, DRUMS_Y, 12.7), .4, .4, CLAY_2, (0, 1, 0))
    m.beam((0, DRUMS_Y, 12.7), (0, LUNG_Y - 2.4, 12.7), .4, .4, CLAY_2)
    m.rod((7.9, LUNG_Y, AIR_Z), (9.7, LUNG_Y, AIR_Z), .62, 6, COPPER)
    return m


def bellows_lung():
    """Its origin is the middle of its foot. The game stretches it upwards: folds open and close."""
    m, r = Model(), random.Random(3)
    out, inn, folds = 3.3, 2.72, 6
    low, high = .22, LUNG - .30
    row, c = [(0, 0), (out, 0), (out, low)], [WOODS[1], WOODS[1], LEATHER_2]
    step = (high - low) / folds
    for k in range(folds):
        z = low + k * step
        row += [(inn, z + step * .06), (out - .05, z + step * .52)] if k == 0 else [(inn, z), (out - .05, z + step * .5)]
        c += [LEATHER, LEATHER_2]
    row += [(inn, high), (out, high), (out, LUNG), (0, LUNG)]
    c = [WOODS[1], WOODS[1]] + [LEATHER_2] + [LEATHER, LEATHER_2] * folds + [LEATHER_2, WOODS[0], WOODS[0]]
    m.lathe(row, 8, c[:len(row) - 1], about=22.5)
    p, f, col, _, q = m.parts[-1]
    m.parts[-1] = (p, f, col, set(), q)
    # The lid: three bars, the rope's shackle, and stones that press the air out.
    for x in (-1.5, 1.5):
        m.box((x - .22, -2.5, LUNG + .005), (x + .22, 2.5, LUNG + .22), WOODS[2])
    m.box((-2.4, -.20, LUNG + .006), (2.4, .20, LUNG + .16), IRON)
    m.lathe([(0, LUNG + .1), (.34, LUNG + .1), (.22, LUNG + .52), (0, LUNG + .52)], 8, BRASS_LIGHT)
    for x, y in ((-.75, 1.45), (.75, 1.45), (-.75, -1.45), (.75, -1.45)):
        stone(m, (x, y, LUNG + .27), (1.05, 1.25, .56), r.uniform(-12, 12), (GRANITE_2, GRANITE_3)[int(x > 0)], r)
    return m


def far_lung():
    m = Model()
    m.lathe([(0, 0), (3.3, 0), (3.0, .3), (3.0, 4.2), (3.3, 4.2), (3.3, 4.5), (0, 4.5)], 8, [WOODS[1], WOODS[1], LEATHER, WOODS[0], WOODS[0], WOODS[0]], about=22.5)
    return m


def bellows_beam():
    """Turns round its own Z. Cheeks on both sides of each round head hide where the rope leaves it."""
    m = Model()
    a = SWING * math.tau + .16
    for y in (-.34, .16):                              # two iron plates side by side
        top = [(-3.6, .52), (-.7, .95), (.7, .95), (3.6, .52)]
        m.plate(top + [(x, -z) for x, z in reversed(top)], .18, "#6a6562", Matrix.Translation((0, y + .18, 0)) @ FLAT, [circle(.42, 12, (x, 0)) for x in (-1.75, 1.75)])
    disc(m, .62, -.52, .52, BRASS_LIGHT, 14)
    for s in (-1, 1):
        turn = [(-a + 2 * a * k / 8) + (0 if s > 0 else math.pi) for k in range(9)]
        for y, thick, rr in ((-.13, .26, ARM - .10), (-.30, .16, ARM + .14), (.14, .16, ARM + .14)):
            q = [(rr * math.cos(t), rr * math.sin(t)) for t in turn] + [(3.25 * math.cos(t), 3.25 * math.sin(t)) for t in (turn[-1], turn[0])]
            m.plate(q, thick, BRASS_LIGHT if thick < .2 else WOODS[1], Matrix.Translation((0, y + thick, 0)) @ FLAT, soft_round=20)
        for k in (1, 4, 7):
            q = Vector((3.72 * math.cos(turn[k]), 0, 3.72 * math.sin(turn[k])))
            m.rod(q - Vector((0, .40, 0)), q + Vector((0, .40, 0)), .09, 6, IRON)
        m.tube([(ARM * math.cos(t), 0, ARM * math.sin(t)) for t in turn], .10, 6, ROPE)
    return m


def far_beam():
    m = Model()
    m.plate([(-4.3, .5), (0, .95), (4.3, .5), (4.3, -.5), (0, -.95), (-4.3, -.5)], .7, "#6a6562", Matrix.Translation((0, .35, 0)) @ FLAT)
    return m


def make_furnace():
    BOXES["furnace"] = [box(-8.4, 8.4, -4, 6.9, -7.1, 7.1), box(-2.6, 2.6, 6.9, 9, -2.6, 2.6)] + [box(x - .7, x + .7, 6.9, 9, z - .7, z + .7) for x in (-7.45, 7.45) for z in (-6.15, 6.15)]
    for k in range(4):                                 # the hood in four steps, between its outer and inner edge
        z0, z1 = 8.9 + 2.25 * k, 8.9 + 2.25 * (k + 1)
        x = 9.0 - 7.05 * ((k + .4) / 4) ** .88
        BOXES["furnace"].append(box(-x, x, z0, z1, -x * .86, x * .86))
    BOXES["furnace"].append(box(-2, 2, 17.9, 28, -2, 2))
    BOXES["bellows"] = [box(-8.2, 8.2, -4, 1, -4.7, 4.7), box(-.75, .75, 1, 12.1, .1, 2.9), box(-7.4, 7.4, 1, 5.5, -1.8, 4.2), box(-4.3, 4.3, 9.4, 12.6, .75, 1.65), box(-3.1, 3.1, 1, 4.5, -4.1, -2.6), box(-1.2, 1.2, 9.6, 12.2, 2.9, 4.1)]
    save("furnace", furnace(), far_furnace())
    save("furnace_glow", furnace_glow(), far_furnace_glow())
    save("furnace_fire", furnace_fire(), far_furnace_fire())
    save("bellows", bellows(), far_bellows())
    save("bellows_lung", bellows_lung(), far_lung())
    save("bellows_beam", bellows_beam(), far_beam())


# ---- the Tally of Halfloaf: kites out above, kites home below

BRASS_DARK, STEEL, STEEL_2 = "#b99a58", "#6f6b69", "#7d7875"    # copper stays on Doorstep
COLUMNS, ROWS = (-3.3, 0, 3.3), (9.2, 3.9)             # middles of the six windows
WIN_W, WIN_H, THICK = 2.75, 3.6, .8                    # THICK: half of the wall's depth
TEETH, DRIVE_TEETH, TALLY_M = 22, 10, .105
WHEEL_Z = -2.86                                        # the toothed wheel, below the middle of its number
_d = TALLY_M * (TEETH + DRIVE_TEETH) / 2
DRIVE_AT = Vector((COLUMNS[2] + _d * math.cos(math.radians(-42)), _d * math.sin(math.radians(-42)), 0))
# The carry, from right to left. A number makes half a turn for one kite. On its wheel stand two pegs; at every half turn one of
# them pushes the slotted wheel on by one of its ten slots. That wheel has a single peg: at every tenth kite it pushes the small
# brass cross a quarter round, and the gear on the cross turns the next number by half a turn.
SLOTS, SLOT_R, SLOT_AT, PEG_THICK = 10, .98, 1.20, .05  # the slotted wheel's radius, its distance from the number's axle
_t = math.pi / SLOTS
PEG_ON = math.atan2(SLOT_R * math.sin(_t), SLOT_AT - SLOT_R * math.cos(_t))   # the half angle over which a peg pushes
PEG_AT = SLOT_R * math.sin(_t) / math.sin(PEG_ON)
ONE_AT = .86                                           # where the slotted wheel's single peg stands
CROSS_R = ONE_AT * math.sin(_t) / math.sin(math.pi / 4)
CROSS_AT = ONE_AT * math.cos(_t) + CROSS_R * math.cos(math.pi / 4)
CARRY_M, CARRY_T, NEXT_T = .10, 16, 8                  # the cross's gear and the one on each number
_g = CARRY_M * (CARRY_T + NEXT_T) / 2
_x = (COLUMNS[1] - COLUMNS[0] - CROSS_AT) / 2
assert abs(_g - SLOT_AT) < 1e-6
CARRY_Y = -math.sqrt(SLOT_AT ** 2 - _x ** 2)            # both stand this far before the numbers' axles
SLOT_X, CROSS_X = -_x, _x                              # from the number before, and from the number after
FLOORS = (.17, .38, .59)                               # over the middle of the number's wheel: slotted wheel, cross, gear
FLAT_T = .16
PIT = (-3.12, -2.0)                                    # the open slot below each row, from its middle
DW, DH, DS = 1.55, 2.6, .42                            # a numeral: width, height, stroke


def ribbon(path, wide):
    """A stroke of even width along a path, as one outline with sharp corners."""
    q = [Vector(p) for p in path]
    left, right = [], []
    for i, p in enumerate(q):
        a = (p - q[i - 1]).normalized() if i else (q[1] - p).normalized()
        b = (q[i + 1] - p).normalized() if i < len(q) - 1 else a
        n = Vector((-a.y, a.x)) + Vector((-b.y, b.x))
        n = n / max(n.dot(Vector((-a.y, a.x))), .3)
        left.append(tuple(p + n * wide / 2))
        right.append(tuple(p - n * wide / 2))
    return right + left[::-1]


def cut(x0, z0, x1, z1, c):
    return [(x0 + c, z0), (x1 - c, z0), (x1, z0 + c), (x1, z1 - c), (x1 - c, z1), (x0 + c, z1), (x0, z1 - c), (x0, z0 + c)]


def numeral(n):
    """Outline and holes, in a field DW wide and DH high."""
    w, h, s, c, mid = DW, DH, DS, .36, DH / 2
    six = [(c, 0), (w - c, 0), (w, c), (w, 1.6 - c), (w - c, 1.6), (s, 1.6), (s, h - s - .2), (s + .2, h - s), (w - .12, h - s), (w - .12, h), (c, h), (0, h - c), (0, c)]
    hole6 = cut(s, s, w - s, 1.6 - s, .14)
    flip = lambda q: [(w - x, h - z) for x, z in q]
    return {
        0: (cut(0, 0, w, h, c), [cut(s, s, w - s, h - s, .18)]),
        1: ([(.28, 0), (1.34, 0), (1.34, .38), (1.02, .38), (1.02, h), (.64, h), (.18, h - .46), (.18, h - .94), (.60, h - .60), (.60, .38), (.28, .38)], []),
        2: (ribbon([(s / 2, 1.78), (s / 2, h - .52), (.52, h - s / 2), (w - .52, h - s / 2), (w - s / 2, h - .52), (w - s / 2, 1.50), (s / 2 + .04, .56), (s / 2 + .04, s / 2), (w, s / 2)], s), []),
        3: (ribbon([(0, h - s / 2), (w - .52, h - s / 2), (w - s / 2, h - .52), (w - s / 2, mid + .36), (w - .66, mid), (w - s / 2, mid - .36), (w - s / 2, .52), (w - .52, s / 2), (0, s / 2)], s), []),
        4: ([(.90, 0), (1.30, 0), (1.30, .59), (w, .59), (w, 1.0), (1.32, 1.0), (1.32, h), (.86, h), (0, 1.06), (0, .60), (.90, .60)], [[(.45, 1.02), (.885, 1.02), (.885, 1.90)]]),
        5: (ribbon([(w - .08, h - s / 2), (s / 2, h - s / 2), (s / 2, 1.42), (w - .52, 1.42), (w - s / 2, 1.11), (w - s / 2, .52), (w - .52, s / 2), (0, s / 2)], s), []),
        6: (six, [hole6]),
        7: (ribbon([(0, h - s / 2), (w - s / 2, h - s / 2), (w - s / 2, h - .66), (.58, 0)], s), []),
        8: ([(c, 0), (w - c, 0), (w, c), (w, mid - .18), (w - .14, mid), (w, mid + .18), (w, h - c), (w - c, h), (c, h), (0, h - c), (0, mid + .18), (.14, mid), (0, mid - .18), (0, c)],
            [cut(s, s * .94, w - s, mid - s * .44, .12), cut(s, mid + s * .44, w - s, h - s * .94, .12)]),
        9: (flip(six), [flip(hole6)]),
    }[n]


def tally_number(n):
    """One number on its spindle, the same on both sides, with its toothed wheel. Origin: the middle of the board.
    It stands upright and turns round the game's Y: half a turn for one kite. Change the digit when it stands edge-on."""
    m = Model()
    w, h = 2.44, 3.36
    m.box((-w / 2, -.09, -h / 2), (w / 2, .09, h / 2), CREAM)
    for s in (-1, 1):
        m.box((min(s * w / 2, s * (w / 2 - .13)) + (.0 if s > 0 else -.02), -.15, -h / 2 - .02), (max(s * w / 2, s * (w / 2 - .13)) + (.02 if s > 0 else 0), .15, h / 2 + .02), BRASS_LIGHT)
        m.box((-w / 2 + .14, -.14, s * h / 2 - (.12 if s > 0 else 0)), (w / 2 - .14, .14, s * h / 2 + (.12 if s < 0 else 0)), BRASS_LIGHT)
    outline, holes = numeral(n)
    move = lambda q: [(x - DW / 2, z - DH / 2) for x, z in q]
    for turn in (0, 180):
        m.plate(move(outline), .13, INKY, Matrix.Rotation(math.radians(turn), 4, "Z") @ Matrix.Translation((0, -.05, 0)) @ FLAT, [move(q) for q in holes])
    m.rod((0, 0, h / 2 - .02), (0, 0, WIN_H / 2 + .10), .09, 8, IRON)
    m.rod((0, 0, PIT[0] + .10), (0, 0, -h / 2 + .02), .09, 8, IRON)
    m.plate(gear(TEETH, TALLY_M), .24, BRASS_LIGHT, Matrix.Translation((0, 0, WHEEL_Z - .12)))
    m.lathe([(0, WHEEL_Z - .2), (.17, WHEEL_Z - .2), (.17, WHEEL_Z + .16), (0, WHEEL_Z + .16)], 10, BRASS_DARK)
    way = math.atan2(CARRY_Y, SLOT_X)                  # towards the slotted wheel; at rest the pegs stand across that line
    for s in (-1, 1):
        q = Vector((math.cos(way + s * math.pi / 2), math.sin(way + s * math.pi / 2), 0)) * PEG_AT
        m.rod(q + UP3(WHEEL_Z + .05), q + UP3(WHEEL_Z + FLOORS[0] + FLAT_T + .025), PEG_THICK, 8, CREAM)
    way = math.degrees(math.atan2(CARRY_Y, CROSS_X))   # towards the gear that turns it: a tooth looks there
    m.plate(gear(NEXT_T, CARRY_M, way), FLAT_T, BRASS_DARK, Matrix.Translation((0, 0, WHEEL_Z + FLOORS[2])))
    return m


def slotted(r, slots, about, bottom, wide):
    """A round plate with open slots. about: the direction of the first one."""
    out = []
    for i in range(slots):
        a = about + math.tau * i / slots
        o, u = Vector((math.cos(a), math.sin(a))), Vector((-math.sin(a), math.cos(a)))
        lip = math.sqrt(r * r - wide * wide)
        out += [tuple(o * q + u * s * wide) for q, s in ((lip, -1), (bottom, -1), (bottom, 1), (lip, 1))]
        for k in (1, 2):
            b = a + math.asin(wide / r) + (math.tau / slots - 2 * math.asin(wide / r)) * k / 3
            out.append((r * math.cos(b), r * math.sin(b)))
    return out


def tally_carry():
    """The slotted wheel with its one peg. Origin: on its axle, in the height of the numbers' middles. Turns round the game's Y."""
    m = Model()
    z = WHEEL_Z + FLOORS[0]
    m.plate(slotted(SLOT_R, SLOTS, math.atan2(-CARRY_Y, -SLOT_X), SLOT_AT - PEG_AT - PEG_THICK - .012, PEG_THICK + .012), FLAT_T, BRASS_LIGHT, Matrix.Translation((0, 0, z)), [circle(.17, 10, (.50 * math.cos(math.tau * (i + .5) / 5), .50 * math.sin(math.tau * (i + .5) / 5))) for i in range(5)])
    m.rod((0, 0, z - .015), (0, 0, PIT[1] + .06), .07, 8, IRON)
    m.lathe([(0, z + FLAT_T - .01), (.17, z + FLAT_T - .01), (.14, z + FLAT_T + .10), (0, z + FLAT_T + .10)], 10, BRASS_DARK)
    m.rod((-ONE_AT, 0, z + .03), (-ONE_AT, 0, WHEEL_Z + FLOORS[1] + FLAT_T + .025), PEG_THICK, 8, CREAM)
    return m


def tally_cross():
    """The small cross with the gear that turns the next number. Origin as tally_carry."""
    m = Model()
    m.plate(slotted(CROSS_R, 4, math.pi / 4, CROSS_AT - ONE_AT - PEG_THICK - .012, PEG_THICK + .012), FLAT_T, BRASS_LIGHT, Matrix.Translation((0, 0, WHEEL_Z + FLOORS[1])))
    way = math.degrees(math.atan2(-CARRY_Y, -CROSS_X)) # towards the number: a gap looks there
    m.plate(gear(CARRY_T, CARRY_M, way + 180 / CARRY_T), FLAT_T, BRASS_LIGHT, Matrix.Translation((0, 0, WHEEL_Z + FLOORS[2])), [circle(.14, 8, (.42 * math.cos(math.tau * i / 5), .42 * math.sin(math.tau * i / 5))) for i in range(5)])
    m.rod((0, 0, WHEEL_Z + FLOORS[1] - .015), (0, 0, PIT[1] + .06), .07, 8, IRON)
    return m


def carried(count):
    """Turns (in radians, round the game's Y) of the three numbers from right to left, the two slotted wheels and the two crosses,
    after `count` kites; whole numbers are at rest. The story code uses the same sums: kitewake/props/tally_works.gd."""
    numbers, wheels, crosses = [count * math.pi], [], []
    way = 1
    for _ in range(2):
        turn = numbers[-1] * way                       # how far that number has gone, always counted upwards
        steps = math.floor(turn / math.pi + 1e-9)
        b = turn - steps * math.pi - math.pi / 2
        b = max(-PEG_ON, min(PEG_ON, b))
        part = math.atan2(PEG_AT * math.sin(b), SLOT_AT - PEG_AT * math.cos(b))     # -18 to 18 degrees
        gone = steps * 2 * _t + part + _t
        wheels.append(-way * (gone + _t))              # at rest the slots stand beside the line, not on it
        tens = math.floor((gone + 1e-9) / math.tau)
        p = gone - tens * math.tau - (math.tau - _t)    # the single peg meets the cross in the last tenth
        p = max(-_t, min(_t, p))
        c = math.atan2(ONE_AT * math.sin(p), CROSS_AT - ONE_AT * math.cos(p))
        quarter = tens * math.pi / 2 + c + math.pi / 4
        crosses.append(way * quarter)
        numbers.append(-way * 2 * quarter)
        way = -way
    return numbers, wheels, crosses


def far_number(n):
    m = Model()
    m.box((-1.22, -.10, -1.7), (1.22, .10, 1.7), CREAM)
    outline, holes = numeral(n)
    for turn in (0, 180):
        m.plate([(x - DW / 2, z - DH / 2) for x, z in outline], .09, INKY, Matrix.Rotation(math.radians(turn), 4, "Z") @ Matrix.Translation((0, -.06, 0)) @ FLAT, [[(x - DW / 2, z - DH / 2) for x, z in q] for q in holes])
    return m


def tally_drive():
    """The upright shaft before the wall: two small wheels drive the last numbers of both rows. Origin: on the ground."""
    m = Model()
    m.rod((0, 0, .60), (0, 0, 11.35), .11, 8, IRON)
    for row in ROWS:
        z = row + WHEEL_Z
        m.plate(gear(DRIVE_TEETH, TALLY_M, DRIVE_PHASE), .34, WOODS[2], Matrix.Translation((0, 0, z - .17)))
        m.lathe([(0, z - .21), (.27, z - .21), (.27, z + .26), (0, z + .26)], 10, BRASS_DARK)
    return m


def _phase():
    """Turns the small gear so that a gap faces the tooth of the number's wheel."""
    way = -42.0 % 360
    one = 360 / TEETH
    off = (way % one) / one                            # where in its pitch the big wheel stands at the contact
    return 180 + way + (off + .5) * 360 / DRIVE_TEETH


DRIVE_PHASE = _phase()


def kite_sign(m, x, z, home):
    """A kite with its tail: rising from the ground line, or coming down on a roof."""
    y = -THICK
    disc(m, 1.15, y - .16, y + .1, CREAM, 18, (x, 0, z))
    rim(m, 1.12, 1.27, y - .24, y + .1, BRASS_LIGHT, 18, (x, 0, z))
    lean = Matrix.Translation((x, y - .15, z + (.12 if home else .22))) @ Matrix.Rotation(math.radians(145 if home else -35), 4, "Y") @ FLAT
    m.plate([(-.46, .26), (0, -.70), (.46, .26), (0, .62)], .09, HONEY, lean)
    for a, b in (((0, -.62), (0, .54)), ((-.38, .26), (.38, .26))):      # its two sticks: that makes it a kite
        m.beam(lean @ Vector((*a, .10)), lean @ Vector((*b, .10)), .05, .04, INKY, (0, 1, 0))
    side = lambda a, b: lean @ Vector((a, b, .05))
    m.tube([side(0, -.68), side(.09, -.82), side(-.06, -.95), side(.04, -1.06)], .035, 5, INKY)
    if home:
        m.plate([(x - .62, z - .86), (x + .62, z - .86), (x + .62, z - .74), (x, z - .40), (x - .62, z - .74)], .10, INKY, Matrix.Translation((0, y - .15, 0)) @ FLAT)
    else:
        m.box((x - .62, y - .25, z - .84), (x + .62, y - .15, z - .72), INKY)


def tally():
    m, r = Model(), random.Random(51)
    body = [(-9, -8), (9, -8), (9, 11.95), (0, 13.75), (-9, 11.95)]
    holes = [[(x - WIN_W / 2, z - WIN_H / 2), (x + WIN_W / 2, z - WIN_H / 2), (x + WIN_W / 2, z + WIN_H / 2), (x - WIN_W / 2, z + WIN_H / 2)] for x in COLUMNS for z in ROWS]
    holes += [[(-4.75, z + PIT[0]), (5.35, z + PIT[0]), (5.35, z + PIT[1]), (-4.75, z + PIT[1])] for z in ROWS]
    m.plate(body, 2 * THICK, WALL, Matrix.Translation((0, THICK, 0)) @ FLAT, holes)
    for s in (-1, 1):                                  # piers at both ends carry it
        x0, x1 = s * 7.95, s * 9.15
        m.box((min(x0, x1), -1.75, -8), (max(x0, x1), 1.75, 11.35), WALL_2)
        for y in (-1.75, 1.75):
            z, k = .1, 0
            while z < 11.0:
                h = r.uniform(.8, 1.1)
                top = min(z + h, 11.3)
                a = .62 if k % 2 else .95
                m.box((min(x1 + s * .06, x1 - s * a), min(y * 1.035, y * 1.035 - math.copysign(.8, y)), z + .02), (max(x1 + s * .06, x1 - s * a), max(y * 1.035, y * 1.035 - math.copysign(.8, y)), top - .02), (BARE, "#c2b9a7", "#d5cdb9")[k % 3])
                z, k = top, k + 1
    m.box((-9.3, -1.95, -8), (9.3, 1.95, .35), "#c2b9a7")
    for side in (-1, 1):                               # both faces are alike: one reads it from the harbour and from the hill
        y0, y1 = sorted((side * (THICK - .1), side * (THICK + .13)))
        for x in COLUMNS:
            for row in ROWS:
                lo, hi, a = row - WIN_H / 2, row + WIN_H / 2, WIN_W / 2
                m.box((x - a - .19, y0, lo - .02), (x - a, y1, hi + .02), WOODS[1])
                m.box((x + a, y0, lo - .02), (x + a + .19, y1, hi + .02), WOODS[1])
                m.box((x - a - .26, y0, hi + .03), (x + a + .26, y1, hi + .23), WOODS[0])
                m.box((x - a - .26, y0, lo - .19), (x + a + .26, y1, lo - .03), WOODS[0])
    for row in ROWS:                                   # the works stand in an open slot: a beam below, posts between the numbers
        m.box((-4.95, -THICK - .10, row + PIT[0] - .22), (5.55, THICK + .10, row + PIT[0] + .02), WOODS[1])
        for x in COLUMNS:                              # each number's axle stands in a brass cup
            m.lathe([(0, row + PIT[0]), (.24, row + PIT[0]), (.18, row + PIT[0] + .13), (0, row + PIT[0] + .13)], 8, BRASS_DARK, Matrix.Translation((x, 0, 0)))
        for x in (-4.85, 5.45):
            m.box((x - .10, -THICK - .08, row + PIT[0]), (x + .10, THICK + .08, row + PIT[1]), WOODS[1])
    for row, home in zip(ROWS, (False, True)):
        kite_sign(m, -6.35, row, home)
    # The roof, tiles in three courses to a side.
    for s in (-1, 1):
        for k in range(3):
            a, b = Vector((s * 10.0, 0, 11.98)), Vector((s * .01, 0, 14.0))
            p, q = a.lerp(b, k / 3), a.lerp(b, (k + 1) / 3 + (.03 if k < 2 else 0))
            up = Vector((s * .198, 0, .98))
            pts = [Vector((v.x, y, v.z)) + w for v, w in ((p, up * .14), (q, up * .02), (q, -up * .24), (p, -up * .12)) for y in (-2.45, 2.45)]
            m.part(pts, [(0, 1, 3, 2), (2, 3, 5, 4), (4, 5, 7, 6), (6, 7, 1, 0), (0, 2, 4, 6), (1, 7, 5, 3)], (ROOF, "roof:#ece4da")[k % 2])
    m.beam((0, -2.6, 14.06), (0, 2.6, 14.06), .56, .36, "roof:#dccfc0")
    for x in (-7.6, -4.9, 4.9, 7.6):
        z = 13.75 - abs(x) * .2
        for side in (-1, 1):
            m.beam((x, side * THICK, z - 1.25), (x, side * 2.2, z - .28), .24, .26, WOODS[1], (1, 0, 0))
    # What drives it: steam from the town's biggest kettle, through one pipe, into the round engine case at the shaft's foot.
    d = DRIVE_AT
    m.box((d.x - 1.05, d.y - .75, -2), (d.x + 1.05, -THICK, .13), "#b3ab9b")
    m.lathe([(0, .10), (.74, .10), (.84, .18), (.84, .54), (.70, .64), (0, .64)], 16, [STEEL_2, STEEL_2, STEEL, STEEL_2, STEEL_2], Matrix.Translation((d.x, d.y, 0)))
    m.lathe([(0, .62), (.22, .62), (.22, .72), (0, .72)], 10, BRASS_LIGHT, Matrix.Translation((d.x, d.y, 0)))
    m.tube([(6.95, -2.15, -2), (6.95, -2.15, .36), (d.x + .7, d.y - .1, .36)], .17, 8, STEEL, .4, 3)
    m.dial(.34, .12, CREAM, (-120, 0, 120), INKY, Matrix.Translation((6.95, -2.38, 1.15)) @ Matrix.Rotation(math.radians(90), 4, "X"))
    m.rod((6.95, -2.15, .40), (6.95, -2.15, 1.15), .07, 6, STEEL)
    m.rod((6.95, -2.40, 1.15), (6.95, -2.10, 1.15), .12, 8, BRASS_LIGHT)
    m.beam((6.95, -2.52, 1.15), (6.95 + .16, -2.52, 1.34), .05, .03, INKY, (0, 1, 0))
    for z in (2.6, 5.2, 7.7, 11.0):                    # bearings hold the shaft
        m.box((d.x - .16, d.y - .20, z), (d.x + .16, -THICK + .02, z + .20), IRON)
    m.lathe([(0, 11.3), (.24, 11.3), (.24, 11.52), (.12, 11.66), (0, 11.66)], 10, BRASS_LIGHT, Matrix.Translation((d.x, d.y, 0)))
    return m


def far_tally():
    m = Model()
    holes = [[(x - WIN_W / 2, z - WIN_H / 2), (x + WIN_W / 2, z - WIN_H / 2), (x + WIN_W / 2, z + WIN_H / 2), (x - WIN_W / 2, z + WIN_H / 2)] for x in COLUMNS for z in ROWS]
    m.plate([(-9, -8), (9, -8), (9, 11.95), (0, 13.75), (-9, 11.95)], 2 * THICK, WALL, Matrix.Translation((0, THICK, 0)) @ FLAT, holes)
    for s in (-1, 1):
        m.box((min(s * 7.95, s * 9.2), -1.8, -8), (max(s * 7.95, s * 9.2), 1.8, 11.35), BARE)
        m.beam((s * 10, 0, 11.92), (0, 0, 13.94), 4.9, .34, ROOF)
    for row in ROWS:
        disc(m, 1.27, -THICK - .2, -THICK + .1, BRASS_LIGHT, 8, (-6.35, 0, row))
    return m


def make_tally():
    BOXES["tally"] = [box(-9.3, 9.3, -4, .35, -1.95, 1.95), box(-9.2, 9.2, .35, 12, -.95, .95), box(-9.2, -7.9, .35, 11.4, -1.8, 1.8), box(7.9, 9.2, .35, 11.4, -1.8, 1.8), box(-10, 10, 11.9, 12.7, -2.45, 2.45), box(-6, 6, 12.7, 14.1, -2.45, 2.45)]
    save("tally", tally(), far_tally())
    save("tally_drive", tally_drive())
    save("tally_carry", tally_carry())
    save("tally_cross", tally_cross())
    for n in range(10):
        save("tally_%d" % n, tally_number(n), far_number(n))
    print("PARTS tally_drive", [round(DRIVE_AT.x, 3), 0, round(-DRIVE_AT.y, 3)])
    for c in (2, 1):
        print("PARTS from column", c, "tally_carry", [round(COLUMNS[c] + SLOT_X, 3), ROWS, round(-CARRY_Y, 3)], "tally_cross", [round(COLUMNS[c - 1] + CROSS_X, 3), ROWS, round(-CARRY_Y, 3)])
    print("CARRY", {k: round(globals()[k], 5) for k in ("PEG_ON", "PEG_AT", "SLOT_AT", "ONE_AT", "CROSS_AT", "CROSS_R", "CARRY_Y")})


JOBS = {"clock": make_clock, "hoist": make_hoist, "belt": make_belt, "furnace": make_furnace, "tally": make_tally}

if __name__ == "__main__":
    assert os.environ.get("PROPS_OUT"), "set PROPS_OUT to a folder outside kitewake/props"
    for job in sys.argv[1:] or JOBS:
        JOBS[job]()
    kept = os.path.join(os.environ["PROPS_OUT"], "boxes.json")
    old = json.load(open(kept)) if os.path.exists(kept) else {}
    json.dump({**old, **BOXES}, open(kept, "w"), indent=1)
