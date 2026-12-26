"""The goats of Mind the Goat (flight 15), three still poses. Shape from general knowledge; horns, raised tail and slim neck like the brooch on Vesna's coat. By props.
Run: PROPS_OUT=<folder> <python with bpy> goat.py

    goat_stand   planted on four feet, head up and a little to the side
    goat_graze   muzzle in the grass
    goat_ledge   forefeet together at an edge, looks down. Its head reaches 1.3 m in front of the origin
Origin: on the ground between the feet, front -Y (+Z in the game). At size 1 the back is about 1 m high, as in the stand-in. All use `paint` alone.
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../../kitewake/props/make"))
from kit import *

WHITE, CREAM, SHADE = "#f2ede1", "#e9dfc9", "#d9ccb2"
BROWN, BROWN_2 = "#96694a", "#83593e"
HORN, HORN_L, HOOF = "#75624f", "#8a7660", "#4e4238"
AMBER, DARK, NOSE = "#d9a441", "#2c2826", "#b98a78"
V = Vector


def loft(m, rings, n, colour, place=None, about=.5, side=(1, 0, 0)):
    """rings: (middle, half width, half height), the way from first to last. colour(ring, corner)."""
    at, p, f, c, soft = [V(q[0]) for q in rings], [], [], [], []
    for i, (_, w, h) in enumerate(rings):
        d = (at[min(i + 1, len(at) - 1)] - at[max(i - 1, 0)]).normalized()
        up = V(side).cross(d).normalized()
        out = d.cross(up)
        for k in range(n):
            a = math.tau * (k + about) / n
            p.append(at[i] + out * w * math.cos(a) + up * h * math.sin(a))
    for i in range(len(rings) - 1):
        for k in range(n):
            j = (k + 1) % n
            f.append((i * n + k, i * n + n + k, i * n + n + j, i * n + j))
            c.append(colour(i, k))
            soft += [(i * n + k, i * n + n + k), (i * n + k, i * n + j)]
    last = (len(rings) - 1) * n
    f += [tuple(range(n)), tuple(last + k for k in range(n))[::-1]]
    c += [colour(-1, 0), colour(len(rings) - 2, 0)]
    m.part(p, f, c, soft, place=place)


def spike(m, foot, tip, colour, place=None):
    """Closed, from a small face to a point: tail, beard, tufts."""
    n = len(foot)
    m.part(list(foot) + [tip], [tuple(range(n))] + [(i, (i + 1) % n, n) for i in range(n)], colour, place=place)
    m._outward()


def head(m, at, nod, turn, patch):
    put = Matrix.Translation(at) @ Matrix.Rotation(math.radians(turn), 4, "Z") @ Matrix.Rotation(math.radians(nod), 4, "X") @ Matrix.Scale(1.18, 4)
    face = lambda i, k: NOSE if i == -1 else BROWN if patch and i in (1, 2) and k in patch else CREAM if i == 0 else WHITE
    loft(m, [((0, -.35, -.050), .046, .044), ((0, -.29, -.045), .066, .066), ((0, -.12, .005), .086, .100), ((0, .04, .035), .098, .108), ((0, .12, .02), .055, .065)], 6, face, put, 0)
    for s in (-1, 1):
        # Horns: rise from the brow, sweep back, apart at the tips.
        loft(m, [((s * .045, -.01, .10), .040, .048), ((s * .060, .065, .255), .034, .038), ((s * .095, .220, .355), .025, .028), ((s * .145, .420, .345), .007, .008)], 4, lambda i, k: (HORN, HORN_L, HORN)[max(i, 0)], put)
        # Ears stand out to the side and hang a little.
        a, b, c, d, e = (s * .075, .03, .085), (s * .17, -.02, .075), (s * .27, .02, .015), (s * .16, .065, .045), (s * .16, .03, .095)
        m.part([a, b, c, d, e], [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4), (0, 3, 2, 1)], BROWN_2 if patch else SHADE, place=put)
        # The eye: amber, a lying pupil, and a brow that slopes down to the nose. That makes the stubborn look.
        eye = put @ Matrix.Translation((s * .083, -.115, .040)) @ Matrix.Rotation(math.radians(s * 90 - s * 9), 4, "Z")
        for w, h, t, col in ((.036, .023, -.012, AMBER), (.022, .009, -.016, DARK)):
            m.part([(-w, t, 0), (0, t, -h), (w, t, 0), (0, t, h), (0, .03, 0)], [(0, 1, 2, 3), (1, 0, 4), (2, 1, 4), (3, 2, 4), (0, 3, 4)], col, place=eye)
        m.beam(put @ V((s * .070, -.175, .052)), put @ V((s * .098, -.055, .092)), .022, .016, BROWN_2 if patch else SHADE, put.to_3x3() @ V((0, 0, 1)))
    spike(m, [(-.034, -.235, -.085), (.034, -.235, -.085), (0, -.145, -.075)], (0, -.225, -.275), CREAM, put)


def leg(m, path, sock=None):
    """path: points from the body to the ground with half widths; the last piece is the hoof."""
    n = len(path)
    loft(m, [(q, r, r * 1.1) for q, r in path], 4, lambda i, k: HOOF if i == n - 2 else (sock if sock and i == n - 3 else CREAM if i == n - 3 else WHITE))


def fringe(m, side, line, colour):
    """Long wool along the flank: a zigzag plate from the back leg to the front one."""
    top, low = [], []
    for i, (y, z) in enumerate(line):
        top.append((y, z + .18))
        low.append((y, z if i % 2 else z + .045))
    m.plate(top + low[::-1], .03, colour, Matrix(((0, 0, side, side * .125), (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1))))


BACK = [((0, -.16, .81), .225, .245), ((0, .20, .80), .240, .250), ((0, .47, .84), .205, .210), ((0, .62, .87), .100, .115)]
POSES = {  # neck: from the head down; head: place, nod, turn to the side
    "stand": dict(neck=[((0, -.655, 1.31), .088, .098), ((0, -.565, 1.13), .112, .148), ((0, -.415, .92), .180, .240)], head=((0, -.69, 1.40), 10, 24), eye=(0, 1, 5), brown=lambda i, k: i >= 4 and k in (0, 1, 2, 3), feet=(.0, .13, .0), sock=None, far=(.36, .64)),
    "graze": dict(neck=[((0, -.985, .47), .088, .098), ((0, -.830, .605), .112, .145), ((0, -.530, .800), .180, .225)], head=((0, -1.045, .43), 64, 0), eye=None, brown=lambda i, k: i in (2, 3) and k in (0, 1, 2, 7), feet=(-.10, .15, .0), sock=None, far=(-.22, .24)),
    "ledge": dict(neck=[((0, -.965, 1.03), .088, .098), ((0, -.800, 1.02), .112, .145), ((0, -.500, .90), .180, .235)], head=((0, -1.03, 1.05), 50, -10), eye=(0, 1, 2, 3, 4, 5), brown=lambda i, k: i in (0, 1) or (i in (4,) and k in (1, 2, 3, 4)), feet=(-.12, .085, .08), sock=BROWN, far=None),
}


def goat(q):
    m = Model()
    loft(m, q["neck"] + BACK, 8, lambda i, k: BROWN if q["brown"](i, k) else WHITE if k in (0, 1, 2, 3) else CREAM)
    head(m, *q["head"][:1], q["head"][1], q["head"][2], q["eye"])
    front, wide, back = q["feet"]
    for s in (-1, 1):
        step = .05 * s if wide > .1 else 0
        leg(m, [((s * .125, -.32, .74), .088), ((s * (wide + .01), -.35 + front * .4, .37), .050), ((s * wide, -.34 + front + step, .10), .040), ((s * wide, -.355 + front + step, 0), .054)], q["sock"])
        leg(m, [((s * .085, .42, .94), .060), ((s * .125, .43, .78), .128), ((s * .145, .57 - back * .3, .40), .054), ((s * .145, .49 - back - step, .10), .040), ((s * .145, .475 - back - step, 0), .054)], q["sock"])
        fringe(m, s, [(-.24, .53), (-.13, .495), (-.03, .50), (.08, .485), (.19, .50), (.30, .50), (.38, .55)], CREAM if s < 0 else WHITE)
    spike(m, [(-.045, .60, .90), (.045, .60, .90), (.03, .57, .97), (-.03, .57, .97)], (0, .76, 1.13), WHITE if q["brown"](5, 1) is False else BROWN)
    return m


def far(q):
    m = Model()
    (hx, hy, hz), nod, turn = q["head"]
    a, tip = V((hx, hy, hz)), math.radians(nod)
    muzzle = a + V((math.sin(math.radians(turn)) * .36, -math.cos(tip) * .38, -math.sin(tip) * .38))
    m.beam((0, -.44, .84), (0, .62, .85), .40, .46, WHITE)
    m.beam((0, -.36, .90), a + V((0, 0, .04)), .20, .24, BROWN if q["far"] is None else WHITE, (0, 1, 0))
    if q["far"]:  # the brown patch, so that nothing changes colour at 150 m
        m.box((-.215, q["far"][0], .80), (.215, q["far"][1], 1.10), BROWN)
    spike(m, [a + V((-.11, .05, .10)), a + V((.11, .05, .10)), a + V((0, .05, -.10))], muzzle, CREAM)
    spike(m, [a + V((-.09, -.02, .10)), a + V((.09, -.02, .10)), a + V((0, .08, .10))], a + V((0, .34, .50)), HORN)
    for s in (-1, 1):
        for y, foot in ((-.33, -.34 + q["feet"][0]), (.47, .48 - q["feet"][2])):
            spike(m, [(s * .06, y - .07, .66), (s * .19, y - .07, .66), (s * .13, y + .08, .66)], (s * .13, foot, 0), SHADE)
    return m


if __name__ == "__main__":
    assert os.environ.get("PROPS_OUT"), "set PROPS_OUT to a folder outside kitewake/props"
    for name, q in POSES.items():
        start()
        goat(q).object("goat_" + name)
        far(q).object("far_goat_" + name)
        export(f"goat_{name}.glb")
