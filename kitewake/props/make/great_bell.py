"""Halfloaf's great bell and the steam hammer that strikes it, from flight 21 on. By props.
Run: PROPS_OUT=<folder> <python with bpy> great_bell.py

It has no clapper and no rope. People ring; this one is struck by a machine, always in the same place, so nobody can hear who is there.
    great_bell         alone, for the flight that carries it. Origin: where it hangs. 5.4 m wide.
    great_bell_frame   four posts of Long Breath's timber, Shrug's tiles, and the hammer's cylinder on its bed. Origin: ground, under the bell.
    great_hammer       turns about Z at PIVOT. 0 = it touches the bell; REST = drawn back.
    great_hammer_rod   the piston's rod. Slides along X by slide(angle); its eye runs between the hammer's two cheeks.
Front -Y. In the game: x, height, -y."""
import random

from harbour_things import BELL, bell_shape
from machines import *

K, HANG = 8.0, 8.0                                     # the bell's size and the height it hangs at
PIVOT = Vector((5.35, 0, 1.05))
BLOW = 2.98                                            # height of the blow: the thick lip of the bell
FACE_X = 2.70                                          # where the hammer's face is when it touches
PIN = 1.05                                             # the rod's eye, above the pivot
REST = -26.0                                           # degrees in the game, about +Z: the head goes away from the bell
TIMBER = ("#7c6449", "#8f7555", "#6b563f")
TILES = ("roof:#ffffff", "roof:#f7ece6", "roof:#fff6ea", "roof:#eedcd4")


def slide(angle):
    """How far the rod goes with the hammer, in metres along X. angle in degrees as the game turns it."""
    return -PIN * math.sin(math.radians(angle))


def great_bell():
    m = Model()
    before = len(m.parts)
    bell_shape(m, K, 24)
    m.parts[before:] = [([p + Vector((0, 0, -.55)) for p in q[0]], *q[1:]) for q in m.parts[before:]]
    m.box((-.52, -1.15, -.42), (.52, 1.15, .02), TIMBER[2])                    # the headstock, bolted under the beam
    for y in (-.72, .72):
        m.box((-.60, y - .12, -.98), (.60, y + .12, .05), IRON)
    # Ilka's mark: her mother's ring of leaves, as on the six handle bells she melted none of.
    for i in range(12):
        a = math.tau * (i + .5) / 12
        o = Vector((math.cos(a), math.sin(a), 0))
        m.lathe([(0, -.05), (.24, -.05), (.17, .06), (0, .06)], 4, BRASS_LIGHT,
                Matrix(((-o.y, 0, o.x, o.x * 1.70), (o.x, 0, o.y, o.y * 1.70), (0, 1, 0, -2.45), (0, 0, 0, 1))) @ Matrix.Rotation(-.08, 4, "X") @ Matrix.Diagonal((.72, 1.25, 1, 1)))
    for z, r in ((-3.55, 1.985), (-4.62, 2.33)):                               # two raised bands
        m.lathe([(r - .10, z - .07), (r + .035, z - .07), (r + .02, z + .07), (r - .12, z + .07)], 24, other(BELL, 14), ring=True)
    return m


def far_great_bell():
    m = Model()
    m.lathe([(0, 0), (.5, -.1), (1.3, -.8), (1.75, -2.6), (2.65, -5.5), (0, -5.6)], 10, BELL)
    return m


def quarter(parts):
    """A quarter turn to the left about the upright axis: the roof is made with its ridge along Y."""
    return [([Vector((-p.y, p.x, p.z)) for p in q[0]], *q[1:]) for q in parts]


POST = lambda sx, sy, z: Vector((sx * (4.15 - .50 * z / 8.6), sy * (3.05 - .45 * z / 8.6), z))


