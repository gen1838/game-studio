"""The drifting crates of flight 8. By props.
Run: PROPS_OUT=<folder> <python with bpy> loads.py
crate.glb and crate_goose.glb. Origin: the middle of the crate, 1.3 m wide. Objects: `crate`; `cloth`, the open float-cloth;
`cloth_folded`, tied over the crate once it is caught. Show one of the two cloths. No far_ objects: they are small.
The goose's crate also has `goose`, its body, and `pose_calm`, `pose_angry`, `pose_wings`: show one of the three (goose_poses.gd)."""
import random

from kit import *
from harbour_things import WOODS, BRASS_LIGHT
import goose as bird

PLUM, PLUM_2, LINEN = "#6f4f6d", "#5d4160", "#ead9bf"
MUSTARD, MUSTARD_2 = "#c08f3c", "#a97b32"
H = .9
SMALL = 1.3 / 1.8                                     # drawn 1.8 m wide, and made smaller once the kites were
STRAW = Vector((0, 0, .24))                         # where the goose stands


def boot(m, at, colour, sole="#4a3b31", big=1.0):
    """A boot from the side, 0.5 m long, so that one knows it from 20 m."""
    side = [(-.16, 0), (.30, 0), (.34, .07), (.30, .15), (.10, .20), (.06, .28), (.08, .52), (-.17, .52), (-.14, .25), (-.18, .12)]
    s = Matrix.Scale(big, 4)
    m.plate([(x, z) for x, z in side], .19, colour, at @ s @ Matrix.Translation((0, .095, 0)) @ Matrix.Rotation(math.radians(90), 4, "X"))
    m.box((-.18, -.11, -.06), (.35, .11, -.002), sole, at @ s)
    m.box((-.19, -.115, .44), (.10, .115, .54), other(colour, 14), at @ s)


def body(m, r, lid):
    # A dark inside, then corner posts, then slats with gaps: one sees that it is full.
    m.box((-.78, -.78, -.80), (.78, .78, .52 if lid else .30), "#4b3b30")
    for x in (-1, 1):
        for y in (-1, 1):
            m.box((min(x * .90, x * .74), min(y * .90, y * .74), -H), (max(x * .90, x * .74), max(y * .90, y * .74), H - .02), WOODS[1])
    for k in range(4):
        z = -.86 + k * .435
        for s in (-1, 1):
            c = WOODS[(k + (s > 0)) % 3]
            m.box((-.92, min(s * .905, s * .985), z), (.92, max(s * .905, s * .985), z + .31), c)
            m.box((min(s * .905, s * .985), -.90, z + .015), (max(s * .905, s * .985), .90, z + .295), WOODS[(k + 1 + (s > 0)) % 3])
    m.box((-.89, -.89, -H - .07), (.89, .89, -H - .002), WOODS[0])
    for s in (-1, 1):                                  # one slanting board on each face, and iron at the corners
        m.beam((-.80, s * 1.02, -.70), (.80, s * 1.02, .62), .20, .07, WOODS[2], (0, 1, 0))
        m.beam((s * 1.02, .80, -.70), (s * 1.02, -.80, .62), .20, .07, WOODS[2], (1, 0, 0))
    for x in (-1, 1):
        for y in (-1, 1):
            m.rod((x * .80, y * .80, .84), (x * .80, y * .80, .99), .07, 8, BRASS_LIGHT)


