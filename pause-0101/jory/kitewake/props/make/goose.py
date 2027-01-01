"""The furious goose of flight 8: white, orange bill (the owner's choice of 25 Dec). loads.py puts it into its crate. By props.
About twice as large as a real one, so that neck and bill still read from 60 m. Origin: under the feet, in the straw. Front -Y.
Three poses share the body: calm; angry, neck out over the rim; wings, spread over the boards. goose_poses.gd switches them."""
from kit import *

ORANGE, ORANGE_2, MOUTH, EYE = "#e08a35", "#c87428", "#b05a50", "#2c2826"
BIG = 1.15
FAT, HEAD = 1.10, 1.30
RISE, SHIFT, SWEEP = 40, -.08, 0                         # how the spread wings pass between the ropes
WHITE, SHADE = "#f2ede1", "#d9d3c6"


def loft(m, rings, n, colour, place=None):
    """rings: (middle, half width, half height). Each stands across the way to its neighbours. colour(ring, side angle)."""
    p, f, c, soft = [], [], [], set()
    at = [Vector(q[0]) for q in rings]
    for i, (_, w, h) in enumerate(rings):
        d = (at[min(i + 1, len(at) - 1)] - at[max(i - 1, 0)]).normalized()
        side = Vector((1, 0, 0))
        up = side.cross(d).normalized()                # over the back when it runs to +Y
        for k in range(n):
            a = math.tau * (k + .5) / n
            p.append(at[i] + side * w * math.cos(a) + up * h * math.sin(a))
    for i in range(len(rings) - 1):
        for k in range(n):
            j = (k + 1) % n
            f.append((i * n + k, i * n + n + k, i * n + n + j, i * n + j))
            c.append(colour(i, math.sin(math.tau * (k + 1) / n)))
            soft |= {(i * n + k, i * n + n + k), (i * n + k, i * n + j)}
    last = (len(rings) - 1) * n
    f += [tuple(range(n)), tuple(last + k for k in range(n))[::-1]]
    c += [colour(0, 0), colour(len(rings) - 2, 0)]
    m.part(p, f, c, soft, place=place)


def wing(m, place, spread):
    """A plate with cut feathers, and the short feathers in front on both sides. Runs along +X, trailing edge down."""
    if spread:
        o = [(0, .10), (.45, .16), (.88, .06), (1.12, -.10), (1.02, -.16), (1.06, -.30), (.92, -.30), (.92, -.44), (.76, -.40), (.72, -.52), (.56, -.45), (.48, -.54), (.34, -.46), (.24, -.52), (0, -.40)]
        q = [(.03, .06), (.45, .11), (.84, .02), (.80, -.12), (.62, -.10), (.56, -.20), (.40, -.15), (.32, -.24), (.16, -.18), (.03, -.24)]
    else:
        o = [(0, .12), (.35, .16), (.70, .05), (1.02, -.10), (.86, -.12), (.80, -.20), (.66, -.18), (.56, -.27), (.42, -.23), (.30, -.29), (.08, -.24), (-.02, -.05)]
        q = [(.03, .08), (.33, .115), (.56, .04), (.50, -.08), (.36, -.06), (.28, -.16), (.10, -.13), (.02, -.02)]
    m.plate(o, .05, SHADE, place @ Matrix.Translation((0, 0, -.025)))
    m.plate(q, .09, WHITE, place @ Matrix.Translation((0, 0, -.045)))


