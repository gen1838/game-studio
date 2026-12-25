"""Does a moving piece cut through anything? Loads the delivered files, moves them as the game does, and names what crosses. By props.
Run: PROPS_OUT=<folder with the files> <python with bpy> cut_check.py. Shafts sit in their hubs on purpose: see KNOWN."""
import math
import os
import sys
import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
from machines import carried

FOLDER = os.environ["PROPS_OUT"]
UP = Matrix.Rotation(math.radians(90), 4, "X")         # the game's axes into Blender's
LAY = Matrix.Rotation(math.radians(-90), 4, "X")
kept = {}


def parts(name):
    """The closed parts of a model, each as points and triangles in the game's axes."""
    if name in kept:
        return kept[name]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.path.join(FOLDER, name + ".glb"))
    ob = next(o for o in bpy.data.objects if o.type == "MESH" and not o.name.startswith("far_"))
    back = UP.inverted() @ ob.matrix_world
    pts = [back @ v.co for v in ob.data.vertices]
    key, ids = {}, []
    for p in pts:
        ids.append(key.setdefault(tuple(round(c * 2000) for c in p), len(key)))
    root = list(range(len(key)))

    def find(a):
        while root[a] != a:
            root[a] = root[root[a]]
            a = root[a]
        return a
    ob.data.calc_loop_triangles()
    tris = [tuple(t.vertices) for t in ob.data.loop_triangles]
    for a, b, c in tris:
        root[find(ids[a])] = find(ids[b])
        root[find(ids[b])] = find(ids[c])
    groups = {}
    for t in tris:
        groups.setdefault(find(ids[t[0]]), []).append(t)
    out = []
    for g in groups.values():
        used = sorted({i for t in g for i in t})
        new = {i: k for k, i in enumerate(used)}
        out.append(([pts[i] for i in used], [tuple(new[i] for i in t) for t in g]))
    kept[name] = out
    return out


def placed(name, at):
    out = []
    for points, tris in parts(name):
        q = [at @ p for p in points]
        lo = [min(p[k] for p in q) for k in range(3)]
        hi = [max(p[k] for p in q) for k in range(3)]
        out.append((BVHTree.FromPolygons(q, tris), lo, hi))
    return out


