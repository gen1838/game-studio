"""Rounded plants for the new look (look-guide.md), in the places of the pointed ones. By props.
Run: PROPS_OUT=<folder> <python with bpy> plants.py

    heather, bush                 stand in for SkyKit.clump: about 1 m high and 2 m wide at size 1. Origin: ground, middle. A far model is in the file.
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

    def mound(self, at, wide, high, sides, rows, low, top, lump=.09):
        """A lumpy dome without a floor."""
        turn, ps, ns, cs, fs = self.dice.uniform(0, 6), [], [], [], []
        for j in range(rows):
            b = math.radians(-8 + 98 * (j / rows) ** .9)
            for i in range(sides):
                a = math.tau * (i + .5 * (j % 2)) / sides + turn
                q = 1 + lump * math.sin(3 * a + 1.7 * j)
                ps.append(V(at) + V((math.cos(a) * math.cos(b) * wide * q, math.sin(a) * math.cos(b) * wide * q, max(math.sin(b), 0) * high * q - (.12 if j == 0 else 0))))
                ns.append(V((math.cos(a) * math.cos(b), math.sin(a) * math.cos(b), math.sin(b) + .25)))
                cs.append(mix(low, top, (j / rows) ** 1.2))
        ps.append(V(at) + UP * high); ns.append(UP); cs.append(top)
        for j in range(rows - 1):
            for i in range(sides):
                a, b, c, d = j * sides + i, j * sides + (i + 1) % sides, (j + 1) * sides + i, (j + 1) * sides + (i + 1) % sides
                fs += [(a, b, c), (b, d, c)] if j % 2 == 0 else [(a, d, c), (a, b, d)]
        last = (rows - 1) * sides
        fs += [(last + i, last + (i + 1) % sides, rows * sides) for i in range(sides)]
        self.add(ps, ns, cs, fs)

    def ear(self, foot, way, long, wide, low, top):
        """A blossom: a slim drop of three sides, round in its light. Open below."""
        way = way.normalized()
        x = way.cross(V((.3, 1, 0))).normalized(); y = way.cross(x)
        ps, ns, cs = [], [], []
        for t, r in ((.0, .6), (.55, 1.0)):
            for i in range(3):
                a = math.tau * (i + t) / 3
                out = x * math.cos(a) + y * math.sin(a)
                ps.append(V(foot) + way * long * t + out * wide * r); ns.append(out + UP * .5); cs.append(mix(low, top, t))
        ps.append(V(foot) + way * long); ns.append(way + UP * .3); cs.append(top)
        self.add(ps, ns, cs, [f for i in range(3) for f in ((i, (i + 1) % 3, i + 3), ((i + 1) % 3, (i + 1) % 3 + 3, i + 3), (i + 3, (i + 1) % 3 + 3, 6))])

    def leaf(self, foot, way, face, long, wide, low, top, middle, cup=.12, lit=None):
        """A round leaf or petal of five corners, its face turned to `face`, bent at the tip."""
        way = way.normalized()
        side = way.cross(face).normalized()
        up = side.cross(way)
        foot, h = V(foot), long * cup
        ps = [foot, foot + way * long * .52 + side * wide / 2 + up * h, foot + way * long * .52 - side * wide / 2 + up * h, foot + way * long + side * wide * .27, foot + way * long - side * wide * .27]
        ns = [lit] * 5 if lit else [(p - V(middle)).normalized() + up * .35 for p in ps]
        self.add(ps, ns, [low, mix(low, top, .6), mix(low, top, .6), top, top], [(0, 1, 2), (1, 3, 4), (1, 4, 2)])

    def out(self, name, material="plant"):
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(self.p, [], self.f)
        mesh.polygons.foreach_set("use_smooth", [True] * len(mesh.polygons))
        mesh.normals_split_custom_set_from_vertices(self.n)
        high = max(p.z for p in self.p)
        lay = mesh.uv_layers.new(name="UVMap").data
        for l in mesh.loops:                             # glTF turns v round, so this is 0 at the foot in the game
            lay[l.index].uv = (1.0, 1.0 - max(0.0, self.p[l.vertex_index].z / high))
        paint = mesh.color_attributes.new("Color", "BYTE_COLOR", "CORNER")
        paint.data.foreach_set("color_srgb", [x for l in mesh.loops for x in (*self.c[l.vertex_index], 1.0)])
        mesh.color_attributes.active_color = paint
        m = bpy.data.materials.get(material) or bpy.data.materials.new(material)
        m.use_nodes, m.use_backface_culling = True, False
        b = m.node_tree.nodes["Principled BSDF"]
        b.inputs["Roughness"].default_value = 1.0
        mesh.materials.append(m)
        made = bpy.data.objects.new(name, mesh)
        bpy.context.scene.collection.objects.link(made)
        print(f"  {name}: {len(mesh.polygons)} triangles, {made.dimensions.x:.2f} x {made.dimensions.z:.2f} x {made.dimensions.y:.2f}, heads-down normals {sum(1 for n in self.n if n.length < .5)}")


def shingles(p, lumps, colours, core):
    """Leaves laid over soft lumps like tiles, tips outwards, so that only the outline is leafy and no bald body shows."""
    for at, wide, high, count, long in lumps:
        at = V(at)
        p.mound(at, wide * .76, high * .78, 6, 2, rgb(core), rgb(core), 0)
        for i in range(count):
            a = 2.39996 * i + at.x * 3
            up = (i + .5) / count                        # 0 at the rim, 1 on top
            b = math.asin(min(.98, .02 + up * .96))
            out = V((math.cos(a) * math.cos(b), math.sin(a) * math.cos(b), math.sin(b)))
            on = at + V((out.x * wide, out.y * wide, out.z * high)) * .84
            flat = V((math.cos(a), math.sin(a), 0))
            way = out * .55 + flat * .5 * up + UP * (.75 * (1 - up) + .15)
            q = long * p.dice.uniform(.85, 1.15)
            low, top = colours[p.dice.randrange(len(colours))]
            p.leaf(on - way.normalized() * q * .28, way, out + UP * .3, q, q * .72, rgb(low), rgb(top), at + UP * high * .1)


GREENS = [("#86ab68", "#a9c267"), ("#7fa160", "#9fbb62"), ("#8bad62", "#b7c96f")]


def bush():
    p = Plant(5)
    shingles(p, [((0, 0, .04), .74, .90, 32, .36), ((.60, -.28, 0), .52, .58, 17, .32), ((-.52, -.42, 0), .50, .52, 15, .32)], GREENS, "#7b9a58")
    return p


def heather():
    p = Plant(5)
    shingles(p, [((0, 0, 0), .80, .40, 17, .34), ((.62, -.30, 0), .42, .28, 7, .30)], [("#7d9a5c", "#94ab63"), ("#86a062", "#a3b56c")], "#75905a")
    for i in range(20):                                   # a fan of slim ears, thick in the middle
        a, r = 2.39996 * i, math.sqrt((i + .4) / 20)
        flat = V((math.cos(a), math.sin(a), 0))
        foot = flat * r * .72 + V((.16 * (1 if math.cos(a) > 0 else 0), -.06, .30 * (1 - .55 * r * r)))
        way = UP + flat * (.12 + .62 * r) + V((p.dice.uniform(-.1, .1), p.dice.uniform(-.1, .1), 0))
        low, top = p.dice.choice((("#8f78ae", "#b7a0cc"), ("#9780b3", "#c3aed3"), ("#8a74a8", "#ab93c4")))
        p.ear(foot, way, p.dice.uniform(.46, .62), p.dice.uniform(.066, .082), rgb(low), rgb(top))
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


def far(low, top):
    p = Plant(5)
    p.mound((0, 0, 0), 1.0, .85, 6, 2, rgb(low), rgb(top))
    return p


if __name__ == "__main__":
    def save(name, make):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        make()
        bpy.ops.export_scene.gltf(filepath=os.path.join(os.environ["PROPS_OUT"], name + ".glb"), export_format="GLB", export_yup=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False)
    save("heather", lambda: (heather().out("heather"), far("#8a9f66", "#a795b4").out("far_heather")))
    save("bush", lambda: (bush().out("bush"), far("#86a764", "#a5bf67").out("far_bush")))
    save("flower_cream", lambda: flower(6, .34, .105, .085, .80, "#efe6cf", "#fbf6ea", "#f2cf5b", .05, 1).out("flower_cream"))
    save("flower_yellow", lambda: flower(5, .28, .090, .090, .58, "#e6b84a", "#f2cf5b", None, .04, 2).out("flower_yellow"))
    save("flower_coral", lambda: flower(5, .40, .115, .120, .66, "#d97c62", "#e58f72", "#f2cf5b", .07, 3).out("flower_coral"))
