"""Any model of kitewake/props in the new look (look-guide.md), made from the file the game uses today. By props.
Run: PROPS_OUT=<folder> <python with bpy> round.py name name ...

Kept: names, origins, moving parts, marks, sizes. Changed: the edges that show most are rounded, up to a third more triangles;
colours go to the guide's palette; all is one material `kinds` (UV.x says of what), also what shines. Far models keep their shape.
"""
import math
import os
import sys
from collections import defaultdict
import bpy
import bmesh
import numpy as np
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
GAME, WAITING = os.path.join(HERE, "../../../../kitewake/props"), os.path.join(HERE, "../waiting")
MORE = 1.33
TIGHT = {"shrug_kiln": 1.12, "belt_house": 1.0, "shrug_yard": 1.12, "goat_yard": 1.12, "ladle": 1.15, "tally_": 1.0, "tally": 1.12, "halfloaf_cargo_b": 1.05, "halfloaf_cargo": 1.2, "halfloaf_stall": 1.12, "halfloaf_cart": 1.04, "packed": 1.1}                      # few places left in the view
CLOTH, LEATHER, WOOD, STONE, LEAF, STRAW, PLASTER, METAL, THIN, CLAY, GLOW, RUBBLE, BLOCKS, BRICK = 0, 3, 4, 5, 6, 7, 8, 9, 10, 12, 13, 14, 15, 16
LIFT = {WOOD: 1.12, STONE: 1.03, METAL: 1.12, CLAY: 1.05, LEAF: 1.14, CLOTH: 1.05, LEATHER: 1.12, STRAW: 1.04, BRICK: 1.0}      # how much brighter today's colour gets
# Today's colour: the new one, and of what. A colour between these goes with its nearest neighbour and keeps its step in brightness.
NEW = {
    "#7c6955": ("#8b6c4f", WOOD), "#8a7358": ("#a07d5a", WOOD), "#99815f": ("#b08c64", WOOD), "#8d7860": ("#a07d5a", WOOD), "#c9b48a": ("#c2a374", WOOD), "#e8cb9e": ("#cfae80", WOOD),
    "#93805c": ("#b39a70", CLOTH), "#a18e6a": ("#bfa67c", CLOTH), "#6b5a42": ("#80694c", CLOTH), "#d9c9a0": ("#d8c69c", CLOTH), "#cbb98d": ("#cdb98a", CLOTH),
    "#c3a668": ("#c9a55c", METAL), "#d0b577": ("#d6b76f", METAL), "#9c8965": ("#a98c55", METAL), "#dbb86c": ("#dfbd6b", METAL), "#cfac60": ("#d2ac58", METAL), "#7d6540": ("#8a6c3f", METAL),
    "#af7e5d": ("#bb7f58", METAL), "#bd8b68": ("#c98f68", METAL), "#a27253": ("#a66f4d", METAL), "#5e4334": ("#6b4c3a", METAL),
    "#575352": ("#7d7a76", METAL), "#4d4a45": ("#6b6660", METAL), "#51606b": ("#5f7486", METAL), "#38352f": ("#5d4a3b", STONE),
    "#cfc7b6": ("#cbbda6", STONE), "#d5cdb9": ("#d3c8b4", STONE), "#c2b9a7": ("#bfb29c", STONE), "#c4bba6": ("#c4b8a3", STONE), "#cfc4ab": ("#cdc0a8", STONE),
    "#9cb8a3": ("#9fbea8", METAL), "#86a894": ("#8aae99", METAL), "#7ea4b8": ("#7a9bb8", WOOD), "#87adc1": ("#86a5bf", WOOD), "#557287": ("#6488a6", WOOD), "#5c798e": ("#6c90ad", WOOD),
    "#f3e2c0": ("#efe2c8", METAL), "#d2b272": ("#d9b56a", CLOTH), "#8f9596": ("#979da0", METAL), "#93a7ae": ("#9bb0b8", METAL)}
