"""Rounded plants for the new look (look-guide.md), in the places of the pointed ones. By props.
Run: PROPS_OUT=<folder> <python with bpy> plants.py

    heather, bush                 stand in for SkyKit.clump: about 1 m high and 2 m wide at size 1. Origin: ground, middle. A far model is in the file.
    tree                          stands in for SkyKit.crooked_tree: 1 m high, scaled by the game. Origin: ground, trunk. Leans to +X.
    flower_cream, _yellow, _coral single flowers, 0.3 to 0.4 m high, for one MultiMesh per kind, in drifts of 5 to 20. Origin: foot of the stem.
Material `plant` for soft_plant.gdshader. In the game UV.y runs from 0 at the foot to 1 at the tip and UV.x is 1: the plant keeps its colour.
Normals point out of the plant's middle, not off each leaf, so that it is lit as one soft body. Leaves are single sheets: show both sides,
and do not turn the normal round on the back.
"""
import math
import os
import random
import bpy
from mathutils import Vector as V

UP = V((0, 0, 1))
mix = lambda a, b, t: tuple(x + (y - x) * t for x, y in zip(a, b))
rgb = lambda h: tuple(int(h[i:i + 2], 16) / 255 for i in (1, 3, 5))


class Plant:
    def __init__(self, seed):
        self.p, self.n, self.c, self.f, self.dice = [], [], [], [], random.Random(seed)

    def add(self, points, normals, colours, faces):
        k = len(self.p)
        def turned(f):                                   # every face looks the way it is lit
            a, b, c = (points[i] for i in f)
            return f if (b - a).cross(c - a).dot(sum((normals[i] for i in f), V())) >= 0 else f[::-1]
        faces = [turned(f) for f in faces]
        self.p += points; self.n += [n.normalized() for n in normals]; self.c += colours
        self.f += [tuple(i + k for i in f) for f in faces]

    def ball(self, at, wide, high, sides, rows, colour):
        """A soft ball without its underside. colour(up): up from 0 at the foot to 1 on top."""
        turn, ps, ns, cs, fs = self.dice.uniform(0, 6), [], [], [], []
        for j in range(rows):
            b = math.radians((-28, 24, 60)[j] if rows == 3 else (-18, 42)[j] if rows == 2 else 0)
            for i in range(sides):
                a = math.tau * (i + .5 * (j % 2)) / sides + turn
                n = V((math.cos(a) * math.cos(b), math.sin(a) * math.cos(b), math.sin(b)))
                q = self.dice.uniform(.94, 1.06)
                ps.append(V(at) + V((n.x * wide * q, n.y * wide * q, n.z * high * q)))
                ns.append(n); cs.append(colour(max(0, n.z)))
        ps.append(V(at) + UP * high); ns.append(UP); cs.append(colour(1))
        for j in range(rows - 1):
            for i in range(sides):
                a, b, c, d = j * sides + i, j * sides + (i + 1) % sides, (j + 1) * sides + i, (j + 1) * sides + (i + 1) % sides
                fs += [(a, b, c), (b, d, c)] if j % 2 == 0 else [(a, d, c), (a, b, d)]
        fs += [((rows - 1) * sides + i, (rows - 1) * sides + (i + 1) % sides, rows * sides) for i in range(sides)]
        self.add(ps, ns, cs, fs)

    def small(self, foot, way, face, long, wide, colour, normal):
        """A small leaf of two triangles, broadest beyond its middle, with a blunt look from afar."""
        way = way.normalized()
        side = way.cross(face).normalized()
        foot = V(foot)
        ps = [foot, foot + way * long * .58 + side * wide / 2, foot + way * long, foot + way * long * .58 - side * wide / 2]
        self.add(ps, [normal] * 4, colour if isinstance(colour, list) else [colour] * 4, [(0, 1, 2), (0, 2, 3)])

    def leaf(self, foot, way, face, long, wide, low, top, middle, cup=.12, lit=None):
        """A round leaf or petal of five corners, its face turned to `face`, bent at the tip."""
        way = way.normalized()
        side = way.cross(face).normalized()
        up = side.cross(way)
        foot, h = V(foot), long * cup
        ps = [foot, foot + way * long * .52 + side * wide / 2 + up * h, foot + way * long * .52 - side * wide / 2 + up * h, foot + way * long + side * wide * .27, foot + way * long - side * wide * .27]
        ns = [lit] * 5 if lit else [(p - V(middle)).normalized() + up * .35 for p in ps]
        self.add(ps, ns, [low, mix(low, top, .6), mix(low, top, .6), top, top], [(0, 1, 2), (1, 3, 4), (1, 4, 2)])

    def out(self, name, material="plant", bends=None):
        """bends(up): how far it goes with the wind, 0 to 1, for up from 0 at the foot to 1 on top. Grass: up itself."""
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(self.p, [], self.f)
        mesh.polygons.foreach_set("use_smooth", [True] * len(mesh.polygons))
        mesh.normals_split_custom_set_from_vertices(self.n)
        high = max(p.z for p in self.p)
        lay = mesh.uv_layers.new(name="UVMap").data
        for l in mesh.loops:                             # glTF turns v round, so this is 0 at the foot in the game
            up = min(1.0, max(0.0, self.p[l.vertex_index].z / high))
            lay[l.index].uv = (1.0, 1.0 - (bends(up) if bends else up))
        paint = mesh.color_attributes.new("Color", "BYTE_COLOR", "CORNER")
        paint.data.foreach_set("color_srgb", [x for l in mesh.loops for x in (*self.c[l.vertex_index], 1.0)])
        mesh.color_attributes.active_color = paint
        m = bpy.data.materials.get(material) or bpy.data.materials.new(material)
        m.use_nodes, m.use_backface_culling = True, False
        b = m.node_tree.nodes["Principled BSDF"]
        b.inputs["Roughness"].default_value = 1.0
        b.inputs["Base Color"].default_value = (1, 1, 1, 1)        # the colour is in the corners
        mesh.materials.append(m)
        made = bpy.data.objects.new(name, mesh)
        bpy.context.scene.collection.objects.link(made)
        print(f"  {name}: {len(mesh.polygons)} triangles, {made.dimensions.x:.2f} x {made.dimensions.z:.2f} x {made.dimensions.y:.2f}, heads-down normals {sum(1 for n in self.n if n.length < .5)}")