T = lambda *v: Matrix.Translation(Vector(v))
Z = lambda turns: Matrix.Rotation(turns * math.tau, 4, "Z")
YR = lambda a: Matrix.Rotation(a, 4, "Y")
Y = lambda turns: Matrix.Rotation(turns * math.tau, 4, "Y")
S = lambda k: Matrix.Diagonal((1, k, 1, 1))
sin = lambda t: math.sin(t * 1.2566)
# Each machine: the house, then its pieces with their place at time t; and the times to look at.
MACHINES = {
    "clock": ([("clock", lambda t: T(0, 0, 0)), ("clock_hand_hour", lambda t: T(0, 17.8, 3.02) @ Z(-t / 7 % 1)), ("clock_hand_minute", lambda t: T(0, 17.8, 3.2) @ Z(-t / 3 % 1)),
               ("clock_hand", lambda t: T(0, 17.8, 3.36) @ Z(-t / 60)), ("clock_great", lambda t: T(-2.155, 18.29, -3.05) @ Z(math.floor(-t / 600 * 240) / 240)), ("clock_scape", lambda t: T(-4.6, 18.9, -3.05) @ Z(math.floor(t / 120 * 48) / 48)),
               ("clock_pendulum", lambda t: T(-4.6, 20.55, -3.05) @ Z(5 / 360 * sin(t)))], [2.5 * k + 1.25 for k in range(24)]),
    "hoist": ([("hoist_house", lambda t: T(0, 0, 0)), ("hoist_wheel", lambda t: T(0, 8.45, 0) @ LAY @ Z(t / 30)), ("hoist_pinion", lambda t: T(3.2, 7.67, 0) @ LAY @ Z(-t / 10))], range(24)),
    "hoist head": ([("hoist_head", lambda t: T(0, 0, 0)), ("hoist_head_wheel", lambda t: T(0, 7, 0) @ LAY @ Z(t / 18))], range(4)),
    "belt": ([("belt_house", lambda t: T(0, 0, 0)), ("belt_pulley", lambda t: T(-13.2, 8.05, -1.3) @ Z(-.04 * t)), ("belt_jack", lambda t: T(1.6, 2.75, 0) @ Z(-.08 * t)), ("belt_drive", lambda t: T(1.6, .6, 0) @ LAY @ Z(.16 * t))]
             + [("drum_clay", lambda t, x=x, y=y, z=z: T(x, y, z)) for x in (-26.5, -24.5, -22.5) for y in (0, 3.1) for z in (-2.3, -.3)], [k * .03 for k in range(27)]),
    "furnace and bellows": ([("furnace", lambda t: T(18, 0, 0)), ("furnace_fire", lambda t: T(18, 0, 0) @ S(1 + .08 * sin(t))), ("bellows", lambda t: T(0, 0, 0)), ("bellows_lung", lambda t: T(4.2, 1, 1.2) @ S(1 + .33 * sin(t))),
                             ("bellows_lung", lambda t: T(-4.2, 1, 1.2) @ S(1 - .33 * sin(t))), ("bellows_beam", lambda t: T(0, 11, 1.2) @ Z(.05627 * sin(t)))]
                            + [("drum_clay", lambda t, x=x: T(x, 1, -3.35)) for x in (-2.3, 0, 2.3)], [k * .3125 for k in range(16)]),
    "tally": ([("tally", lambda t: T(0, 0, 0)), ("tally_drive", lambda t: T(4.548, 0, 1.124) @ Y(-1.1 * t))]
              + [p for y in (9.2, 3.9) for p in (
                  [("tally_8", lambda t, y=y, k=k: T(3.3 - 3.3 * k, y, 0) @ YR(carried(t)[0][k])) for k in range(3)]
                  + [("tally_carry", lambda t, y=y, k=k: T(2.192 - 3.3 * k, y, .4604) @ YR(carried(t)[1][k])) for k in range(2)]
                  + [("tally_cross", lambda t, y=y, k=k: T(1.108 - 3.3 * k, y, .4604) @ YR(carried(t)[2][k])) for k in range(2)])],
              [k / 16 for k in range(16)] + [9 + k / 40 for k in range(40)] + [99.3 + k / 60 for k in range(25)]),
    "copper wheel": ([("harbour_winch", lambda t: T(0, 0, 0)), ("wheel_copper", lambda t: T(0, 8, 0) @ Z(.04 * t)), ("wheel_copper_gear", lambda t: T(-7.9, 4.983, 0) @ Z(-.14 * t))], [k * .1 for k in range(12)]),
    "wooden wheel": ([("harbour_winch", lambda t: T(0, 0, 0)), ("wheel", lambda t: T(0, 8, 0) @ Z(.04 * t)), ("wheel_gear", lambda t: T(-7.9, 4.983, 0) @ Z(-.14 * t))], [k * .05 for k in range(12)]),
    "steam hammer": ([("great_bell_frame", lambda t: T(0, 0, 0)), ("great_bell", lambda t: T(0, 8, 0)), ("great_hammer", lambda t: T(5.35, 1.05, 0) @ Z(-t / 360)),
                      ("great_hammer_rod", lambda t: T(5.35 + 1.05 * math.sin(math.radians(t)), 2.1, 0))], [26 - k for k in range(27)]),
    "great bell": ([("bell_frame", lambda t: T(0, 0, 0)), ("bell", lambda t: T(0, 9.6, 0)), ("bell_clapper", lambda t: T(0, 8.3, 0) @ Z(.0585 * sin(t))), ("bell_rope", lambda t: T(3.27 * math.sin(.0585 * math.tau * sin(t)), 8.3 - 3.27 * math.cos(.0585 * math.tau * sin(t)), 0))], [0, .6, 1.25, 3.75]),
}
only = [a for a in sys.argv[1:] if a in MACHINES]
for machine, (pieces, times) in MACHINES.items():
    if only and machine not in only:
        continue
    found = {}
    for t in times:
        now = [(name, placed(name, at(t))) for name, at in pieces]
        for i in range(len(now)):
            for j in range(i + 1, len(now)):
                for a, (one, lo, hi) in enumerate(now[i][1]):
                    for b, (two, lo2, hi2) in enumerate(now[j][1]):
                        if all(lo[k] <= hi2[k] and lo2[k] <= hi[k] for k in range(3)) and one.overlap(two):
                            key = (f"{now[i][0]} [{i}] part {a}", f"{now[j][0]} [{j}] part {b}")
                            box = [round((max(lo[k], lo2[k]) + min(hi[k], hi2[k])) / 2, 2) for k in range(3)]
                            size = [round(min(hi[k], hi2[k]) - max(lo[k], lo2[k]), 2) for k in range(3)]
                            found.setdefault(key, [0, box, size])[0] += 1
    print(f"CUT {machine}: {len(times)} moments, {len(found)} pairs that cross")
    for (a, b), (n, box, size) in found.items():
        print(f"CUT    {a} x {b}: {n} moments, near {box}, shared {size}")
