"""The great bell in the new look, after the approved drawing new-designs/halfloaf-bell-tower.jpeg. By props.
Run: PROPS_OUT=<folder> <python with bpy> bell.py      (makes great_bell.glb; round.py no longer does)
Seen from 15 m through all of flight 21, so: round outline, bronze and green runs in the corners' colours, no picture.
Origin: top of the ring. 5.36 m wide, 5.80 high. UV.x 9 (metal).
"""
import bpy, math, os, random
from mathutils import Matrix, Vector
SIDES, DARK, BRONZE, LIGHT, GREEN, INSIDE = 64, (.33, .255, .155), (.50, .395, .235), (.66, .53, .32), (.37, .53, .45), (.27, .205, .13)
# (radius, height) of the outside. The mouldings stand 5 cm proud.
DOME = [(.40, -.66), (.74, -.71), (1.10, -.83), (1.36, -1.00), (1.55, -1.20), (1.66, -1.42)]
WAIST = [(1.72, -2.12), (1.735, -2.36), (1.755, -2.62), (1.785, -2.90), (1.825, -3.18), (1.875, -3.46), (1.935, -3.74), (2.00, -4.00), (2.06, -4.26)]
LIP = [(2.17, -4.92), (2.27, -5.04), (2.41, -5.18), (2.55, -5.33), (2.65, -5.47)]
IN = [(2.36, -5.78), (2.08, -5.10), (1.83, -4.50), (1.60, -3.40), (1.42, -2.10), (1.20, -1.45), (.70, -1.15)]
UPPER, LOWER = (-1.52, -2.04), (-4.34, -4.81)                         # the two bands of ornament


def moulding(r, top, r2, foot, proud=.055):
    m = (top + foot) / 2
    return [(r, top), (r + proud * .8, top - .015), ((r + r2) / 2 + proud, m), (r2 + proud * .8, foot + .015), (r2, foot)]


OUT = DOME + moulding(1.675, -1.445, 1.68, -1.525) + [(1.70, -1.78)] + moulding(1.715, -2.035, 1.72, -2.105)[:-1] + WAIST \
    + moulding(2.075, -4.275, 2.085, -4.355) + [(2.115, -4.57)] + moulding(2.145, -4.795, 2.16, -4.885) + LIP \
    + [(2.675, -5.555), (2.68, -5.62), (2.655, -5.66), (2.675, -5.70), (2.66, -5.77), (2.60, -5.80)]
wide_at = lambda z: next(a[0] + (b[0] - a[0]) * (a[1] - z) / max(1e-6, a[1] - b[1]) for a, b in zip(OUT, OUT[1:]) if a[1] >= z >= b[1])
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
    for top, far in ((-2.10, 1.75), (-4.885, .62), (-1.53, .40), (-.95, .45)):
        down = (top - z) / (far * (.62 + .55 * length(a * 1.0 + top)))
        if 0 <= down < 1:
            c = mix(c, GREEN, clamp((where(a + top * 3) - .02) * 3.6) * (1 - down) ** .8 * .92)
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
        out.append(turn([(size, 0), (size * .84, .052), (size * .64, 0)], 10, lambda b, z, q: high if z > .02 else low, at))
        out.append(turn([(size * .30, 0), (size * .16, .05), (.004, .055)], 6, lambda b, z, q: high if z > .02 else low, at))
        b = Matrix.Rotation(a + math.pi / count, 4, "Z") @ Matrix.Translation((r - .012, 0, middle)) @ Matrix.Rotation(math.pi / 2 + slope, 4, "Y")
        p = [(-size * .62, 0, 0), (0, -size * .22, 0), (size * .62, 0, 0), (0, size * .22, 0), (0, 0, .045)]
        out.append(([b @ Vector(q) for q in p], [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)], [low] * 4 + [high]))
    return out