def spots(p, balls, counts, lowest):
    """Places spread evenly over soft balls, leaving out what lies inside another ball."""
    for k, ((at, wide, high), n) in enumerate(zip(balls, counts)):
        made, i = 0, 0
        while made < n and i < n * 12:
            z = lowest + (1 - lowest) * ((i * .41421 + .13 * k) % 1)      # not the golden number: the turn uses that
            a = 2.39996 * i + k
            i += 1
            out = V((math.cos(a) * math.sqrt(1 - z * z), math.sin(a) * math.sqrt(1 - z * z), z))
            on = V(at) + V((out.x * wide, out.y * wide, out.z * high))
            if on.z < .03 or any(q != k and ((on.x - b[0]) / w) ** 2 + ((on.y - b[1]) / w) ** 2 + ((on.z - b[2]) / h) ** 2 < .98 for q, (b, w, h) in enumerate(balls)):
                continue
            made += 1
            yield k, on, out


BUSH = [((0, .05, .56), .50, .46), ((.52, -.12, .36), .44, .40), ((-.50, -.10, .34), .44, .40), ((.10, -.50, .30), .42, .36), ((-.20, .52, .34), .44, .38), ((.50, .46, .26), .36, .32)]
CUSHIONS = [((0, 0, .12), .60, .36), ((.62, -.10, .06), .42, .28), ((-.58, -.20, .06), .44, .28), ((.10, -.62, .04), .42, .24), ((-.10, .60, .05), .44, .26)]
GREENS = [rgb(x) for x in ("#8fb068", "#9cba66", "#a9c267", "#b4c96e", "#bccd78")]


def bush():
    p = Plant(5)
    for k, (at, wide, high) in enumerate(BUSH):
        p.ball(at, wide * .95, high * .95, 7, 3 if k == 0 else 2, lambda up: mix(rgb("#769759"), rgb("#8dad60"), up))
    for k, on, out in spots(p, BUSH, (38, 26, 26, 24, 24, 18), -.35):
        a = p.dice.uniform(0, math.tau)
        x = out.cross(V((.2, .3, 1))).normalized(); y = out.cross(x)
        way = out * p.dice.uniform(.25, .75) + (x * math.cos(a) + y * math.sin(a)) * .8 + UP * .35
        q = p.dice.uniform(.13, .17)
        p.small(on - out * .03, way, out, q, q * .72, p.dice.choice(GREENS), out + way.normalized() * .45)
    return p


