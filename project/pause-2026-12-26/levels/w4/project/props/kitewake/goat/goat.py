"""The goats of Mind the Goat (flight 15), three still poses. Shape from general knowledge; horns, raised tail and slim neck like the brooch on Vesna's coat. By props.
Run: PROPS_OUT=<folder> <python with bpy> goat.py

    goat_stand   head up, one foreleg lifted and bent, as on the brooch
    goat_graze   muzzle in the grass
    goat_ledge   forefeet together at an edge, looks down. Its head reaches 1.3 m in front of the origin
Origin: on the ground between the feet, front -Y (+Z in the game). At size 1 the back is about 1 m high, as in the stand-in. All use `paint` alone.
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../../kitewake/props/make"))
from kit import *
import bmesh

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


def head(m, at, nod, turn, patch, sweep):
    put = Matrix.Translation(at) @ Matrix.Rotation(math.radians(turn), 4, "Z") @ Matrix.Rotation(math.radians(nod), 4, "X") @ Matrix.Scale(1.18, 4)
    face = lambda i, k: NOSE if i == -1 else BROWN if patch and i in (1, 2, 3) and (patch == 'all' or k in patch) else CREAM if i == 0 else WHITE
    loft(m, [((0, -.35, -.050), .046, .044), ((0, -.29, -.045), .066, .066), ((0, -.12, .005), .086, .100), ((0, .04, .035), .098, .108), ((0, .12, .02), .055, .065)], 6, face, put, 0)
    for s in (-1, 1):
        # Horns: one even curve backwards, apart at the tips. `sweep` lays them further back where the head hangs.
        base, rings = Matrix.Translation((0, .0, .085)) @ Matrix.Rotation(math.radians(-sweep), 4, "X"), []
        for i in range(7):
            t = i / 6
            a = math.radians(-8 + 128 * t)
            rings.append((base @ V((s * (.046 + .085 * t ** 1.5), .29 - .30 * math.cos(a), .31 * math.sin(a) + .02)), .040 * (1 - t) ** .8 + .006, .047 * (1 - t) ** .8 + .006))
        loft(m, rings, 5, lambda i, k: HORN_L if i % 2 == 1 else HORN, put)
        # Ears stand out to the side and hang a little.
        a, b, c, d, e = (s * .075, .03, .085), (s * .17, -.02, .075), (s * .27, .02, .015), (s * .16, .065, .045), (s * .16, .03, .095)
        m.part([a, b, c, d, e], [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4), (0, 3, 2, 1)], BROWN_2 if patch else SHADE, place=put)
        # The eye: amber, a lying pupil, and a brow that slopes down to the nose. That makes the stubborn look.
        eye = put @ Matrix.Translation((s * .083, -.115, .040)) @ Matrix.Rotation(math.radians(s * 90 - s * 9), 4, "Z")
        for w, h, t, col in ((.036, .023, -.012, AMBER), (.022, .009, -.016, DARK)):
            m.part([(-w, t, 0), (0, t, -h), (w, t, 0), (0, t, h), (0, .03, 0)], [(0, 1, 2, 3), (1, 0, 4), (2, 1, 4), (3, 2, 4), (0, 3, 4)], col, place=eye)
        m.beam(put @ V((s * .070, -.175, .052)), put @ V((s * .098, -.055, .092)), .022, .016, BROWN_2 if patch else SHADE, put.to_3x3() @ V((0, 0, 1)))
    spike(m, [(-.034, -.235, -.085), (.034, -.235, -.085), (0, -.145, -.075)], (0, -.225, -.275), CREAM, put)


def skin(m, q):
    """Neck, body and legs as one skin: each leg grows out of a lower side face of the body, so shoulder and thigh have no seam."""
    rings, n = q["neck"] + BACK, 8
    at, p = [V(x[0]) for x in rings], []
    for i, (_, w, h) in enumerate(rings):
        d = (at[min(i + 1, len(at) - 1)] - at[max(i - 1, 0)]).normalized()
        up = V((1, 0, 0)).cross(d)
        p += [at[i] + d.cross(up) * w * math.cos(math.tau * (k + .5) / n) + up * h * math.sin(math.tau * (k + .5) / n) for k in range(n)]
    first = len(q["neck"])
    faces, kind = [], []                                # kind: 0 skin, 2 hoof, 3 end
    for i in range(len(rings) - 1):
        for k in range(n):
            j, side = (k + 1) % n, {4: -1, 6: 1}.get(k)
            which = {first: "fore", first + 3: "hind"}.get(i)
            if side is None or which is None:
                faces.append((i * n + k, i * n + n + k, i * n + n + j, i * n + j))
                kind.append(0)
                continue
            out, inn = (k, j) if side < 0 else (j, k)
            ring = [i * n + out, i * n + n + out, i * n + n + inn, i * n + inn]          # outer front, outer back, inner back, inner front
            path = q[which](side)
            points = [sum((p[x] for x in ring), V()) / 4] + [V(x[0]) for x in path]
            for g, (_, rx, ry) in enumerate(path, 1):
                d = (points[min(g + 1, len(path))] - points[g - 1 if g < len(path) else g - 1]).normalized()
                ahead = d.cross(V((1, 0, 0))).normalized()
                new = [len(p) + x for x in range(4)]
                p += [points[g] + V((side * rx * a, 0, 0)) + ahead * ry * b for a, b in ((1, 1), (1, -1), (-1, -1), (-1, 1))]
                for a in range(4):
                    b = (a + 1) % 4
                    faces.append((ring[a], new[a], new[b], ring[b]) if side < 0 else (ring[b], new[b], new[a], ring[a]))
                    kind.append(2 if g == len(path) else 0)
                ring = new
            faces.append(tuple(ring) if side < 0 else tuple(ring[::-1]))
            kind.append(2)
    last = (len(rings) - 1) * n
    faces += [tuple(range(n)), tuple(last + k for k in range(n))[::-1]]
    kind += [3, 3]
    bm = bmesh.new()
    vs = [bm.verts.new(x) for x in p]
    tag, brown = bm.faces.layers.int.new("kind"), bm.faces.layers.int.new("brown")
    for f, k in zip(faces, kind):
        bm.faces.new([vs[x] for x in f])[tag] = k
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    # Brown patches: outlines in side view (y, z), cut into the skin. side: 1 or -1 for one flank, 0 for both.
    for side, outline in q["patches"]:
        area = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(outline, outline[1:] + outline[:1]))
        planes = [(V((0, *a)), V((0, b[1] - a[1], a[0] - b[0])) * (1 if area > 0 else -1)) for a, b in zip(outline, outline[1:] + outline[:1])]
        if side:
            planes.append((V((0, 0, 0)), V((-side, 0, 0))))
        inside = [f for f in bm.faces if f[tag] < 2]
        for co, no in planes:
            no.normalize()
            cut = bmesh.ops.bisect_plane(bm, geom=list({x for f in inside for x in (f, *f.edges, *f.verts)}), plane_co=co, plane_no=no, dist=.014)
            inside = [f for f in {x for x in cut["geom"] if isinstance(x, bmesh.types.BMFace)} if (f.calc_center_median() - co).dot(no) < 0]
        for f in inside:
            f[brown] = 1
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bm.normal_update()
    bm.verts.index_update()
    paint = lambda f: HOOF if f[tag] == 2 else BROWN if f[brown] else WHITE
    # All soft but hooves and ends. Where a bend is so sharp that a face would be lit from behind, its sharpest edge gets hard.
    hard = {e for e in bm.edges if len({f[tag] for f in e.link_faces}) > 1 or any(f[tag] for f in e.link_faces)}
    for _ in range(60):
        for e in bm.edges:
            e.smooth = e not in hard
        for f in bm.faces:
            f.smooth = True
        bm.faces.index_update()
        bm.faces.ensure_lookup_table()
        trial = bpy.data.meshes.new("trial")
        bm.to_mesh(trial)
        wrong = [f.index for f in trial.polygons if min(trial.corner_normals[x].vector.dot(f.normal) for x in f.loop_indices) < .12]
        bpy.data.meshes.remove(trial)
        more = {max((e for e in bm.faces[x].edges if e not in hard), key=lambda e: e.calc_face_angle(0), default=None) for x in wrong} - {None}
        if not more:
            break
        hard |= more
    soft = [tuple(v.index for v in e.verts) for e in bm.edges if e not in hard]
    m.part([v.co.copy() for v in bm.verts], [tuple(v.index for v in f.verts) for f in bm.faces], [paint(f) for f in bm.faces], soft)
    bm.free()


def fore(go=0.0, wide=.12, step=.0):
    return lambda s: [((s * .128, -.33 + go * .3, .50), .054, .066), ((s * wide, -.335 + go * .6, .33), .040, .044), ((s * wide, -.32 + go + s * step, .10), .031, .034), ((s * wide, -.345 + go + s * step, 0), .044, .056)]


def hind(go=0.0, step=.0):
    return lambda s: [((s * .138, .38 + go * .3, .52), .066, .105), ((s * .142, .60 + go * .6, .345), .036, .050), ((s * .142, .53 + go + s * step, .10), .031, .035), ((s * .142, .505 + go + s * step, 0), .044, .056)]


def lifted(s):
    """The brooch's foreleg: knee forward and high, the shin hangs back."""
    if s < 0:
        return fore(.02)(s)
    return [((s * .122, -.50, .60), .054, .068), ((s * .115, -.70, .615), .043, .050), ((s * .112, -.675, .39), .031, .034), ((s * .112, -.60, .31), .042, .054)]