def tube(way, wide, colours, round_=False):
    """A strap or bar along a way of points, eight-sided, closed."""
    n, p, f, c = 8, [], [], []
    for k, at in enumerate(way):
        a, b = (way[k - 1], way[(k + 1) % len(way)]) if round_ else (way[max(0, k - 1)], way[min(len(way) - 1, k + 1)])
        t = (Vector(b) - Vector(a)).normalized()
        side = Vector((-at[1], at[0], 0)).normalized() if not round_ else Vector((0, 1, 0))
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


def crown():
    """Six loops that carry the bell, and the ring in which it hangs."""
    out, worn = [], (mix(BRONZE, DARK, .45), LIGHT)
    for i in range(6):
        a = math.tau * (i + .5) / 6
        way = [(r * math.cos(a), r * math.sin(a), z) for r, z in ((.47, -.74), (.475, -.58), (.44, -.45), (.34, -.36), (.20, -.335), (.05, -.35))]
        out.append(tube(way, (.075, .062), worn))
    out.append(turn([(.17, -.74), (.17, -.46), (.13, -.33), (.004, -.32)], 10, lambda a, z, r: worn[0]))
    out.append(tube([(.175 * math.cos(math.tau * k / 14), 0, -.235 + .175 * math.sin(math.tau * k / 14)) for k in range(14)], (.075, .06), worn, True))
    return out


def mesh(name, parts):
    points, faces, colours, normals = [], [], [], []
    for p, f, c in parts:
        flat = lambda q: sum((p[q[0]].cross(p[q[0]]),), Vector()) + sum(((p[q[i]] - p[q[0]]).cross(p[q[i + 1]] - p[q[0]]) for i in range(1, len(q) - 1)), Vector())
        inside = sum(p[q[0]].dot((p[q[i]]).cross(p[q[i + 1]])) for q in f for i in range(1, len(q) - 1)) < 0
        middle = sum(p, Vector()) / len(p)
        closed = len({frozenset(e) for q in f for e in zip(q, q[1:] + q[:1])}) * 2 == sum(len(q) for q in f)
        if closed and inside or not closed and flat(f[0]).dot(Vector((middle.x, middle.y, 0))) < 0 and max(abs(middle.x), abs(middle.y)) > .5:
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
                colours += [*c[v], 1.0]
        points += p
    m = bpy.data.meshes.new(name); m.from_pydata(points, [], faces)
    m.uv_layers.new(name="UVMap").data.foreach_set("uv", [9.0, 1.0] * len(m.loops))
    m.color_attributes.new("Color", "BYTE_COLOR", "CORNER").data.foreach_set("color_srgb", colours)
    m.polygons.foreach_set("use_smooth", [True] * len(faces)); m.normals_split_custom_set(normals)
    k = bpy.data.materials.get("kinds") or bpy.data.materials.new("kinds"); k.use_nodes = k.use_backface_culling = True
    n = k.node_tree.nodes["Principled BSDF"].inputs; n["Base Color"].default_value, n["Roughness"].default_value = (1, 1, 1, 1), 1.0
    m.materials.append(k); bpy.context.scene.collection.objects.link(bpy.data.objects.new(name, m))
    print("BELL", name, sum(len(f) - 2 for f in faces), "triangles")


bpy.ops.wm.read_factory_settings(use_empty=True)
mesh("great_bell", [shell()] + ornament(UPPER, 20, .185, 0) + ornament(LOWER, 24, .175, .5) + crown())
away = [(.004, -.0), (.30, -.02), (.40, -.66), (1.50, -1.16), (1.72, -2.10), (2.00, -4.10), (2.68, -5.56), (2.60, -5.80), (.004, -5.60)]
mesh("far_great_bell", [turn(away, 12, lambda a, z, r: INSIDE if z < -5.57 and r < 2.5 else bronze(a, z, 0))])
bpy.ops.export_scene.gltf(filepath=os.path.join(os.environ["PROPS_OUT"], "great_bell.glb"), export_format="GLB", export_yup=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False)
