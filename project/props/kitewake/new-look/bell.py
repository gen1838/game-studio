"""The great bell in the new look, after the approved drawing new-designs/halfloaf-bell-tower.jpeg. By props.
Run: PROPS_OUT=<folder> <python with bpy> bell.py      (makes great_bell.glb; round.py no longer does)
great_bell.glb: for Halfloaf's tower, its clapper hangs free. great_bell_tied.glb: for flight 21, the clapper wrapped in
sacking and tied to one side, as people do when they move a bell: it must not sound before Maud's one stroke in the harbour.
Seen from 15 m through all of flight 21, so: round outline, bronze and green runs in the corners' colours, no picture.
Origin: top of the ring. 5.36 m wide, 5.80 high. UV.x 9 (metal), 0 (cloth, rope).
"""
import bpy, math, os, random
from mathutils import Matrix, Vector
SIDES, DARK, BRONZE, LIGHT, GREEN, INSIDE = 48, (.31, .262, .15), (.475, .41, .225), (.64, .55, .31), (.36, .53, .45), (.37, .305, .20)
# (radius, height) of the outside. The mouldings stand 5 cm proud.
DOME = [(.40, -.66), (.74, -.71), (1.10, -.83), (1.36, -1.00), (1.55, -1.20), (1.66, -1.42)]
WAIST = [(1.72, -2.12), (1.735, -2.36), (1.755, -2.62), (1.785, -2.90), (1.825, -3.18), (1.875, -3.46), (1.935, -3.74), (2.00, -4.00), (2.06, -4.26)]
LIP = [(2.17, -4.92), (2.27, -5.04), (2.41, -5.18), (2.55, -5.33), (2.65, -5.47)]
IN = [(2.36, -5.78), (2.08, -5.10), (1.83, -4.50), (1.60, -3.40), (1.42, -2.10), (1.20, -1.45), (.70, -1.15)]
UPPER, LOWER = (-1.52, -2.04), (-4.34, -4.81)                         # the two bands of ornament


def moulding(r, top, r2, foot, proud=.055):
    m = (top + foot) / 2
    return [(r, top), ((r + r2) / 2 + proud, m + .012), ((r + r2) / 2 + proud, m - .012), (r2, foot)]


OUT = DOME + moulding(1.675, -1.445, 1.68, -1.525) + [(1.70, -1.78)] + moulding(1.715, -2.035, 1.72, -2.105)[:-1] + WAIST \
    + moulding(2.075, -4.275, 2.085, -4.355) + [(2.115, -4.57)] + moulding(2.145, -4.795, 2.16, -4.885) + LIP \
    + [(2.675, -5.555), (2.68, -5.62), (2.655, -5.66), (2.675, -5.70), (2.66, -5.77), (2.60, -5.80)]
wide_at = lambda z: next(a[0] + (b[0] - a[0]) * (a[1] - z) / max(1e-6, a[1] - b[1]) for a, b in zip(OUT, OUT[1:]) if a[1] >= z >= b[1]) if -5.8 < z < -.66 else .4
mix = lambda a, b, t: tuple(x + (y - x) * t for x, y in zip(a, b))
clamp = lambda x: max(0.0, min(1.0, x))


def waves(seed, lowest, count):
    d = random.Random(seed)
    w = [(d.randint(lowest, lowest * 3), d.uniform(0, 7), d.uniform(.5, 1)) for _ in range(count)]
    return lambda a: sum(h * math.sin(k * a + p) for k, p, h in w) / sum(h for _, _, h in w)


where, length, cloud, tilt = waves(3, 5, 5), waves(8, 4, 4), waves(5, 2, 4), waves(6, 1, 3)