# Fleece under the belly: tufts of uneven length and width, leaning back; left and right differ.
FLEECE = {-1: [(-.24, .62), (-.15, .515), (-.13, .555), (-.02, .455), (.0, .525), (.05, .495), (.08, .55), (.22, .475), (.22, .54), (.31, .53), (.32, .62)],
          1: [(-.22, .62), (-.17, .54), (-.14, .56), (-.06, .50), (-.05, .55), (.10, .450), (.10, .53), (.17, .505), (.19, .56), (.30, .50), (.31, .62)]}

BACK = [((0, -.45, .835), .190, .245), ((0, -.20, .800), .232, .250), ((0, .07, .790), .238, .240), ((0, .29, .805), .238, .245), ((0, .57, .835), .195, .215), ((0, .66, .865), .105, .125)]
POSES = {  # neck: from the head down; head: place, nod, turn to the side, colour, sweep of the horns
    "stand": dict(neck=[((0, -.675, 1.33), .084, .092), ((0, -.625, 1.17), .098, .125), ((0, -.555, 1.00), .140, .185)], head=((0, -.71, 1.41), 12, 24, (0, 1, 5), 0), fore=lifted, hind=hind(.03, .05), feet=(.0, .0),
        patches=[(0, [(.33, .93), (.40, .74), (.52, .66), (.80, .70), (.80, 1.2), (.38, 1.2)]), (1, [(.24, 1.02), (.30, .84), (.44, .80), (.50, 1.2), (.27, 1.2)]), (-1, [(-.30, .93), (-.20, .80), (-.02, .78), (.07, .88), (.0, .98), (-.20, 1.0)])], far=(.36, .64), tail=BROWN),
    "graze": dict(neck=[((0, -.985, .49), .084, .092), ((0, -.850, .605), .102, .125), ((0, -.660, .735), .145, .185)], head=((0, -1.04, .44), 56, 0, None, 48), fore=fore(-.08, .15, .07), hind=hind(.0, -.05), feet=(-.10, .0),
        patches=[(0, [(-.28, .98), (-.17, .87), (.05, .83), (.20, .90), (.27, 1.2), (-.24, 1.2)]), (1, [(-.13, .90), (-.08, .70), (.10, .66), (.17, .90), (.0, 1.0)]), (-1, [(-.02, .92), (.04, .72), (.20, .74), (.27, .94), (.10, 1.0)])], far=(-.22, .24), tail=WHITE),
    "ledge": dict(neck=[((0, -.965, 1.03), .084, .092), ((0, -.835, 1.02), .102, .125), ((0, -.665, .95), .145, .185)], head=((0, -1.03, 1.05), 50, -10, "all", 40), fore=fore(-.12, .085), hind=hind(-.08), feet=(-.12, .08),
        patches=[(0, [(-1.2, .7), (-.62, .70), (-.45, .82), (-.38, 1.3), (-1.2, 1.3)]), (1, [(-.60, .80), (-.47, .66), (-.31, .72), (-.24, .90), (-.36, 1.2), (-.60, 1.2)]), (-1, [(-.60, .84), (-.40, .76), (-.30, .88), (-.30, 1.2), (-.60, 1.2)]),
                 (0, [(-.7, -.1), (-.2, -.1), (-.2, .30), (-.44, .37), (-.7, .33)]), (0, [(.2, -.1), (.8, -.1), (.8, .27), (.5, .33), (.2, .25)])], far=None, tail=WHITE),
}