def heather():
    """Low violet cushions, thick with short blossoms, paler at the tips, over a rim of green leaves."""
    p = Plant(5)
    for k, (at, wide, high) in enumerate(CUSHIONS):        # violet itself: it must read from afar, and green mixed into violet turns brown
        p.ball(at, wide, high, 7, 2, lambda up: mix(rgb("#8073a0"), rgb("#9584b2"), up))
    for k, on, out in spots(p, CUSHIONS, (52, 28, 28, 23, 23), .16):
        low, top = p.dice.choice((("#957eb3", "#c3aed3"), ("#a08aba", "#d0bfdd"), ("#8f78ae", "#baa4cf")))
        turn = p.dice.uniform(0, math.tau)
        way = out * .75 + UP * .75 + V((math.cos(turn), math.sin(turn), 0)) * .3
        face = out + V((math.cos(turn), math.sin(turn), 0)) * .9
        q = p.dice.uniform(.12, .17)
        p.small(on - out * .035, way, face, q, q * .46, [rgb(low), rgb(top), mix(rgb(top), (1, 1, 1), .18), rgb(top)], out + way.normalized() * .4)
    ring = 34
    for i in range(ring):
        a = math.tau * (i + p.dice.uniform(-.3, .3)) / ring
        flat = V((math.cos(a), math.sin(a), 0))
        reach = max((flat.dot(V((at[0], at[1], 0))) + math.sqrt(max(0, wide ** 2 - (V((at[0], at[1], 0)) - flat * flat.dot(V((at[0], at[1], 0)))).length ** 2)) for at, wide, high in CUSHIONS))
        q = p.dice.uniform(.15, .21)
        p.small(flat * (reach - .05) - UP * .01, flat * .7 + UP * p.dice.uniform(.5, 1.0), flat + UP * .4, q, q * .55, p.dice.choice(GREENS), flat + UP * .5)
    return p


def limb(p, path, sides, low, top):
    """A bent trunk or branch: path of (place, radius), open at its foot."""
    ps, ns, cs, fs = [], [], [], []
    for j, (at, r) in enumerate(path):
        way = (V(path[min(j + 1, len(path) - 1)][0]) - V(path[max(j - 1, 0)][0])).normalized()
        x = way.cross(V((.2, 1, .1))).normalized(); y = way.cross(x)
        for i in range(sides):
            a = math.tau * i / sides
            out = x * math.cos(a) + y * math.sin(a)
            ps.append(V(at) + out * r); ns.append(out); cs.append(mix(low, top, j / (len(path) - 1)))
            if j:
                k, q = (j - 1) * sides, (i + 1) % sides
                fs += [(k + i, k + q, k + sides + i), (k + q, k + sides + q, k + sides + i)]
    p.add(ps, ns, cs, fs)


CROWN = [((1.3, -.30, 4.3), 1.65, 1.25), ((-.25, .35, 4.55), 1.35, 1.05), ((2.75, -.55, 5.1), 1.45, 1.05), ((1.35, .75, 5.75), 1.50, 1.10), ((1.75, -1.15, 5.65), 1.30, .95), ((2.45, .05, 6.65), 1.25, 1.00)]


STIFF = lambda up: .16 * up * up                 # the shader bends by metres of height: a tree of 8 m would lie flat like grass


def tree(simple=False):
    """Its crown pushed over by the wind (+X), made 8 m high and exported 1 m high: the game scales it 6 to 10 times."""
    p = Plant(9)
    bark, light = rgb("#7f644b"), rgb("#a07d5a")
    trunk = [((0, 0, -1.2), .50), ((-.10, .03, .3), .40), ((-.12, .05, 1.7), .31), ((.35, -.05, 3.0), .26), ((1.3, -.25, 4.4), .17)]
    if simple:
        limb(p, [trunk[0], trunk[2], trunk[4]], 3, bark, light)
        for k, (at, wide, high) in enumerate((((1.1, 0, 4.9), 2.35, 1.75), ((1.8, -.1, 6.0), 1.6, 1.7))):
            p.ball(at, wide, high, 6, 2, lambda up: mix(rgb("#84a560"), rgb("#a9c56c"), up))
    else:
        limb(p, trunk, 6, bark, light)
        limb(p, [((-.05, .03, 2.3), .20), ((-.35, .30, 3.4), .15), ((-.30, .35, 4.4), .09)], 4, bark, light)
        limb(p, [((.40, -.08, 3.0), .19), ((1.7, -.45, 3.9), .13), ((2.7, -.55, 4.9), .08)], 4, bark, light)
        for at, wide, high in CROWN:
            p.ball(at, wide * .95, high * .95, 7, 3, lambda up: mix(rgb("#7a9c5b"), rgb("#a3c068"), up))
            k = len(p.p) - 22                            # one looks up into it: close the underside
            p.add([V(at) - UP * high * .62] + p.p[k:k + 7], [-UP * .6 + V((.1, 0, 0))] + p.n[k:k + 7], [rgb("#6f9056")] + p.c[k:k + 7], [(0, 1 + (i + 1) % 7, 1 + i) for i in range(7)])
        for k, on, out in spots(p, CROWN, (22, 21, 22, 20, 21, 24), -.55):
            a = p.dice.uniform(0, math.tau)
            x = out.cross(V((.2, .3, 1))).normalized(); y = out.cross(x)
            way = out * p.dice.uniform(.35, .75) + (x * math.cos(a) + y * math.sin(a)) * .8 + V((.35, 0, .1))
            q = p.dice.uniform(.75, 1.05)
            under = mix(rgb("#7a9c5b"), rgb("#a3c068"), max(0, out.z))          # close to what it grows on: the edge of the crown is ragged, its face calm
            tip = mix(under, p.dice.choice(GREENS), .55)
            p.small(on - out * .22, way, out, q, q * .62, [under, mix(under, tip, .6), tip, mix(under, tip, .6)], out + way.normalized() * .25)
    p.p = [q / 8 for q in p.p]
    return p