def bronze(a, z, r):
    """Old bronze: cloudy, dark in the corners, bright where hands and weather rub; green runs down from under the bands."""
    c = mix(BRONZE, DARK, clamp(.30 + .55 * cloud(a + z * .35) * tilt(z * 1.7 + a)))
    c = mix(c, GREEN, .22 * clamp(.5 + cloud(a * 2 + z)))
    for top, far in ((-2.10, 2.1), (-4.885, .95), (-1.53, .55), (-.74, .85)):
        down = (top - z) / (far * (.62 + .55 * length(a * 1.0 + top)))
        if 0 <= down < 1:
            c = mix(c, GREEN, clamp((where(a + top * 3) + .06) * 2.1) * (1 - down) ** 1.1 * .85)
    for z0, z1 in (UPPER, LOWER):                                      # the ground of the ornament is darker, with green in it
        if z1 - .01 < z < z0 + .01:
            c = mix(mix(c, DARK, .45), GREEN, .22 + .25 * clamp(where(a * 1.0 + 2)))
    if r - wide_at(max(-5.79, z)) > -.001 and any(abs(z - m) < .034 for m in (-1.485, -2.07, -4.315, -4.84)) or -5.72 < z < -5.60:
        c = mix(c, LIGHT, .75)
    return c


def turn(outline, sides, colour, place=Matrix(), ring=False):
    """Points, faces and colours of a turned part; `colour(angle, z, r)`."""
    n, p, f = len(outline), [], []
    for r, z in outline:
        for i in range(sides):
            a = math.tau * i / sides
            p.append((r * math.cos(a), r * math.sin(a), z))
    for k in range(n if ring else n - 1):
        for i in range(sides):
            j, q = (i + 1) % sides, (k + 1) % n
            f.append((k * sides + i, k * sides + j, q * sides + j, q * sides + i))
    c = [colour(math.atan2(y, x), z, math.hypot(x, y)) for x, y, z in p]
    return [place @ Vector(q) for q in p], f, c


def shell():
    p, f, c = turn(OUT + IN, SIDES, lambda a, z, r: bronze(a, z, r))
    for i in range(len(OUT) * SIDES, len(p)): c[i] = INSIDE
    for ring in (0, len(OUT + IN) - 1):                                # closed above and inside
        f.append(tuple(ring * SIDES + i for i in range(SIDES)) if ring else tuple(i for i in range(SIDES))[::-1])
    return p, f, c


def ornament(band, count, size, shift):
    """Rings on the band with a boss in each, a drop between two."""
    out, middle = [], (band[0] + band[1]) / 2 - .012
    r = wide_at(middle)
    slope = math.atan2(wide_at(band[1] + .02) - wide_at(band[0] - .02), band[0] - band[1])
    for i in range(count):
        a = math.tau * (i + shift) / count
        at = Matrix.Rotation(a, 4, "Z") @ Matrix.Translation((r - .012, 0, middle)) @ Matrix.Rotation(math.pi / 2 + slope, 4, "Y")
        green = clamp(where(a) * 1.5) * .45
        high, low = mix(LIGHT, GREEN, green), mix(BRONZE, GREEN, green)
        out.append(turn([(size, 0), (size * .84, .052), (size * .64, 0)], 8, lambda b, z, q: high if z > .02 else low, at))
        out.append(turn([(size * .30, 0), (.004, .055)], 6, lambda b, z, q: high if z > .02 else low, at))
        b = Matrix.Rotation(a + math.pi / count, 4, "Z") @ Matrix.Translation((r - .012, 0, middle)) @ Matrix.Rotation(math.pi / 2 + slope, 4, "Y")
        p = [(-size * .62, 0, 0), (0, -size * .22, 0), (size * .62, 0, 0), (0, size * .22, 0), (0, 0, .045)]
        out.append(([b @ Vector(q) for q in p], [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)], [low] * 4 + [high]))
    return out


def tube(way, wide, colours, round_=False, sides=8, across=None):
    """A strap or bar along a way of points, closed."""
    n, p, f, c = sides, [], [], []
    for k, at in enumerate(way):
        a, b = (way[k - 1], way[(k + 1) % len(way)]) if round_ else (way[max(0, k - 1)], way[min(len(way) - 1, k + 1)])
        t = (Vector(b) - Vector(a)).normalized()
        side = across or Vector((-at[1], at[0], 0)).normalized() if not round_ else Vector((0, 1, 0))
        up = t.cross(side).normalized()
        for i in range(n):
            q = math.tau * (i + .5) / n
            p.append(Vector(at) + side * math.cos(q) * wide[0] + up * math.sin(q) * wide[1]); c.append(colours[1] if math.sin(q) * (1 if up.z > 0 else -1) > .3 else colours[0])
    last = len(way) if round_ else len(way) - 1
    for k in range(last):
        g = (k + 1) % len(way)
        f += [(k * n + i, k * n + (i + 1) % n, g * n + (i + 1) % n, g * n + i) for i in range(n)]
    if not round_:
        f += [tuple(range(n))[::-1], tuple(last * n + i for i in range(n))]
    return p, f, c