def goat(q):
    m = Model()
    skin(m, q)
    head(m, *q["head"])
    for s in (-1, 1):
        line = FLEECE[s]
        m.plate(line + [(line[-1][0], .66), (line[0][0], .66)], .028, CREAM, Matrix(((0, 0, s, s * .085), (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1))))
    spike(m, [(-.045, .60, .90), (.045, .60, .90), (.03, .57, .97), (-.03, .57, .97)], (.03, .77, 1.12), q["tail"])
    return m


def far(q):
    m = Model()
    (hx, hy, hz), nod, turn = q["head"][:3]
    a, tip = V((hx, hy, hz)), math.radians(nod)
    muzzle = a + V((math.sin(math.radians(turn)) * .36, -math.cos(tip) * .38, -math.sin(tip) * .38))
    m.beam((0, -.44, .84), (0, .62, .85), .40, .46, WHITE)
    m.beam((0, -.36, .90), a + V((0, 0, .04)), .20, .24, BROWN if q["far"] is None else WHITE, (0, 1, 0))
    if q["far"]:  # the brown patch, so that nothing changes colour at 150 m
        m.box((-.215, q["far"][0], .80), (.215, q["far"][1], 1.10), BROWN)
    spike(m, [a + V((-.11, .05, .10)), a + V((.11, .05, .10)), a + V((0, .05, -.10))], muzzle, CREAM)
    spike(m, [a + V((-.09, -.02, .10)), a + V((.09, -.02, .10)), a + V((0, .08, .10))], a + V((0, .34, .50)), HORN)
    for s in (-1, 1):
        for y, foot in ((-.33, -.34 + q["feet"][0]), (.47, .48 - q["feet"][1])):
            spike(m, [(s * .06, y - .07, .66), (s * .19, y - .07, .66), (s * .13, y + .08, .66)], (s * .13, -.62, .31) if y < 0 < s and q["fore"] is lifted else (s * .13, foot, 0), SHADE)
    return m


if __name__ == "__main__":
    assert os.environ.get("PROPS_OUT"), "set PROPS_OUT to a folder outside kitewake/props"
    for name, q in POSES.items():
        start()
        goat(q).object("goat_" + name)
        far(q).object("far_goat_" + name)
        export(f"goat_{name}.glb")