SKIN = {"worn": ("#ad8f50", METAL), "roof": ("#d6ba78", STRAW), "wall": ("#f1ede4", PLASTER)}
OWN = {"wind_flag_cloth": {"#f3e2c0": ("#f1e3c6", THIN), "#d2b272": ("#d9b56a", THIN)}, "hoist_car": {"#cdb58a": ("#cfae80", WOOD)}, "drum": {"#f3e2c0": ("#efe2c8", WOOD)}, "drum_iron": {"#f3e2c0": ("#efe2c8", WOOD)}}
# The other islands keep their own colours, a little brighter and fuller; today's colours of each, and of what. Walls and roofs as the houses there.
WOODS, IRONS = "#8a7358 #7c6955 #99815f #c9b48a", "#575352 #4d4a45 #6a6562 #5f5b59 #787370"
ISLAND = {
    "shrug_kiln": ({BRICK: "#a5694d #ad7257 #b2775b", CLAY: "#8f5a44 #b07a5c #a56f54", STONE: "#3a2a24 #35302f #423c3a", METAL: "#413d3a"}, {}),
    "shrug": ({WOOD: "#8a6d51 #755b44 #a5825f #967759", CLAY: "#c57a55 #b86d4b #d28c64 #6f3d2f #cd8661 #bf7552 #d6956f #b7613f #c77650", LEAF: "#e39238 #d0802c #ea993f #eb9a40 #d27c27 #77804a #7f9148", METAL: "#5f7f8c"}, {}),
    "pots": ({WOOD: WOODS, CLAY: "#a8614a #b16a53 #bf7a5c #c78264 #c88365 #d6a283 #deaa8b #dfab8c", METAL: IRONS, STONE: "#38352f"}, {}),
    "drum_clay": ({WOOD: "#7a5a47", CLAY: "#c57a55 #b86d4b #c98763 #b0694d #e0b08f #bd7a59 #8f5a45 #e3cdb0", METAL: IRONS}, {}),
    "belt": ({WOOD: WOODS + " #5b4336", CLAY: "#c57a55 #b86d4b #d28c64 #cf8f69 #d99a72 #a87452 #cdb698", LEATHER: "#6b4a36", STONE: "#a59a8e", METAL: IRONS + " #4d5155 #d0b577"}, {"wall": ("#e7a680", CLAY), "roof": ("#d28b66", CLAY), "worn": ("#e9b08c", CLAY)}),
    "sunday": ({WOOD: "#8d7c68 #776755 #a2917b #978671 #91806c", METAL: "#565a5e", STONE: "#54443b #614f43", LEAF: "#6f9455 #587c4b #86a763 #6a9470 #8bb086 #d98a45 #e3a55c #7f8c55", STRAW: "#a5946f #87775a", CLOTH: "#7d5b88 #c99a52 #bb8b98 #5f7b93 #866491 #d2a35b #c494a1 #68849c #c9bfa8"}, {}),
    "clock": ({WOOD: "#82735f #72644f " + WOODS, STONE: "#94938c #a5a297", METAL: IRONS + " #3b3833 #b99a58 #d0b577 #9c8965 #b98a3e #a8752f", CLAY: "#f1e6cd", CLOTH: "#93805c"}, {"wall": ("#a9a79f", STONE), "roof": ("#96989a", STONE)}),
    "ladle": ({WOOD: "#97775a #806349 #8b6d51 #4e3d30", STONE: "#96908a #8b8680 #a19b93 #827c76 #8a8d90 #777a7e #999b9c #38352f", METAL: "#5b5d61 #73757a #48494d #7fa0a8 #bf7c60 #b37055 #c98b6e #9a6a47 #8c5e3f #a87853 #cfa851 #c0993f #dab867 #7d6540 #cfac60 #d8b569 #dbb86c"}, {}),
    "furnace": ({STONE: "#aba69c #b9b4a8 #9e9a92 #c1bbae #40352f", WOOD: WOODS, METAL: IRONS}, {"wall": ("#b2a999", STONE), "roof": ("#d6805f", CLAY)}),
    "bellows": ({STONE: "#aba69c #b9b4a8 #9e9a92", WOOD: WOODS + " #9a7a5e", LEATHER: "#93613f #754a31", METAL: IRONS + " #d0b577 #af7e5d #a27253", CLOTH: "#93805c", CLAY: "#b86d4b #d28c64"}, {}),
    "sack_hanger": ({WOOD: "#987657 #a48261 #89694d", STONE: "#8d8a84", METAL: "#54565a", CLOTH: "#8f7349"}, {}),
    "sack_pennant": ({WOOD: "#89694d", CLOTH: "#5f86ad #efe2c8"}, {}),
    "sack": ({CLOTH: "#d5bb8a #c6aa75 #6d5c4a #8f7349", STONE: "#2b2a2d"}, {}),
    "nell": ({WOOD: "#987657 #a48261 #89694d", LEATHER: "#8a5f42 #a3754f", METAL: "#6f6b69 #8fa6ab", CLOTH: "#cbb68a #7f8f86"}, {}),
    "packed": ({WOOD: "#987657 #a48261 #89694d #5f4736", CLOTH: "#8f7349 #a59b86"}, {}),
    **{"halfloaf_" + k: ({WOOD: "#987657 #a48261 #89694d #5f4736", METAL: "#54565a", CLOTH: "#8f7349 #c6aa75 #d5bb8a #efe2c8 #7693a8 #b8745f #c5a264 #d7ad93 #dac296 #b2bab8", CLAY: "#b98350 #d0a068 #e3c98c #c9995c #b9805f #c99474"}, {}) for k in ("cargo", "stall", "cart")},
    "halfloaf": ({WOOD: "#987657 #a48261 #89694d #5f4736", METAL: "#54565a #6c6e73", CLOTH: "#a88a5b #8f7349 #bda06b #c6aa75 #b39662 #cdb280 #d5bb8a #c4a975 #ae925d", STRAW: "#b18a56 #be9862 #7d5c37 #d3ad66 #ddba76"}, {}),
    "longbreath": ({WOOD: "#7d5b41 #8b684a #70503a #d3a468 #c99a60 #dbb078 #b5834e #59432f #94714f #a07c58 #866546 #a98a63 #b8986f", PLASTER: "#eef3f8 #dfe8f1", STONE: "#45423f #55514d", METAL: "#6c6e73", CLOTH: "#93805c #8f7349", STRAW: "#b18a56 #be9862 #7d5c37"}, {}),
    "goat": ({WOOD: "#7d6349 #8c7053 #6d5640", METAL: "#5b5d61 #7fa0a8", CLOTH: "#b39a6c #9a8259 #ebdfbd #ddcea6 #c4b288 #c4b48e #b8a67f #beae88", STRAW: "#a98659 #8a6b46"}, {}),
}
ISLAND["potter_wheel"] = ISLAND["pots"]
# Great bell and its hammer: iron engine, brass fittings; no copper. The crate and the goose.
ISLAND["great"] = ({METAL: IRONS + " #6f6b69 #8b8683 #ad8f50 #7f6839 #8d7546 #d0b577 #c3a668 #9c8965 #dbb86c #7d6540", CLAY: "#efe6d2 #f3e2c0", WOOD: WOODS, STONE: "#38352f"}, {})
ISLAND["crate"] = ({WOOD: "#4b3b30 #4a3b31 #8a7358 #7c6955 #99815f", METAL: IRONS, STRAW: "#d8bd78", LEATHER: "#9a5f3c #3f6f73 #8a7a55 #7a4a32 #4f6a86 #a86d4a #885840 #4d7d81 #988863 #5d7894", CLOTH: "#6f4f6d #5d4160 #ead9bf #c08f3c #a97b32 #8f6a35 #4b3750 #775775 #c89744 #93805c #f2ede1 #d9d3c6"}, {})
ISLAND["tally"] = ({WOOD: WOODS, STONE: "#c2b9a7 #cfc7b6 #d5cdb9 #b3ab9b", CLOTH: "#f3e2c0 #d2b272", METAL: IRONS + " #6f6b69 #7d7875 #d0b577 #c3a668 #9c8965 #b99a58 #38352f"}, {"wall": ("#e6bd82", CLAY), "roof": ("#d6805f", CLAY)})      # as Halfloaf's tower
LAID = {"clock": RUBBLE, "far_clock": RUBBLE, "furnace": BLOCKS, "far_furnace": BLOCKS}      # large stone bodies laid in courses by the shader (so_courses), as the houses beside them
# Copper belongs to Doorstep only: Ladle's metal is dark iron, its leather a dull dark brown. Today's colour: exactly this one.
IRON = {"#575352": "#4a4d52", "#4d4a45": "#43464b", "#6a6562": "#5b5e63", "#5f5b59": "#525559", "#787370": "#6b6e72"}
TUBS = {"#b86d4b": "#4a4d52", "#d28c64": "#6b6e72", "#af7e5d": "#4a4d52", "#a27253": "#43464b", "#b78665": "#6b6e72", "#bd8b68": "#6b6e72"}
EXACT = {"furnace": (IRON, METAL), "bellows": ({**IRON, **TUBS}, METAL), "drum_iron": ({**IRON, **TUBS}, METAL), "bellows_lung": (IRON, METAL)}
HIDE = {"bellows_lung": {"#754a31": "#473d37", "#93613f": "#5a4e46"}}
MADE_FROM = {"drum_iron": "drum"}
rgb = lambda h: np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], float)
known = {}