def frame():
    m, r = Model(), random.Random(21)
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.beam(POST(sx, sy, .55), POST(sx, sy, 9.0), .62, .62, TIMBER[0], (0, 1, 0))
            c = POST(sx, sy, 0)
            m.lathe([(0, -4), (.78, -4), (.74, .38), (.56, .60), (0, .60)], 4, STONES[0], Matrix.Translation((c.x, c.y, 0)), about=45)
            # Knee braces to the front and back plates, clear of the bell.
            m.beam(POST(sx, sy, 5.7), Vector((sx * 2.05, sy * 2.62, 8.50)), .34, .30, TIMBER[1], (0, 1, 0))
            m.rod(POST(sx, sy, 8.62) - Vector((0, .42 * sy, 0)), POST(sx, sy, 8.62) + Vector((0, .44 * sy, 0)), .10, 6, IRON)
    for sy in (-1, 1):
        m.beam((-4.75, sy * 2.60, 8.62), (4.75, sy * 2.60, 8.62), .50, .50, TIMBER[1])
    m.beam((0, -3.35, 8.48), (0, 3.35, 8.48), .94, .90, TIMBER[2])             # the beam that carries it: one tree
    for sy in (-1, 1):
        m.box((-.56, sy * 2.60 - .13, 7.96), (.56, sy * 2.60 + .13, 9.02), IRON)
        for sx in (-1, 1):
            m.beam((sx * 3.62, sy * 2.35, 9.02), (sx * 3.62, sy * .2, 9.02), .34, .34, TIMBER[0])
    # The back is braced across. On the hammer's side the frame is open.
    m.beam(POST(-1, 1, 1.0) + Vector((0, .1, 0)), POST(1, 1, 7.6) + Vector((0, .1, 0)), .30, .26, TIMBER[1], (0, 1, 0))
    m.beam(POST(1, 1, 1.0) + Vector((0, .40, 0)), POST(-1, 1, 7.6) + Vector((0, .40, 0)), .30, .26, TIMBER[2], (0, 1, 0))
    m.beam(POST(-1, -1, 1.2), POST(-1, 1, 1.2), .32, .34, TIMBER[1])
    m.beam(POST(-1, -1, 4.6), POST(-1, 1, 4.6), .32, .34, TIMBER[1])
    roof(m, r)
    engine(m)
    return m


def roof(m, r):
    t = Model()
    low, high, out, end = 8.95, 12.15, 4.05, 5.25
    slope = Vector((out, 0, low - high)).normalized()
    for s in (-1, 1):
        a, b = Vector((s * out, 0, low)), Vector((s * .01, 0, high))
        up = Vector((s * -slope.z, 0, slope.x))
        pts = [Vector((v.x, y, v.z)) + w for v, w in ((a, up * 0), (b, up * 0), (b, -up * .14), (a, -up * .14)) for y in (-end, end)]
        t.part(pts, [(0, 1, 3, 2), (2, 3, 5, 4), (4, 5, 7, 6), (6, 7, 1, 0), (0, 2, 4, 6), (1, 7, 5, 3)], TIMBER[2])
        tiles_round(t, (s * .03, high + .02), (s * (out + .05), low + .02), -end - .03, end + .03, 6, .62, TILES, r)
        for y in (-end - .09, end + .04):
            t.beam(Vector((s * (out + .04), y + .025, low - .10)), Vector((s * .02, y + .025, high - .07)), .06, .32, TIMBER[1], up)
        for q in (.10, .5, .88):
            v = b.lerp(a, q) - up * .27
            for y0, y1 in ((-end + .02, -3.40), (3.40, end - .02)):
                t.beam((v.x, y0, v.z), (v.x, y1, v.z), .24, .24, TIMBER[0], up)
        for y in (-3.62, 3.62):                                                # rafters over the two ends
            t.beam(Vector((b.x + s * .10, y, b.z - .38)), Vector((a.x - s * .10, y, a.z - .22)), .28, .28, TIMBER[0], up)
    for y in (-3.62, 3.62):                                                    # weather boards close the ends
        for i in range(8):
            x0, x1 = -2.9 + 5.8 * i / 8 + .01, -2.9 + 5.8 * (i + 1) / 8 - .01
            top = lambda x: high - .36 - (high - low) / out * abs(x)
            q = [(x0, 9.22), (x1, 9.22), (x1, top(x1)), (x0, top(x0))]
            t.plate(q, .07, TIMBER[(i * 2) % 3], Matrix.Translation((0, y + .035, 0)) @ FLAT)
    n = 9
    for k in range(n):
        q = (2 * end + .06) / n
        y = -end - .03 + k * q
        pts = [Vector((w * c, y + d, high + .02 + h * e)) for d, w, h in ((0, .33, .32), (q + .06, .29, .27)) for c, e in ((-1, 0), (-.7, .72), (0, 1), (.7, .72), (1, 0))]
        t.part(pts, [(j, j + 1, j + 6, j + 5) for j in range(4)] + [(0, 5, 9, 4), (0, 4, 3, 2, 1), (5, 6, 7, 8, 9)], TILES[(k % 2) * 3], [(j, j + 5) for j in (1, 2, 3)])
    m.parts += quarter(t.parts)