def crate(goose=False):
    m, r = Model(), random.Random(12 if goose else 4)
    body(m, r, not goose)
    T, R = Matrix.Translation, lambda a, ax: Matrix.Rotation(math.radians(a), 4, ax)
    if not goose:
        # The lid no longer closes: shoes, to the last corner.
        lid = T((0, .10, 1.16)) @ R(-13, "X")
        for k in range(4):
            m.box((-.93, -.93 + k * .47, -.04), (.93, -.93 + k * .47 + .45, .04), WOODS[(k + 1) % 3], lid)
        for x in (-.62, .62):
            m.box((x - .09, -.90, .045), (x + .09, .90, .115), WOODS[1], lid)
        boot(m, T((-.42, -.74, .55)) @ R(-90, "Z") @ R(-22, "Y"), "#9a5f3c")
        boot(m, T((.18, -.70, .60)) @ R(-80, "Z") @ R(12, "Y"), "#3f6f73")
        boot(m, T((.62, -.62, .52)) @ R(-105, "Z") @ R(-30, "Y"), "#8a7a55")
        boot(m, T((.80, .10, .60)) @ R(6, "Z") @ R(-15, "Y"), "#7a4a32")
        boot(m, T((-.98, -.10, .56)) @ R(180, "Z") @ R(-8, "Y"), "#4f6a86")
        # One hangs out by its lace.
        m.tube([(-.55, -.86, .80), (-.62, -1.08, .84), (-.60, -1.14, .30), (-.60, -1.14, -.32)], .022, 4, ROPE)
        boot(m, T((-.60, -1.14, -.84)) @ R(-15, "Z") @ R(10, "Y"), "#9a5f3c")
    else:
        # The lid hangs by one hinge. Straw where the shoes used to be.
        lid = T((1.05, .02, .84)) @ R(97, "Y") @ R(9, "Z")
        for k in range(4):
            m.box((.02, -.90 + k * .455, -.04), (1.70, -.90 + k * .455 + .44, .04), WOODS[(k + 1) % 3], lid)
        for x in (.35, 1.35):
            m.box((x - .09, -.86, .045), (x + .09, .86, .115), WOODS[1], lid)
        m.box((.98, -.60, .76), (1.12, -.40, .92), IRON)
        n = 14
        pts = [((.70 + .10 * (i % 2)) * math.cos(math.tau * i / n), (.70 + .10 * (i % 2)) * math.sin(math.tau * i / n)) for i in range(n)]
        m.plate(pts, .16, "#d8bd78", T((0, 0, .31)))
        for i in range(9):                             # straws over the edge
            a = math.tau * i / 9 + .3
            o = Vector((math.cos(a), math.sin(a), 0))
            k = .86 / max(abs(o.x), abs(o.y))
            m.beam(o * k * .90 + Vector((0, 0, .60)), o * (k + .34) + Vector((0, 0, 1.0 + .12 * (i % 3))), .05, .03, "#d8bd78")
    return m