def raised(c, kind):
    """Today's colour in the new light: brighter, a little fuller, dark iron more than the rest, never glaring."""
    k = LIFT.get(kind, 1) * (1.25 if kind == METAL and c.mean() < 110 else 1)
    mid = c.mean()
    return np.clip((mid + (c - mid) * (1.0 if kind in (STONE, PLASTER, CLAY, LEAF, BRICK) else 1.10)) * min(k, 238 / max(c.max(), 1)), 0, 246)


def newer(name, material, old):
    key = (name, material, old)
    if key not in known:
        c = rgb(old)
        island = next((v for k, v in ISLAND.items() if name.startswith(k)), None)
        skin = {**SKIN, **(island[1] if island else {})}
        if material in skin:
            new, kind = skin[material]
            known[key] = np.clip(rgb(new) * (c.mean() / 255) ** .6, 0, 255) / 255, kind
        elif material == "lamp":
            known[key] = c / 255, GLOW
        elif own := [(q, table, kind) for table, kind in (EXACT.get(name, ({}, METAL)), (HIDE.get(name, {}), LEATHER)) for q in table if abs(rgb(q) - c).max() <= 3]:
            q, table, kind = own[0]
            known[key] = rgb(table[q]) / 255, kind
        elif island:
            kind = min((((rgb(q) - c) ** 2).sum(), k) for k, qs in island[0].items() for q in qs.split())[1]
            known[key] = raised(c, kind) / 255, kind
        else:
            table = {**NEW, **OWN.get(name, {})}
            near = min(table, key=lambda q: ((rgb(q) - c) ** 2).sum())
            new, kind = table[near]
            known[key] = np.clip(rgb(new) * (1 + .7 * (c.mean() / rgb(near).mean() - 1)), 0, 255) / 255, kind
    return known[key]


