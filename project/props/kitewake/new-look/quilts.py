"""Patchwork quilts hung out: over Doorstep's walls (flight 24), over rails and at gables of Long Breath (25). By props.
Run: PROPS_OUT=<folder> <python with bpy> quilts.py
Origin: top, middle, on the wall, rail or pole; width along X; front to +Z in the game (here -Y). 3 cm thick with two sides: a single sheet gets striped by its own shadow when the sun is on its back.
COLOR.rgb the cloth, COLOR.a how free it is: 0 where it lies on, 1 at the hem. UV.x 0 (cloth). Faded colours; no red, no gold.
"""
import bpy, math, os, random
from mathutils import Vector
COLOURS = {"blue": "7f9bb3 a3b7c6 d9d4c6 6b86a0", "green": "8fa686 adbd9f dcd8c5 77916f", "cream": "e6dcc6 d2c5ab c3cbc9 bcae94", "lilac": "a394b4 beb1ca ddd7cf 8c7da0", "brown": "9d8069 b89d84 ddd0bb 836a56", "grey": "8f9699 aeb3b3 d8d5cb 747d83"}
# Long Breath's windows towards the harbour: a touch stronger, to hold against brown wood and snow. The green one's cloth, other patches.
WINDOW = {"blue": "6f92b3 97b1c8 d6d2c4 587b9f", "lilac": "9f8bb3 bbabcb dcd5cf 86739e"}
# half thickness of what it lies on, length in front, behind, width, patches across, patches down
THICK = .03
SHAPES = {"wall": (.22, 1.22, .62, 2.4, 6, 3, ("blue", "green", "cream", "lilac", "brown")),
          "rail": (.05, 1.25, 1.0, 1.7, 4, 3, ("blue", "lilac", "brown")),
          "gable": (.03, 1.8, 0, 1.5, 4, 4, ("green", "cream", "grey"))}