AXIS = PIVOT.z + PIN                                   # height of the cylinder


def engine(m):
    """The cylinder on its bed. Lagged with staves, as Shrug's is: iron only where the steam pushes."""
    x0, x1 = 7.35, 9.35
    m.box((4.35, -1.35, -4), (10.2, 1.35, .10), STONES[1])
    for y in (-.92, .92):
        m.box((4.5, y - .22, .10), (10.0, y + .22, .50), TIMBER[0])
    for x in (4.75, 6.65, 9.7):
        m.box((x - .16, -1.24, .505), (x + .16, 1.24, .72), TIMBER[2])
    for y in (-.92, .92):                                                      # the hammer's bearings
        m.plate([(PIVOT.x - .52, .505), (PIVOT.x + .52, .505), (PIVOT.x + .24, 1.38), (PIVOT.x - .24, 1.38)], .30, TIMBER[1], Matrix.Translation((0, y + .15, 0)) @ FLAT)
        m.lathe([(0, 0), (.20, 0), (.20, .05), (0, .05)], 10, BRASS_LIGHT, turned("Y", (PIVOT.x, y + (.15 if y > 0 else -.20), PIVOT.z)))
    m.rod((PIVOT.x, -1.0, PIVOT.z), (PIVOT.x, 1.0, PIVOT.z), .13, 10, IRON)
    for x in (7.75, 8.95):                                                     # the cradle
        m.plate([(-.95, .505), (.95, .505), (.80, AXIS - .30), (-.80, AXIS - .30)], .26, TIMBER[1], Matrix(((0, 0, 1, x - .13), (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1))))
    along_x = turned("X", (0, 0, AXIS))
    m.lathe([(0, x0), (.72, x0), (.72, x0 + .16), (.64, x0 + .16), (.64, x1 - .16), (.72, x1 - .16), (.72, x1), (0, x1)], 16, ["#6f6b69", IRON, IRON, TIMBER[1], IRON, IRON, "#6f6b69"], along_x)
    for x in (x0 + .62, x1 - .72):
        m.lathe([(.63, x), (.69, x), (.69, x + .10), (.63, x + .10)], 16, BRASS_LIGHT, along_x, ring=True)
    for i in range(8):
        a = math.tau * (i + .5) / 8
        m.lathe([(0, x0 - .06), (.06, x0 - .06), (.06, x0 + .02), (0, x0 + .02)], 5, BRASS_LIGHT, turned("X", (0, .57 * math.cos(a), AXIS + .57 * math.sin(a))))
    m.lathe([(.125, x0 - .28), (.26, x0 - .28), (.26, x0 + .02), (.125, x0 + .02)], 10, BRASS_LIGHT, along_x, ring=True)   # the gland the rod comes out of
    # Valve chest, the pipe that brings steam (fired clay, from the Tally's kettle) and the one that lets it go.
    m.box((7.95, -.36, AXIS + .60), (8.85, .36, AXIS + 1.12), "#6f6b69")
    m.box((7.88, -.42, AXIS + 1.12), (8.92, .42, AXIS + 1.22), IRON)
    m.tube([(8.55, 1.75, -1.5), (8.55, 1.75, AXIS + .86), (8.55, .30, AXIS + .86)], .20, 8, CLAY_2, .45, 3)
    for z in (.55, 1.75):
        m.rod((8.55, 1.75, z), (8.55, 1.75, z + .20), .27, 8, CLAY_3)
    m.lathe([(0, 0), (.30, 0), (.24, .30), (0, .30)], 8, STONES[0], Matrix.Translation((8.55, 1.75, 0)) @ Matrix.Scale(1.6, 4))
    m.rod((8.25, 0, AXIS + 1.2), (8.25, 0, AXIS + 2.55), .15, 8, IRON)
    m.lathe([(0, AXIS + 2.5), (.25, AXIS + 2.5), (.25, AXIS + 2.72), (.15, AXIS + 2.72), (.15, AXIS + 2.6), (0, AXIS + 2.6)], 8, [IRON, IRON, IRON, INKY, INKY], Matrix.Translation((8.25, 0, 0)))
    m.beam((8.62, -.44, AXIS + .85), (8.62, -.80, AXIS + 1.55), .08, .08, IRON)                    # Maud's lever
    m.rod((8.62, -.77, AXIS + 1.48), (8.62, -.92, AXIS + 1.78), .075, 6, TIMBER[1])