def parts(mesh):
    """The closed bodies the mesh is made of: points and faces, with colour and material of each face."""
    place, keys = {}, []
    for v in mesh.vertices:
        keys.append(place.setdefault(tuple(round(x * 20000) for x in v.co), v.index))
    faces = [tuple(keys[i] for i in f.vertices) for f in mesh.polygons]
    edges = defaultdict(list)
    for k, f in enumerate(faces):
        for a, b in zip(f, f[1:] + f[:1]):
            edges[(min(a, b), max(a, b))].append(k)
    group = list(range(len(faces)))
    def top(i):
        while group[i] != i:
            group[i] = group[group[i]]; i = group[i]
        return i
    for own in edges.values():
        for k in own[1:]:
            group[top(k)] = top(own[0])
    out = defaultdict(list)
    for k in range(len(faces)):
        if len(set(faces[k])) == 3:
            out[top(k)].append(k)
    return [([faces[k] for k in own], own) for own in out.values()]


def closed(bm):
    return all(len(e.link_faces) == 2 for e in bm.edges)


def body(mesh, faces, own):
    bm = bmesh.new()
    tag = bm.faces.layers.int.new("tag")
    vs = {}
    for f, k in zip(faces, own):
        try:
            bm.faces.new([vs.get(i) or vs.setdefault(i, bm.verts.new(mesh.vertices[i].co)) for i in f])[tag] = k
        except ValueError:                                              # the same face twice: leave this part alone
            pass
    bm.normal_update()
    return bm