def flower(petals, high, reach, wide, open_, low, top, heart, lean, seed):
    """Rounded, slightly cupped petals on a bent stem. open_: 0 a closed cup, 1 flat."""
    p = Plant(seed)
    head = V((lean, .015, high))
    side = V((.011, 0, 0))
    green = [rgb("#86a25a")] * 2 + [rgb("#a3b968")]
    p.add([-side - UP * .05, side - UP * .05, head], [UP + side, UP - side, UP], green, [(0, 1, 2)])
    p.leaf(V((0, 0, .02)), V((-.6, -.25, .9)), V((-.5, -.3, .8)), high * .55, high * .16, rgb("#86a25a"), rgb("#a3b968"), (0, 0, 0), .15, UP)
    face = (UP + V((lean * 1.5, -.28, 0))).normalized()
    x = face.cross(V((0, 1, 0))).normalized(); y = face.cross(x)
    for i in range(petals):
        a = math.tau * (i + p.dice.uniform(-.06, .06)) / petals
        out = x * math.cos(a) + y * math.sin(a)
        way = out * open_ + face * (1 - open_)
        inner = (face * open_ - out * (1 - open_)).normalized()
        p.leaf(head + out * .012, way, inner, reach * p.dice.uniform(.93, 1.07), wide, rgb(low), rgb(top), head, -.10, (face + out * .35).normalized())
    if heart:
        ps = [head + face * .030] + [head + (x * math.cos(math.tau * i / 5) + y * math.sin(math.tau * i / 5)) * reach * .26 + face * .012 for i in range(5)]
        p.add(ps, [face] * 6, [rgb(heart)] * 6, [(0, 1 + i, 1 + (i + 1) % 5) for i in range(5)])
    return p


def far(balls, low, top, extra):
    """The same balls, only simpler and a little larger, as the leaves are missing."""
    p = Plant(5)
    for k, (at, wide, high) in enumerate(balls[:5]):
        p.ball(at, wide * extra, high * extra, 5 if k == 0 else 4, 2 if k == 0 else 1, lambda up: mix(rgb(low), rgb(top), up))
    return p


if __name__ == "__main__":
    def save(name, make):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        make()
        bpy.ops.export_scene.gltf(filepath=os.path.join(os.environ["PROPS_OUT"], name + ".glb"), export_format="GLB", export_yup=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False)
    save("heather", lambda: (heather().out("heather"), far(CUSHIONS, "#8f84a6", "#ae9cc4", 1.12).out("far_heather")))
    save("bush", lambda: (bush().out("bush"), far(BUSH, "#84a663", "#a0bc66", 1.10).out("far_bush")))
    save("tree", lambda: (tree().out("tree", bends=STIFF), tree(True).out("far_tree", bends=STIFF)))
    save("flower_cream", lambda: flower(6, .34, .105, .085, .80, "#efe6cf", "#fbf6ea", "#f2cf5b", .05, 1).out("flower_cream"))
    save("flower_yellow", lambda: flower(5, .28, .090, .090, .58, "#e6b84a", "#f2cf5b", None, .04, 2).out("flower_yellow"))
    save("flower_coral", lambda: flower(5, .40, .115, .120, .66, "#d97c62", "#e58f72", "#f2cf5b", .07, 3).out("flower_coral"))