IRON, WORN, SACK, FOLD, ROPE = (.36, .37, .39), (.47, .48, .50), (.80, .70, .52), (.66, .56, .40), (.72, .60, .40)


def crown():
    """Six loops that carry the bell, and the ring in which it hangs."""
    out, worn = [], (mix(BRONZE, DARK, .5), mix(BRONZE, LIGHT, .35))
    for i in range(6):
        a = math.tau * (i + .5) / 6
        way = [(r * math.cos(a), r * math.sin(a), z) for r, z in ((.60, -.76), (.56, -.58), (.49, -.43), (.36, -.325), (.20, -.30), (.05, -.32))]
        out.append(tube(way, (.15, .075), worn))
    out.append(turn([(.17, -.74), (.17, -.46), (.13, -.33), (.004, -.32)], 10, lambda a, z, r: worn[0]))
    out.append(tube([(.175 * math.cos(math.tau * k / 14), 0, -.235 + .175 * math.sin(math.tau * k / 14)) for k in range(14)], (.085, .07), (IRON, WORN), True))
    return out


PIVOT, LONG = Vector((0, 0, -1.25)), 4.10                              # to the middle of its ball


def clapper(tied):
    side = Matrix.Rotation(math.radians(30), 4, "Z")                   # away from the player, who flies on the left and looks from behind: he sees it inside the far wall
    lean = Matrix.Translation(PIVOT) @ (side @ Matrix.Rotation(math.radians(-22.5), 4, "Y") if tied else Matrix())
    out = [turn([(.15, .12), (.15, -.12), (.085, -.22), (.12, -LONG + .30), (.004, -LONG + .28)], 8, lambda a, z, r: IRON, lean) + (9.0,)]
    if not tied:
        out.append(turn([(.13, -LONG + .36), (.34, -LONG + .16), (.39, -LONG - .04), (.27, -LONG - .24), (.12, -LONG - .32), (.10, -LONG - .40), (.004, -LONG - .41)], 10, lambda a, z, r: WORN if r > .3 else IRON, lean) + (9.0,))
        return out
    d = random.Random(21)
    p, f, c = turn([(.12, -LONG + .72), (.17, -LONG + .60), (.125, -LONG + .50), (.40, -LONG + .20), (.44, -LONG - .06), (.29, -LONG - .28), (.004, -LONG - .33)], 10, lambda a, z, r: SACK if math.sin(5 * a + z * 6) > -.3 else FOLD)
    out.append(([lean @ (q * d.uniform(.985, 1.006)) for q in p], f, c, 0.0))   # the ball in sacking, gathered and tied above
    out.append(turn([(.13, -LONG + .47), (.20, -LONG + .50), (.13, -LONG + .55)], 8, lambda a, z, r: ROPE, lean, True) + (0.0,))
    for turned in (0, -150):                                           # one rope over the near rim, one across the mouth, both up to the crown
        s = Matrix.Rotation(math.radians(30 + turned), 4, "Z")
        way = [lean @ Vector((.10, 0, -LONG + .50)), s @ Vector((2.02, 0, -5.42 if not turned else -5.62)), s @ Vector((2.36, 0, -5.84)), s @ Vector((2.60, 0, -5.86)), s @ Vector((2.74, 0, -5.70))]
        way += [s @ Vector((wide_at(z) + .055 + .06 * (abs(z + 4.6) < .4 or abs(z + 1.8) < .4), 0, z)) for z in (-5.40, -4.90, -4.30, -3.4, -2.1, -1.48, -1.02)] + [s @ Vector((.68, 0, -.66)), s @ Vector((.46, 0, -.36))]
        out.append(tube([tuple(q) for q in way], (.055, .055), (ROPE, ROPE), sides=5, across=s @ Vector((0, 1, 0))) + (0.0,))
    return out