def rounded(bm, big):
    """The part with rounded edges, how much that shows, and what it costs. Or None."""
    if len(bm.faces) < 8 or not closed(bm):
        return None
    volume, area = bm.calc_volume(), sum(f.calc_area() for f in bm.faces)
    if volume <= 0:
        return None
    wide = min(.17 * 4 * volume / area, big)
    if wide < .012:                                                        # ropes and wires are round enough
        return None
    new = bm.copy()
    tag = new.faces.layers.int["tag"]
    sharp = [e for e in new.edges if len(e.link_faces) == 2 and e.calc_face_angle_signed(0) > math.radians(38)]
    if not sharp:
        new.free(); return None
    longest = max(e.calc_length() for e in sharp)
    sharp = [e for e in sharp if e.calc_length() > longest * .3]
    shows = sum(e.calc_length() for e in sharp) * wide
    flat = [e for e in new.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) < .004 and e.link_faces[0][tag] != -1]
    before = len(bm.faces)
    bmesh.ops.bevel(new, geom=sharp, offset=wide, segments=1, affect="EDGES", clamp_overlap=True, material=-1)
    bmesh.ops.triangulate(new, faces=new.faces)
    bmesh.ops.remove_doubles(new, verts=new.verts, dist=.0012)              # no slivers
    bmesh.ops.dissolve_degenerate(new, dist=1e-4, edges=new.edges)
    bmesh.ops.triangulate(new, faces=new.faces)
    new.normal_update()
    box = lambda b: np.array([(min(v.co[i] for v in b.verts), max(v.co[i] for v in b.verts)) for i in range(3)])
    a, b = box(bm), box(new)
    if not closed(new) or not .8 * volume < new.calc_volume() < 1.02 * volume or (b[:, 0] < a[:, 0] - .002).any() or (b[:, 1] > a[:, 1] + .002).any():
        new.free(); return None
    return new, shows, len(new.faces) - before


def remake(o, name, spare):
    """Gives the object its new mesh. spare: triangles that may be added."""
    mesh = o.data
    paint = mesh.color_attributes[0]
    slot = [m.name.split(".")[0] for m in mesh.materials]
    def colour(k):
        f = mesh.polygons[k]
        i = f.loop_indices[0] if paint.domain == "CORNER" else f.vertices[0]
        h = "#%02x%02x%02x" % tuple(round(x * 255) for x in paint.data[i].color_srgb[:3])
        return newer(name, slot[f.material_index], h)
    big = .05 if max(o.dimensions) < 6 else .09
    bodies = [body(mesh, *p) for p in parts(mesh)]
    if spare > 0:
        ways = [(i, rounded(b, big)) for i, b in enumerate(bodies)]
        ways = sorted([(w[1] / max(w[2], 1), i, w) for i, w in ways if w], key=lambda q: -q[0])
        for _, i, (new, _, cost) in ways:
            if cost <= spare:
                spare -= cost
                bodies[i].free(); bodies[i] = new
            else:
                new.free()
    points, tris, paints, normals, kinds, alongs, worn = [], [], [], [], [], [], []
    for bm in bodies:
        low, high = (Vector([f(v.co[i] for v in bm.verts) for i in range(3)]) for f in (min, max))
        centre, reach = (low + high) / 2, max((high - low).length / 2, 1e-6)
        laid = LAID.get(o.name) if high.z - low.z > 1.6 and max(high.x - low.x, high.y - low.y) > 2.4 else BLOCKS if LAID.get(o.name) == RUBBLE and high.z - low.z > 4 else None      # its corner posts: squared stones
        tag = bm.faces.layers.int["tag"]
        bm.normal_update(); bm.verts.index_update()
        start = len(points)
        points += [tuple(v.co) for v in bm.verts]
        for f in bm.faces:
            c, kind = colour(f[tag])
            limit = math.cos(math.radians(74 if kind in (CLOTH, LEAF, CLAY, BRICK) else 55))      # sacks, fruit and pots are soft all round
            tris.append([v.index + start for v in f.verts]); paints.append(c)
            courses = laid if kind == STONE and abs(f.normal.z) < .6 else None
            kinds.append(courses or kind)
            worn.append(name == "great_bell" and slot[mesh.polygons[f[tag]].material_index] == "worn")
            side = abs(f.normal.x) > abs(f.normal.y)
            if kind == BRICK:                                            # brick: round the kiln, or straight across its door
                alongs += round_about(f) if abs(f.normal.z) < .95 else [0, 0, 0]
            else:
                alongs += [v.co.y + 3.7 if side else v.co.x if courses else 0 for v in f.verts] if courses else [0, 0, 0]
            for v in f.verts:                                            # large faces keep their own light, the rounding carries the change
                n = Vector()
                for g in v.link_faces:
                    if g.normal.dot(f.normal) > limit:
                        n += g.normal * g.calc_area()
                n = (n if n.length > 1e-9 else f.normal).normalized()
                if kind == METAL:                                        # beaten, a little domed: a flat plate too gets one soft light and a darker edge
                    out = (v.co - centre) / reach
                    n = (n + (out - n * out.dot(n)) * .40).normalized()
                normals.append(tuple(n))
        bm.free()
    corners = [c for c in paints for _ in range(3)]
    if name == "shrug_kiln":
        soot(corners, points, tris, kinds)
    if name == "shrug_kiln_fire":                                            # bright at the coals, dim under the arch
        for k, t in enumerate(tris):
            for j, i in enumerate(t):
                x, y, z = points[i]
                door = y < -4 and abs(x) < .75
                q = min(1, max(0, (z - (1.1 if door else .2)) / (1.0 if door else .75)))
                corners[k * 3 + j] = np.array([.93, .66, .38]) * (1 - q) + np.array([.56, .27, .16]) * q
    if any(worn):
        patina(mesh, corners, points, tris, worn)
    new = bpy.data.meshes.new(mesh.name)
    new.from_pydata(points, [], tris)
    def material(called):
        m = bpy.data.materials.get(called) or bpy.data.materials.new(called)
        m.use_nodes = m.use_backface_culling = True
        n = m.node_tree.nodes["Principled BSDF"]
        n.inputs["Base Color"].default_value, n.inputs["Roughness"].default_value = (1, 1, 1, 1), 1.0
        return m
    new.materials.append(material("kinds"))
    new.uv_layers.new(name="UVMap").data.foreach_set("uv", [x for i, k in enumerate(kinds) for j in range(3) for x in (float(k), 1.0 - alongs[i * 3 + j])])
    lay = new.color_attributes.new("Color", "BYTE_COLOR", "CORNER")
    lay.data.foreach_set("color_srgb", [x for c in corners for x in (*c, 1.0)])
    new.color_attributes.active_color = lay
    new.polygons.foreach_set("use_smooth", [True] * len(tris))
    new.normals_split_custom_set(normals)
    o.data = new
    return len(tris)


