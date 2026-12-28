"""The hive, the beehive and the small things beside Doorstep's street in the new look (look-guide.md). By props.
Run: PROPS_OUT=<folder> <python with bpy> things.py

Shapes, names, origins and directions stay as in kitewake/props; only this changes: every bent edge is rounded, colours come from the
guide's palette without painted light, and the material's name tells the shader what it is (wood, metal, cloth). Far models as before.
"""
import math
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../../kitewake/props/make"))
import bpy
import bmesh
import house_things as old
from kit import *

ROUND = {"hive": .018 * 1.63, "beehive": .018, "barrel": .010, "woodpile": .0, "rope_coil": .0}      # half of what the edge loses, m


def newer(colour):
    """An old colour in the new palette, and what it is made of."""
    h = colour.rpartition(":")[2][:7]
    r, g, b = (int(h[i:i + 2], 16) for i in (1, 3, 5))
    near = lambda c: sum((x - int(c[i:i + 2], 16)) ** 2 for x, i in zip((r, g, b), (1, 3, 5)))
    if b > r + 20:
        return ("#7a9bb8" if near(HIVE) < 60 else "#86a5bf"), "wood"
    if near(IRON) < 200:
        return "#8d8a86", "metal"
    if h in (ROPE, other(ROPE, 7), other(ROPE, 8)):
        return ("#b39a70" if near(ROPE) < 60 else "#bfa67c"), "cloth"
    if max(r, g, b) < 75:
        return "#5d4a3b", "wood"                                      # holes: dark, not black
    light = (r + g + b) / 3
    return ("#cfae80" if light > 165 else "#b8946a" if light > 128 else "#a07d5a" if light > 104 else "#8d6e50"), "wood"


def island(make):
    """The islands' hive is the beehive at 1.63 times its size."""
    m = make()
    m.parts = [([q * 1.63 for q in part[0]], *part[1:]) for part in m.parts]
    return m


def soft(model, name, wide):
    """All parts as one mesh, edges rounded by one flat each, whose light runs over from side to side."""
    whole = bmesh.new()
    paint = whole.loops.layers.color.new("Color")
    kinds = []
    for points, faces, colours, smooth, _ in model.parts:
        bm = bmesh.new()
        tag = bm.faces.layers.int.new("tag")
        vs = [bm.verts.new(p) for p in points]
        shades = [newer(c) for c in colours]
        for k, f in enumerate(faces):
            bm.faces.new([vs[i] for i in f])[tag] = k
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
        bm.normal_update()
        small = min(max(v.co[i] for v in bm.verts) - min(v.co[i] for v in bm.verts) for i in range(3))
        w = min(wide, small * .22) if small > wide * 5.2 or name == "barrel" else 0       # legs and holes are too small to show it
        if w > .002:
            sharp = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > math.radians(38)]
            bmesh.ops.bevel(bm, geom=sharp, offset=w, segments=1, affect="EDGES", clamp_overlap=True, material=-1)
        bmesh.ops.triangulate(bm, faces=bm.faces)
        table = {v: whole.verts.new(v.co) for v in bm.verts}
        for f in bm.faces:
            colour, kind = shades[min(max(f[tag], 0), len(shades) - 1)]
            if kind not in kinds:
                kinds.append(kind)
            new = whole.faces.new([table[v] for v in f.verts])
            new.material_index, new.smooth = kinds.index(kind), True
            for l in new.loops:
                l[paint] = (*(int(colour[i:i + 2], 16) / 255 for i in (1, 3, 5)), 1)
        bm.free()
    whole.normal_update()
    for e in whole.edges:
        e.smooth = len(e.link_faces) == 2 and e.calc_face_angle(0) < math.radians(58 if wide else 40)
    mesh = bpy.data.meshes.new(name)
    whole.to_mesh(mesh); whole.free()
    colours = [tuple(x.color_srgb) for x in mesh.color_attributes["Color"].data]
    mesh.color_attributes.remove(mesh.color_attributes["Color"])
    c = mesh.color_attributes.new("Color", "BYTE_COLOR", "CORNER")
    c.data.foreach_set("color_srgb", [x for q in colours for x in q])
    mesh.color_attributes.active_color = c
    for kind in kinds:
        m = bpy.data.materials.get(kind) or bpy.data.materials.new(kind)
        m.use_nodes = m.use_backface_culling = True
        m.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 1.0
        m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (1, 1, 1, 1)
        mesh.materials.append(m)
    made = bpy.data.objects.new(name, mesh)
    if wide:                                                          # the big flat faces keep their own light, the rounding carries the change
        bpy.context.scene.collection.objects.link(made)
        bpy.context.view_layer.objects.active = made
        mod = made.modifiers.new("n", "WEIGHTED_NORMAL"); mod.keep_sharp = True; mod.weight = 100
        bpy.ops.object.modifier_apply(modifier="n")
    else:
        bpy.context.scene.collection.objects.link(made)
    print(f"  {name}: {len(made.data.polygons)} triangles, {made.dimensions.x:.2f} x {made.dimensions.z:.2f} x {made.dimensions.y:.2f}, {', '.join(kinds)}")


if __name__ == "__main__":
    for name, near, distant in (("hive", lambda: island(old.hive), lambda: island(old.far_hive)), ("beehive", old.hive, old.far_hive), ("barrel", old.barrel, old.far_barrel), ("woodpile", old.woodpile, old.far_woodpile), ("rope_coil", old.coil, old.far_coil)):
        start()
        soft(near(), name, ROUND[name])
        soft(distant(), "far_" + name, 0)
        export(name + ".glb")