def hammer():
    """Drawn at the blow, the moment it touches. Its two cheeks let the rod's eye pass between them."""
    m = Model()
    up = BLOW - PIVOT.z
    for y in (-.36, .36):
        m.plate([(-.24, -.34), (.24, -.34), (.20, up + .52), (-.20, up + .52)], .18, TIMBER[1], Matrix.Translation((0, y + .09, 0)) @ FLAT)
        m.lathe([(.14, 0), (.30, 0), (.30, .06), (.14, .06)], 12, IRON, turned("Y", (0, y + (.09 if y > 0 else -.15), 0)), ring=True)
    m.box((-.19, -.268, up - .52), (.19, .268, up + .40), TIMBER[2])           # what holds the cheeks apart
    left = FACE_X - PIVOT.x
    lie = turned("X", (0, 0, up))
    m.lathe([(0, left), (.42, left), (.52, left + .14), (.52, left + .62), (.40, left + .80), (.38, .34), (.42, .40), (.42, .60), (.36, .68), (0, .68)], 14,
            ["#7d7875", "#7d7875", "#6f6b69", IRON, IRON, IRON, "#6f6b69", IRON, IRON], lie)
    m.lathe([(.50, left + .32), (.565, left + .32), (.565, left + .46), (.50, left + .46)], 14, BRASS_LIGHT, lie, ring=True)
    return m


def rod():
    """Origin: the eye, when the hammer touches the bell."""
    m = Model()
    m.lathe([(0, -.17), (.20, -.17), (.20, .17), (0, .17)], 10, BRASS_LIGHT, turned("Y"))
    m.rod((.16, 0, 0), (3.1, 0, 0), .095, 8, "#8b8683")
    return m


def far_frame():
    m = Model()
    for sx in (-1, 1):
        for sy in (-1, 1):
            m.beam(POST(sx, sy, -4), POST(sx, sy, 9.0), .62, .62, TIMBER[0], (0, 1, 0))
    m.beam((0, -3.3, 8.48), (0, 3.3, 8.48), .94, .9, TIMBER[2])
    m.plate([(-4.1, 8.9), (4.1, 8.9), (0, 12.3)], 10.6, "roof:#ffffff", Matrix(((0, 0, 1, -5.3), (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1))))
    m.box((4.35, -1.35, -4), (10.2, 1.35, .5), STONES[1])
    m.rod((7.35, 0, AXIS), (9.35, 0, AXIS), .72, 7, TIMBER[1])
    return m


def far_hammer():
    m, up = Model(), BLOW - PIVOT.z
    m.box((-.22, -.44, -.3), (.22, .44, up + .5), TIMBER[1])
    m.rod((FACE_X - PIVOT.x, 0, up), (.68, 0, up), .48, 6, "#6f6b69")
    return m


if __name__ == "__main__":
    save("great_bell", great_bell(), far_great_bell())
    save("great_bell_frame", frame(), far_frame())
    save("great_hammer", hammer(), far_hammer())
    save("great_hammer_rod", rod())
    print("PLACES", dict(bell=[0, HANG, 0], hammer=[PIVOT.x, PIVOT.z, 0], rod=[PIVOT.x, AXIS, 0], rest=REST, slide=round(slide(REST), 3)))