def round_about(f):
    """Metres along a round wall for each corner of a face, at one radius for the whole face, so that joints stand upright."""
    middle = f.calc_center_median()
    if middle.y < -4.1 and abs(middle.x) < .75 and middle.z < 1.5 and abs(f.normal.x) < .02:
        return [v.co.x for v in f.verts]
    far_ = [math.hypot(v.co.x, v.co.y) for v in f.verts]
    q, about = (max(far_) + min(far_)) / 2, math.atan2(middle.x, -middle.y)
    return [q * (about + (math.atan2(v.co.x, -v.co.y) - about + math.pi) % math.tau - math.pi) for v in f.verts]


PLASTER_LEFT = ((-32, 1.75, 1.0, .85), (28, 1.9, .75, .70), (36, 4.7, 1.0, .95), (-52, 4.0, .95, .60), (16, 6.45, .75, .60), (-22, 6.35, .70, .45), (30, 11.0, .40, .7),
                (100, 2.0, 1.1, .7), (150, 4.6, 1.0, .9), (-150, 2.2, 1.0, .6), (-110, 5.0, .9, .8))      # degrees from the door, height, how far it reaches
DARKER = ((-68, 4.5, 1.6, 1.0), (52, 1.1, 1.5, .8), (4, 7.6, 1.0, .9), (-8, 4.3, 1.1, .6), (175, 4.0, 2.0, 1.2))


def soot(colours, points, tris, kinds):
    """The kiln: soot at the mouth, in tongues that run down; bricks not all fired alike; plaster left in places, which the shader breaks up over the bricks (kind 16)."""
    def near(spots, a, r, z):
        return max(math.exp(-(((a - math.radians(d) + math.pi) % math.tau - math.pi) * r / w) ** 2 - ((z - up) / h) ** 2) for d, up, w, h in spots)
    for k, t in enumerate(tris):
        for j, i in enumerate(t):
            x, y, z = points[i]
            a, r = math.atan2(x, -y), math.hypot(x, y)
            c = colours[k * 3 + j] * (1 + .06 * math.sin(3 * a + z * 1.1) + .05 * math.sin(5 * a - z * 2.1))
            if kinds[k] == BRICK:
                c = c * (1 - .30 * near(DARKER, a, r, z))
                if colours[k * 3 + j][0] < .67 and not (z < 2.4 and r * abs(a) < 1.0):      # none on the bands and the door
                    c = c + (np.array([.80, .665, .52]) - c) * min(1, 1.15 * near(PLASTER_LEFT, a, r, z))
            low = 10.0 + .8 * math.sin(3 * a + .7) + .5 * math.sin(7 * a)
            q = min(1, max(0, (z - low) / 2.2))
            hole = max(0, 1 - math.hypot(min(abs((a - math.radians(d) + math.pi) % math.tau - math.pi) for d in (-48, -108, 180, 108, 48)) * r / .8, (z - 1.25) / .8)) if r > 4 else 0
            q = max(q * q * (3 - 2 * q) * .85, hole * .6)
            colours[k * 3 + j] = np.clip(c + (np.array([.25, .205, .185]) - c) * q, 0, 1)


