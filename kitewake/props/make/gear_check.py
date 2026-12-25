"""Do the teeth of a pair ever cross? Outlines from the same numbers as the models, turned as the game turns them. By props.
Run: <python with bpy> gear_check.py"""
from kit import *
import machines as M


def inside(p, poly):
    c = False
    for (x0, y0), (x1, y1) in zip(poly, poly[1:] + poly[:1]):
        if (y0 > p[1]) != (y1 > p[1]) and p[0] < (x1 - x0) * (p[1] - y0) / (y1 - y0) + x0:
            c = not c
    return c


def fine(poly, n=4):
    return [(a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n) for a, b in zip(poly, poly[1:] + poly[:1]) for k in range(n)]


def turned2(poly, deg, at):
    c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    return [(x * c - y * s + at[0], x * s + y * c + at[1]) for x, y in poly]


def pair(name, one, two, at, turns):
    worst = 0
    for a, b in turns:
        p, q = turned2(one, a, (0, 0)), turned2(two, b, at)
        near = lambda poly, o: [v for v in poly if math.dist(v, o) < 3.2]
        worst = max(worst, sum(inside(v, q) for v in fine(p) if math.dist(v, at) < 1.6) + sum(inside(v, p) for v in fine(q)))
    print(name, "steps", len(turns), "points inside the other gear at worst:", worst)


g = (M.SCAPE_AT.x - M.GREAT_AT.x, M.SCAPE_AT.z - M.GREAT_AT.z)
step = lambda t, spin, ticks: 360 * math.floor(t * spin * ticks) / ticks
pair("clock", gear(M.GREAT, M.GEAR_M, 180 - 14 + 6.0), gear(M.SMALL, M.GEAR_M, -14), g, [(step(t, -1 / 600, 240), step(t, 1 / 120, 48)) for t in [1.3 + 2.5 * k for k in range(240)]])
pair("hoist", gear(M.RING, M.RING_M, 180 / M.RING), gear(M.PINION, M.RING_M), (M.CASE_AT, 0), [(a * .3, -a * .9) for a in range(120)])
out = M.DRIVE_AT - Vector((M.COLUMNS[2], 0, 0))
pair("tally", gear(M.TEETH, M.TALLY_M), gear(M.DRIVE_TEETH, M.TALLY_M, M.DRIVE_PHASE), (out.x, out.y), [(a * .15, -a * .15 * M.TEETH / M.DRIVE_TEETH) for a in range(120)])