def quilt(name, thick, front, behind, wide, across, down, colours, seed, patches=None):
    d = random.Random(seed)
    tones = [[int(c[i:i + 2], 16) / 255 for i in (0, 2, 4)] for c in colours.split()]
    edge = .12
    xs = [-wide / 2, -wide / 2 + edge] + [-wide / 2 + edge + (wide - 2 * edge) * i / across for i in range(1, across)] + [wide / 2 - edge, wide / 2]
    # the way down the cloth: (y, z, how free, border?)
    way = []
    if behind:
        way += [(thick + .035, -behind + .02, 1), (thick + .055, -behind, 1), (thick + .05, -behind + edge, .88)]
        way += [(thick + .035, -behind * .45, .45), (thick + .02, -.06, .02)]
    way += [(thick * .7, .012, 0), (-thick * .7, .012, 0), (-thick - .02, -.06, .02)]
    way += [(-thick - .02 - .035 * i / down, -.06 - (front - edge - .06) * i / down, (.06 + (front - edge - .06) * i / down) / front) for i in range(1, down + 1)]
    way += [(-thick - .06, -front, 1), (-thick - .035, -front + .02, 1)]
    hems = {0, 1, len(way) - 2, len(way) - 3} if behind else {len(way) - 2, len(way) - 3}
    phase = d.uniform(0, 6)
    hand = {}                                                        # cut and sewn by hand: no seam is quite straight
    for j in range(len(way)):
        for i in range(2, len(xs) - 2):
            hand[i, j] = d.uniform(-.035, .035)
    if patches: d = random.Random(patches)
    def at(i, j):                                                    # folds that open towards the hem, the corners hang lower
        y, z, free = way[j]
        side = 1 if y > 0 else -1
        x = (xs[i] + hand.get((i, j), 0)) * (1 - .035 * free)
        fold = .075 * free * math.sin(xs[i] * 5.1 + phase) + .03 * free * math.sin(xs[i] * 11 + phase * 2)
        return Vector((x, y + side * max(-.02, fold), z - .05 * free * (abs(xs[i]) * 2 / wide) ** 3 + .015 * free * math.sin(xs[i] * 4 + phase)))
    points = [at(i, j) for j in range(len(way)) for i in range(len(xs))]
    n = len(xs)
    faces, tint, normals, free = [], [], [], []
    smooth = [Vector() for _ in points]
    quads = [(j, i, (j * n + i, (j + 1) * n + i, (j + 1) * n + i + 1, j * n + i + 1)) for j in range(len(way) - 1) for i in range(n - 1)]
    last = len(way) - 2
    turned = {last, 0} if behind else {last}                         # rows only for the turned edge: replaced by the thickness
    for j, _, q in quads:
        if j in turned: continue
        g = (points[q[1]] - points[q[0]]).cross(points[q[3]] - points[q[0]])
        for v in q: smooth[v] += g
    for i in range(n):
        smooth[(last + 1) * n + i] = smooth[last * n + i].copy()
        if behind: smooth[i] = smooth[n + i].copy()
    if smooth[(len(way) - 4) * n + 2].y > 0:                             # its front looks out, away from the wall
        quads = [(j, i, q[::-1]) for j, i, q in quads]; smooth = [-g for g in smooth]
    smooth = [g.normalized() for g in smooth]
    count = len(points)
    corners = [p + g * THICK for p, g in zip(points, smooth)] + points        # outside, inside
    sides, gap = {}, THICK
    for j, i, q in quads:
        middle = sum((points[v] for v in q), Vector()) / 4
        rim = i in (0, n - 2) or j in hems
        c = tones[3] if rim else tones[d.choice((0, 0, 0, 1, 1, 2, 3)) if d.random() < .55 else (i + j) % 2]
        k = d.uniform(.93, 1.06)
        if j in turned: continue
        c = [min(1, x * k) for x in c]
        for three in (q[:3], (q[0], q[2], q[3])):                    # both sides cut along the same diagonal, or the inside pokes through
            faces += [three, tuple(v + count for v in three[::-1])]
            for v in three:                                          # stuffed: each patch is a little round
                normals.append((smooth[v] + (points[v] - middle).normalized() * .22).normalized())
                tint += c + [way[v // n][2]]
            for v in three[::-1]:
                normals.append(-smooth[v]); tint += c + [way[v // n][2]]
            up = (points[three[1]] - points[three[0]]).cross(points[three[2]] - points[three[0]]).normalized()
            gap = min([gap] + [(corners[v] - corners[v + count]).dot(up) for v in three])
        for a, b in zip(q, q[1:] + q[:1]):
            sides[a, b] = (c, middle)
    for (a, b), (c, middle) in sides.items():
        if (b, a) in sides: continue
        faces.append((b, a, a + count, b + count))                   # the edge all round
        out = (points[b] - points[a]).cross(smooth[a] + smooth[b]).normalized()
        if out.dot((points[a] + points[b]) / 2 - middle) < 0: out = -out
        for v in (b, a, a, b):
            normals.append(out); tint += c + [way[v // n][2]]
    used = sorted({v for f in faces for v in f}); place = {v: i for i, v in enumerate(used)}
    points, faces = [corners[v] for v in used], [tuple(place[v] for v in f) for f in faces]
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(points, [], faces)
    mesh.uv_layers.new(name="UVMap").data.foreach_set("uv", [0.0, 1.0] * len(mesh.loops))
    mesh.color_attributes.new("Color", "BYTE_COLOR", "CORNER").data.foreach_set("color_srgb", tint)
    mesh.normals_split_custom_set([tuple(v) for v in normals])
    m = bpy.data.materials.new("kinds"); m.use_nodes = True; m.use_backface_culling = True
    m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (1, 1, 1, 1)
    mesh.materials.append(m)
    bpy.context.scene.collection.objects.link(bpy.data.objects.new(name, mesh))
    low = [min(v[a] for v in points) for a in range(3)]; high = [max(v[a] for v in points) for a in range(3)]
    print("QUILT", name, sum(len(f) - 2 for f in faces), "triangles, thinnest", round(gap, 3), [round(h - l, 2) for l, h in zip(low, high)])


for shape, (thick, front, behind, wide, across, down, which) in SHAPES.items():
    for k, colour in enumerate(which):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        quilt(f"quilt_{shape}_{colour}", thick, front, behind, wide, across, down, COLOURS[colour], 10 * len(shape) + k)
        bpy.ops.export_scene.gltf(filepath=os.path.join(os.environ["PROPS_OUT"], f"quilt_{shape}_{colour}.glb"), export_format="GLB", export_yup=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False)
for k, colour in enumerate(WINDOW):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    quilt(f"quilt_gable_{colour}", *SHAPES["gable"][:6], WINDOW[colour], 50, 71 + k)
    bpy.ops.export_scene.gltf(filepath=os.path.join(os.environ["PROPS_OUT"], f"quilt_gable_{colour}.glb"), export_format="GLB", export_yup=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False)