def as_is(o):
    """A bird is not of the world's look: its body and poses stay as they are, with the colours of today and a name the look can find."""
    for i in range(len(o.data.materials)):
        m = bpy.data.materials.get("toon") or bpy.data.materials.new("toon")
        m.use_nodes = m.use_backface_culling = True
        n = m.node_tree.nodes["Principled BSDF"]
        n.inputs["Base Color"].default_value, n.inputs["Roughness"].default_value = (1, 1, 1, 1), 1.0
        o.data.materials[i] = m
    return len(o.data.polygons)


def patina(mesh, colours, points, tris, worn):
    """The great bell's picture (bronze, green runs), taken into the corners: a soft mean round each point."""
    image = next(i for i in bpy.data.images if i.size[0] > 8)
    w, h = image.size
    px = np.array(image.pixels[:]).reshape(h, w, -1)[:, :, :3]
    low, high = min(p[2] for p in points), 5.1
    for k, t in enumerate(tris):
        if worn[k]:
            for j, i in enumerate(t):
                x, y, z = points[i]
                a, b = int((math.atan2(y, x) / math.tau % 1) * w), int(np.clip((z - low) / high, 0, .999) * h)
                q = max(2, w // 60)
                c = px[max(0, b - q):b + q + 1][:, np.arange(a - q, a + q + 1) % w].reshape(-1, 3).mean(0)
                colours[k * 3 + j] = np.clip((c.mean() + (c - c.mean()) * 1.15) * 1.18, 0, .95)


def shape():
    """Names, places and size, to compare."""
    out = {}
    for o in bpy.data.objects:
        box = [round(x, 2) for i in range(3) for x in (min(v.co[i] for v in o.data.vertices), max(v.co[i] for v in o.data.vertices))] if o.type == "MESH" else []
        out[o.name] = (o.parent.name if o.parent else "", [round(x, 4) for r in o.matrix_world for x in r], box)
    return out


if __name__ == "__main__":
    out = os.environ["PROPS_OUT"]
    for name in sys.argv[1:]:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=next(p for p in (os.path.join(q, MADE_FROM.get(name, name) + ".glb") for q in (os.environ.get("SOURCE", ""), GAME, WAITING)) if os.path.exists(p)))
        if name in MADE_FROM:
            for o in bpy.data.objects:
                o.name = o.name.replace(MADE_FROM[name], name)
        old = shape()
        report = []
        for o in [o for o in bpy.data.objects if o.type == "MESH"]:
            before = len(o.data.polygons)
            if o.name == "goose" or o.name.startswith("pose_"):
                report.append(f"{o.name} {as_is(o)}")
                continue
            spare = 0 if o.name.startswith("far_") or name in ("rope_coil", "bell_rope", "hoist_rope") else int(before * next((v for k, v in TIGHT.items() if name.startswith(k)), MORE)) - before
            report.append(f"{o.name} {before}>{remake(o, name, spare)}")
        for m in list(bpy.data.materials):
            if m.users == 0:
                bpy.data.materials.remove(m)
        off = []
        for k, (parent, at, box) in shape().items():
            if (parent, at) != old[k][:2] or any(abs(a - b) > .035 for a, b in zip(box, old[k][2])):
                off.append(f"{k} {max(abs(a - b) for a, b in zip(box, old[k][2])):.3f} m")
        bpy.ops.export_scene.gltf(filepath=os.path.join(out, name + ".glb"), export_format="GLB", export_yup=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False, export_extras=True)
        print("DONE", name, "; ".join(report), "MOVED " + ",".join(off) if off else "")