def head(m, at, nod, open_):
    """Turned about the head's middle: nod in degrees, down is positive. An angry eye has a brow."""
    put = Matrix.Translation(at) @ Matrix.Rotation(math.radians(nod), 4, "X") @ Matrix.Scale(HEAD, 4)
    loft(m, [((0, -.20, -.02), .085, .075), ((0, -.17, -.02), .095, .09), ((0, -.05, .01), .135, .13), ((0, .08, .0), .125, .125), ((0, .15, -.02), .07, .07)], 8,
         lambda i, up: WHITE, put)
    for lower in (0, 1):
        a = math.radians((-16 if lower else 12) * open_)
        jaw = put @ Matrix.Translation((0, -.17, -.035)) @ Matrix.Rotation(-a, 4, "X")
        z0, z1 = (-.045, -.004) if lower else (.0, .10)
        p = [(-.085, 0, z0), (.085, 0, z0), (.085, 0, z1), (-.085, 0, z1), (-.055, -.27, z0 + .01), (.055, -.27, z0 + .01), (.05, -.25, z0 + .045), (-.05, -.25, z0 + .045)]
        if lower:
            p = [(x, y, z0 if i in (0, 1, 4, 5) else z1) for i, (x, y, z) in enumerate(p)]
        c = ORANGE if not lower else other(ORANGE, -14)
        m.part(p, [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (2, 3, 7, 6), (1, 2, 6, 5), (3, 0, 4, 7)], c, place=jaw)
        if lower and open_:
            m.box((-.035, -.21, .0), (.035, -.02, .022), MOUTH, jaw)
    for s in (-1, 1):
        m.lathe([(0, 0), (.036, 0), (.030, .016), (0, .018)], 7, EYE, put @ turned((s, -.25, .10), (s * .118, -.075, .045)))
        if open_:
            m.box((-.012, -.062, -.009), (.012, .062, .009), other(WHITE, -40), put @ Matrix.Translation((s * .114, -.080, .092)) @ Matrix.Rotation(math.radians(26), 4, "X"))


def bigger(m):
    m.parts = [([q * BIG for q in part[0]], *part[1:]) for part in m.parts]
    return m


def body():
    m, g = Model(), FAT
    loft(m, [((0, -.52, .52), .14 * g, .15), ((0, -.42, .46), .29 * g, .28), ((0, -.18, .41), .39 * g, .36), ((0, .12, .41), .39 * g, .35), ((0, .36, .47), .29 * g, .25), ((0, .54, .55), .19 * g, .13), ((0, .74, .66), .20 * g, .035)], 10,
         lambda i, up: WHITE)
    for s in (-1, 1):                                  # feet: only seen when it leaves the crate
        m.rod((s * .15, .02, .14), (s * .15, -.02, .03), .028, 5, ORANGE)
        m.plate([(0, .06), (.13, -.17), (.0, -.20), (-.13, -.17)], .03, ORANGE_2, Matrix.Translation((s * .15, 0, 0)))
    return bigger(m)


def pose(called):
    """Neck, head and wings."""
    m = Model()
    if called == "angry":
        path = [((0, -.30, .56), .23), ((0, -.50, .84), .18), ((0, -.82, 1.05), .140), ((0, -1.18, 1.08), .125), ((0, -1.56, 1.02), .120)]
        step, nod, open_ = (0, -.10, .01), 6, 1
    elif called == "wings":
        path = [((0, -.26, .56), .23), ((0, -.44, .84), .175), ((0, -.42, 1.10), .135), ((0, -.45, 1.34), .120), ((0, -.52, 1.54), .115)]
        step, nod, open_ = (0, -.07, .07), -12, 1
    else:
        path = [((0, -.28, .56), .23), ((0, -.50, .78), .180), ((0, -.47, 1.00), .135), ((0, -.36, 1.22), .118), ((0, -.40, 1.42), .115)]
        step, nod, open_ = (0, -.07, .07), 6, 0
    loft(m, [(q, r, r) for q, r in path[::-1]], 8, lambda i, up: WHITE)
    head(m, Vector(path[-1][0]) + Vector(step), nod, open_)
    for s in (-1, 1):
        if called == "wings":                          # out over the rim, between the ropes, which lean the same way round
            place = Matrix.Translation((s * .26, SHIFT * s, .64)) @ Matrix.Rotation(math.radians(-s * RISE), 4, "Y") @ Matrix.Diagonal((s, 1, 1, 1)) @ Matrix.Rotation(math.radians(24), 4, "X") @ Matrix.Rotation(math.radians(SWEEP * s), 4, "Z")
            wing(m, place @ Matrix.Diagonal((1, -1, 1, 1)), True)
        else:                                          # along the body: x of the plate runs to the tail, y up
            flat = Matrix(((0, 0, 1, s * .385 * FAT), (1, 0, 0, -.30), (0, 1, 0, .56), (0, 0, 0, 1)))
            wing(m, Matrix.Translation((0, -.3, 0)) @ Matrix.Rotation(math.radians(s * 9), 4, "Z") @ Matrix.Translation((0, .3, 0)) @ flat, False)
    return bigger(m)