def mesh(name, parts):
    """Parts are (points, faces, colours) of metal, or with a fourth: their kind. Those are turned outwards from their own middle."""
    points, faces, colours, normals, kinds = [], [], [], [], []
    for p, f, c, *kind in parts:
        flat = lambda q: sum((p[q[0]].cross(p[q[0]]),), Vector()) + sum(((p[q[i]] - p[q[0]]).cross(p[q[i + 1]] - p[q[0]]) for i in range(1, len(q) - 1)), Vector())
        inside = sum(p[q[0]].dot((p[q[i]]).cross(p[q[i + 1]])) for q in f for i in range(1, len(q) - 1)) < 0
        middle = sum(p, Vector()) / len(p)
        closed = len({frozenset(e) for q in f for e in zip(q, q[1:] + q[:1])}) * 2 == sum(len(q) for q in f)
        if max(abs(middle.x), abs(middle.y)) < .05 and len(p) > 90:    # turned round the bell's own axis: its widest rows must face away from it
            inside = sum(flat(q).dot(Vector((*(sum((p[v] for v in q), Vector()) / len(q))[:2], 0))) for q in f if min(math.hypot(*p[v][:2]) for v in q) > 1.4 and abs(flat(q).normalized().z) < .5 and max(p[v].z for v in q) < -1) < 0 if len(p) < 200 else inside
            closed = True
        if kind:
            if sum((p[q[0]] - middle).dot((p[q[i]] - middle).cross(p[q[i + 1]] - middle)) for q in f for i in range(1, len(q) - 1)) < 0:
                f = [q[::-1] for q in f]
        elif closed and inside or not closed and flat(f[0]).dot(Vector((middle.x, middle.y, 0))) < 0 and max(abs(middle.x), abs(middle.y)) > .5:
            f = [q[::-1] for q in f]
        around = [[] for _ in p]
        for q in f:
            g = flat(q)
            for v in q: around[v].append(g)
        for q in f:
            g = flat(q).normalized()
            faces.append(tuple(v + len(points) for v in q))
            for v in q:
                normals.append(tuple(sum((h for h in around[v] if h.length > 1e-12 and h.normalized().dot(g) > .62), Vector()).normalized()))
                colours += [*c[v], 1.0]; kinds += [kind[0] if kind else 9.0, 1.0]
        points += p
    m = bpy.data.meshes.new(name); m.from_pydata(points, [], faces)
    m.uv_layers.new(name="UVMap").data.foreach_set("uv", kinds)
    m.color_attributes.new("Color", "BYTE_COLOR", "CORNER").data.foreach_set("color_srgb", colours)
    m.polygons.foreach_set("use_smooth", [True] * len(faces)); m.normals_split_custom_set(normals)
    k = bpy.data.materials.get("kinds") or bpy.data.materials.new("kinds"); k.use_nodes = k.use_backface_culling = True
    n = k.node_tree.nodes["Principled BSDF"].inputs; n["Base Color"].default_value, n["Roughness"].default_value = (1, 1, 1, 1), 1.0
    m.materials.append(k); bpy.context.scene.collection.objects.link(bpy.data.objects.new(name, m))
    print("BELL", name, sum(len(f) - 2 for f in faces), "triangles")


whole = lambda: [shell()] + ornament(UPPER, 20, .185, 0) + ornament(LOWER, 24, .175, .5) + crown()
away = [(.004, -.0), (.30, -.02), (.40, -.66), (1.50, -1.16), (1.72, -2.10), (2.00, -4.10), (2.68, -5.56), (2.60, -5.80), (.004, -5.60)]
for file, tied in (("great_bell", False), ("great_bell_tied", True)):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    own = clapper(tied)
    print("BELL clapper", sum(len(f) - 2 for _, fs, *_ in own for f in fs), "triangles")
    mesh(file, whole() + own)
    if not tied:
        mesh("far_great_bell", [turn(away, 12, lambda a, z, r: INSIDE if z < -5.57 and r < 2.5 else bronze(a, z, 0))])
    bpy.ops.export_scene.gltf(filepath=os.path.join(os.environ["PROPS_OUT"], file + ".glb"), export_format="GLB", export_yup=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False)