def cloth(goose=False):
    """A round puffed cloth that pulls upward, open below. Nothing in this sky that flies by wings has this shape."""
    m, r = Model(), random.Random(3)
    n, wide, foot, top = 24, 1.70, 2.15, 3.70
    outline = [(1.0, 0), (1.04, .30), (.93, .60), (.66, .85), (.30, .98)]
    a, b, c = (MUSTARD, LINEN, "#8f6a35") if goose else (PLUM, LINEN, "#4b3750")
    p, f, col, soft = [], [], [], set()
    for t, (s, h) in enumerate(outline):
        for i in range(n):                             # three points to a gore: the seams lie deeper than the middles
            puff = 1.0 if i % 3 else .93
            z = foot + (top - foot) * h * (1 if i % 3 else .985)
            if t == 0:
                z += .0 if i % 3 == 0 else .17         # scallops between the ropes
                if goose and i in (19, 20):
                    z += .42                           # torn
            ang = math.tau * i / n
            p.append((wide * s * puff * math.cos(ang), wide * s * puff * math.sin(ang), z))
    p.append((0, 0, top))
    crown = len(p) - 1
    k0 = len(p)                                        # the same once more, a little further in
    for t, (s, h) in enumerate(outline):
        for i in range(n):
            x, y, z = p[t * n + i]
            p.append((x * .965, y * .965, z - (.0 if t == 0 else .05)))
    p.append((0, 0, top - .07))
    seam = lambda i: i % 3 == 0
    for t in range(len(outline) - 1):
        for i in range(n):
            j = (i + 1) % n
            f += [(t * n + i, t * n + j, t * n + n + j, t * n + n + i), (k0 + t * n + j, k0 + t * n + i, k0 + t * n + n + i, k0 + t * n + n + j)]
            col += [a if (i // 3) % 2 == 0 else b, c]
            if not seam(i):
                soft.add((t * n + i, t * n + n + i))
            soft.add((k0 + t * n + i, k0 + t * n + n + i))
            if t:
                soft |= {(t * n + i, t * n + j), (k0 + t * n + i, k0 + t * n + j)}
    last = (len(outline) - 1) * n
    for i in range(n):
        j = (i + 1) % n
        f += [(last + i, last + j, crown), (k0 + last + j, k0 + last + i, k0 + crown), (j, i, k0 + i, k0 + j)]
        col += [a if (i // 3) % 2 == 0 else b, c, other(a, 8)]
        if not seam(i):
            soft.add((last + i, crown))
        soft |= {(last + i, last + j), (k0 + last + i, k0 + crown), (k0 + last + i, k0 + last + j)}
    m.part(p, f, col, soft)
    m.lathe([(0, top - .03), (.15, top - .05), (.11, top + .07), (0, top + .10)], 8, BRASS_LIGHT)
    for q in range(8):                                 # eight ropes to the four corners
        ang = math.tau * (q * 3) / n
        x, y = wide * .93 * math.cos(ang), wide * .93 * math.sin(ang)
        cx, cy = math.copysign(.80 * SMALL, math.cos(ang + .01)), math.copysign(.80 * SMALL, math.sin(ang + .01))
        m.tube([(x * .985, y * .985, foot + .06), (cx, cy, .95 * SMALL)], .026, 4, ROPE)
    if goose:                                          # the torn strip trails beside it
        m.plate([(0, 0), (.28, .03), (.33, -.6), (.20, -.9), (.15, -.67), (.04, -.83)], .035, a, Matrix.Translation((.41, -1.575, foot + .51)) @ Matrix.Rotation(math.radians(98), 4, "X"))
    return m


def smaller(m):
    m.parts = [([q * SMALL for q in part[0]], *part[1:]) for part in m.parts]
    return m


def folded(goose=False):
    """Once caught: the cloth lies in a roll across the crate, or tied to its side where a goose needs the room."""
    m = Model()
    a = MUSTARD if goose else PLUM
    y, z = (1.30, .62) if goose else (.42, 1.50)
    m.lathe([(0, -1.12), (.17, -1.08), (.25, -.86), (.25, .86), (.17, 1.08), (0, 1.12)], 10, [other(a, 8), a, a, a, other(a, 8)], turned("X", (0, y, z)))
    for x in (-.55, .0, .55):
        m.lathe([(.23, -.05), (.285, -.05), (.285, .05), (.23, .05)], 10, LINEN if x == 0 else ROPE, turned("X", (x, y, z)), ring=True)
        if goose and x:                                # its two cords go over the rim
            m.tube([(x, y - .02, z + .26), (x, 1.05, z + .36), (x, .86, .90), (x, .80, .60)], .035, 5, ROPE)
    return m


def write(name, goose):
    start()
    things = {"crate": smaller(crate(goose)), "cloth": cloth(goose), "cloth_folded": smaller(folded(goose))}
    if goose:
        things["goose"] = bird.body()
        for called in ("calm", "angry", "wings"):
            things["pose_" + called] = bird.pose(called)
        for called in list(things)[3:]:
            things[called].parts = [([q + STRAW for q in part[0]], *part[1:]) for part in things[called].parts]
    for called, m in things.items():
        m.object(called)
    export(name + ".glb")


if __name__ == "__main__":
    write("crate", False)
    write("crate_goose", True)
