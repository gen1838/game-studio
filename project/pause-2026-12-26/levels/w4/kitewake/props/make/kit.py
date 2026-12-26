"""Shapes for props in the clean anime look: flat vertex colours, every part closed, no textures. By props.
Rules: project/kitewake/look-anime.md. Blender axes: Z up, front -Y. Metres. The game adds ink and shade.

    m = Model()
    m.lathe([(0, 0), (.4, 0), (.4, 1), (0, 1)], 20, COPPER)
    m.object("boiler")            one mesh, normals set, material `paint`
    export("boiler.glb")
"""
import math
import os

import bpy  # first: it brings the other two
import bmesh
from mathutils import Matrix, Vector
from mathutils.geometry import tessellate_polygon

# From the table in look-anime.md. The last five are not in it: needed here, kept close to its neighbours.
COPPER, BRASS, WOOD, HIVE, STONE, CREAM = "#af7e5d", "#c3a668", "#7c6955", "#7ea4b8", "#d5cdb9", "#f3e2c0"
IRON, ROPE = "#575352", "#93805c"  # as on the harbour house
WOOD_LIGHT, COPPER_DEEP, INKY = "#8d7860", "#5e4334", "#38352f"

# A colour may name its material, one of those in look-anime.md: "lamp:#f3e2c0" shines, "roof:#ffffff" takes the island's
# roof colour, "wall:#ffffff" its wall colour. Everything else is `paint`. Each material costs a draw, so add none.
HONEY = "#d2b272"

SHARP = 35.0  # a ring whose outline bends more than this many degrees is an edge


def turned(axis="Z", at=(0, 0, 0), about=0.0):
    """Places a shape made round Z: its axis now points along X, Y, Z or a vector, turned by `about` degrees."""
    way = {"X": (1, 0, 0), "Y": (0, 1, 0), "Z": (0, 0, 1)}.get(axis, axis) if isinstance(axis, str) else axis
    way = Vector(way).normalized()
    spin = Matrix.Rotation(math.radians(about), 4, "Z")
    return Matrix.Translation(Vector(at)) @ Vector((0, 0, 1)).rotation_difference(way).to_matrix().to_4x4() @ spin


def other(colour, by=5):
    """Nearly the same colour. Where the two meet the game draws an inner line."""
    return "#" + "".join("%02x" % min(255, max(0, int(colour[i:i + 2], 16) + by)) for i in (1, 3, 5))


class Model:
    def __init__(self):
        self.parts = []  # each: points, faces, a colour for each face, soft edges, points without ink

    def part(self, points, faces, colour, soft=(), quiet=(), place=None):
        points = [Vector(p) for p in points]
        if place is not None:
            points = [place @ p for p in points]
        colours = [colour] * len(faces) if isinstance(colour, str) else list(colour)
        assert len(colours) == len(faces)
        # Outward faces: turn the whole part if its volume is negative.
        volume = 0.0
        for f in faces:
            for i in range(1, len(f) - 1):
                volume += points[f[0]].dot(points[f[i]].cross(points[f[i + 1]]))
        if volume < 0:
            faces = [tuple(reversed(f)) for f in faces]
        self.parts.append((points, [tuple(f) for f in faces], colours, {tuple(sorted(e)) for e in soft}, set(quiet)))

    def lathe(self, outline, sides, colour, place=None, ring=False, about=0.0, soft_all=False, quiet_rings=()):
        """Turns an outline of (radius, height) round Z. Radius 0 only at the ends. ring=True closes the outline
        on itself, as for a tyre. `colour` may be a list, one for each step of the outline."""
        n = len(outline)
        steps = n if ring else n - 1
        points, rows = [], []
        for r, z in outline:
            if r <= 1e-6:
                rows.append([len(points)] * sides)
                points.append((0, 0, z))
            else:
                rows.append(list(range(len(points), len(points) + sides)))
                for i in range(sides):
                    a = math.radians(about) + math.tau * i / sides
                    points.append((r * math.cos(a), r * math.sin(a), z))
        faces, colours, soft = [], [], set()
        given = [colour] * steps if isinstance(colour, str) else colour
        for k in range(steps):
            a, b = rows[k], rows[(k + 1) % n]
            for i in range(sides):
                j = (i + 1) % sides
                f = [a[i], a[j], b[j], b[i]]
                f = [q for x, q in enumerate(f) if q not in f[:x]]
                if len(f) > 2:
                    faces.append(f)
                    colours.append(given[k])
                soft.add((a[i], b[i]))
        # Flat lids as one face instead of a fan. Their points then need no middle.
        for k in range(steps):
            r0, z0 = outline[k]
            r1, z1 = outline[(k + 1) % n]
            if abs(z0 - z1) < 1e-6 and min(r0, r1) <= 1e-6:
                middle, rim = (rows[k][0], rows[(k + 1) % n]) if r0 <= 1e-6 else (rows[(k + 1) % n][0], rows[k])
                keep = [q for q, f in enumerate(faces) if middle not in f]
                faces, colours = [faces[q] for q in keep], [colours[q] for q in keep]
                faces.append(rim[::-1] if r0 <= 1e-6 else rim)        # wound like its neighbours: outward
                colours.append(given[k])
        for k in range(n):
            if not ring and k in (0, n - 1):
                continue
            (ra, za), (rb, zb), (rc, zc) = outline[k - 1], outline[k], outline[(k + 1) % n]
            bend = abs(math.degrees(math.atan2((rb - ra) * (zc - zb) - (zb - za) * (rc - rb), (rb - ra) * (rc - rb) + (zb - za) * (zc - zb))))
            if soft_all or bend < SHARP:
                soft |= {(rows[k][i], rows[k][(i + 1) % sides]) for i in range(sides)}
        used = sorted({q for f in faces for q in f})
        new = {q: i for i, q in enumerate(used)}
        quiet = {new[q] for k in quiet_rings for q in rows[k] if q in new}
        self.part([points[q] for q in used], [[new[q] for q in f] for f in faces], colours,
                  [(new[a], new[b]) for a, b in soft if a in new and b in new], quiet, place)

    def rod(self, a, b, r, sides, colour, r2=None):
        a, b = Vector(a), Vector(b)
        long = (b - a).length
        self.lathe([(0, 0), (r, 0), (r if r2 is None else r2, long), (0, long)], sides, colour, turned(b - a, a, 180 / sides))

    def box(self, lo, hi, colour, place=None, quiet=False):
        p = [(x, y, z) for x in (lo[0], hi[0]) for y in (lo[1], hi[1]) for z in (lo[2], hi[2])]
        f = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
        self.part(p, f, colour, (), range(8) if quiet else (), place)

    def beam(self, a, b, wide, high, colour, up=(0, 0, 1), taper=1.0):
        """Square timber from a to b. `up`: the way its height points."""
        a, b, up = Vector(a), Vector(b), Vector(up)
        d = (b - a).normalized()
        if abs(d.dot(up.normalized())) > 0.95:
            up = Vector((0, 1, 0))
        x = d.cross(up).normalized()
        z = x.cross(d)
        p = [e + x * i * wide / 2 * k + z * j * high / 2 * k for e, k in ((a, 1.0), (b, taper)) for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        self.part(p, [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], colour)
        self._outward()

    def _outward(self):
        """Turns each face of the last part, which must be convex, outwards."""
        points, faces, colours, soft, quiet = self.parts[-1]
        middle = sum(points, Vector()) / len(points)
        fixed = []
        for f in faces:
            normal = (points[f[1]] - points[f[0]]).cross(points[f[2]] - points[f[0]])
            fixed.append(f if normal.dot(points[f[0]] - middle) > 0 else tuple(reversed(f)))
        self.parts[-1] = (points, fixed, colours, soft, quiet)

    def plate(self, outline, thick, colour, place=None, holes=(), soft_round=0.0, quiet=False):
        """A flat shape in X and Y with holes, from z = 0 to `thick`. Edges bent less than soft_round degrees are soft."""
        loops = [list(outline)] + [list(h) for h in holes]
        flat = [Vector((x, y, 0)) for loop in loops for x, y in loop]
        n = len(flat)
        if holes:
            tris = [tuple(t) for t in tessellate_polygon([[Vector((x, y, 0)) for x, y in loop] for loop in loops])]
            tris = [t if (flat[t[1]] - flat[t[0]]).cross(flat[t[2]] - flat[t[0]]).z > 0 else t[::-1] for t in tris]
        else:
            area = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(outline, list(outline[1:]) + [outline[0]]))
            tris = [tuple(range(n)) if area > 0 else tuple(reversed(range(n)))]
        points = [tuple(p) for p in flat] + [(p.x, p.y, thick) for p in flat]
        faces = [tuple(i + n for i in t) for t in tris] + [tuple(reversed(t)) for t in tris]
        # Between the triangles of one flat face there is no edge.
        soft, start = set(), 0
        for number, loop in enumerate(loops):
            k = len(loop)
            area = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(loop, loop[1:] + loop[:1]))
            for i in range(k):
                a, b = start + i, start + (i + 1) % k
                side = (a, b, b + n, a + n)
                faces.append(side if (area > 0) == (number == 0) else tuple(reversed(side)))
                before, here, after = Vector(loop[i - 1]), Vector(loop[i]), Vector(loop[(i + 1) % k])
                if math.degrees(abs((here - before).angle_signed(after - here, 0.0))) < soft_round:
                    soft.add((a, a + n))
            start += k
        self.part(points, faces, colour, soft, range(len(points)) if quiet else (), place)

    def boards(self, r, thick, colours, place=None):
        """A round lid of 16 sides, sawn from three boards, from z = 0 to `thick`."""
        rim = [(r * math.cos(math.tau * i / 16), r * math.sin(math.tau * i / 16)) for i in range(16)]
        cut = [[13, 14, 15, 0, 1, 2, 3], [3, 4, 5, 11, 12, 13], [5, 6, 7, 8, 9, 10, 11]]
        points = [(x, y, z) for z in (0, thick) for x, y in rim]
        faces, paints, soft = [], [], []
        for board, colour in zip(cut, colours):
            faces += [tuple(i + 16 for i in board), tuple(reversed(board))]
            paints += [colour] * 2
        for i in range(16):
            j = (i + 1) % 16
            faces.append((i, j, j + 16, i + 16))
            paints.append(next(c for board, c in zip(cut, colours) if i in board and j in board))
            soft.append((i, i + 16))
        self.part(points, faces, paints, soft, (), place)

    def tube(self, path, r, sides, colour, bend=0.0, cuts=3):
        """A pipe or rope along `path`. bend: radius of the round corners, cut `cuts` times."""
        path = [Vector(p) for p in path]
        line = [path[0]]
        for i in range(1, len(path) - 1):
            a, b, c = path[i - 1], path[i], path[i + 1]
            u, w = (a - b).normalized(), (c - b).normalized()
            half = u.angle(w) / 2
            if bend <= 0 or half > math.radians(88):
                line.append(b)
                continue
            back = min(bend / math.tan(half), 0.48 * (a - b).length, 0.48 * (c - b).length)
            centre = b + (u + w).normalized() * back / math.cos(half)
            axis = (-u).cross(w).normalized()
            for k in range(cuts + 1):
                line.append(centre + Matrix.Rotation((math.pi - 2 * half) * k / cuts, 3, axis) @ (b + u * back - centre))
        line.append(path[-1])
        points, faces, soft = [], [], set()
        side = None
        for i, p in enumerate(line):
            before = (p - line[i - 1]).normalized() if i else (line[1] - p).normalized()
            after = (line[i + 1] - p).normalized() if i + 1 < len(line) else before
            way = (before + after).normalized()
            if side is None:
                side = way.cross(Vector((0.31, 0.2, 0.9))).normalized()
            else:
                side = (side - way * side.dot(way)).normalized()
            up = way.cross(side)
            wide = 1.0 / max(0.5, before.dot(way))
            for k in range(sides):
                a = math.tau * (k + 0.5) / sides
                points.append(p + (side * math.cos(a) + up * math.sin(a)) * r * (wide if sides <= 4 else 1.0))
        rows = len(line)
        for i in range(rows - 1):
            for k in range(sides):
                j = (k + 1) % sides
                faces.append((i * sides + k, i * sides + j, (i + 1) * sides + j, (i + 1) * sides + k))
                soft.add((i * sides + k, (i + 1) * sides + k))
                if i:
                    soft.add((i * sides + k, i * sides + j))
        faces += [tuple(reversed(range(sides))), tuple((rows - 1) * sides + k for k in range(sides))]
        self.part(points, faces, colour, soft)
        return line

    def wrap(self, columns, r, out, back, colour, place=None, quiet=False):
        """A plate bent round the Z axis. columns: (angle in degrees from -Y towards +X, lowest z, highest z).
        It reaches from radius r + back to r + out."""
        points, faces, soft = [], [], set()
        for a, lo, hi in columns:
            a = math.radians(a - 90)
            for rr in (r + out, r + back):
                for z in (lo, hi):
                    points.append((rr * math.cos(a), rr * math.sin(a), z))
        n = len(columns)
        for i in range(n - 1):
            a, b = i * 4, i * 4 + 4
            faces += [(a, b, b + 1, a + 1), (a + 2, a + 3, b + 3, b + 2), (a + 1, b + 1, b + 3, a + 3), (a, a + 2, b + 2, b)]
            if i:
                soft |= {(a, a + 1), (a + 2, a + 3)}
        e = (n - 1) * 4
        faces += [(0, 1, 3, 2), (e, e + 2, e + 3, e + 1)]
        self.part(points, faces, colour, soft, range(len(points)) if quiet else (), place)

    def striped(self, width, low, high, cut, r, out, back, colour, strips, strip_colour, z0, z1):
        """As wrap, a door with cut corners (degrees, metres), and strips of another colour painted on it from z0 to
        z1, without ink: small marks that ink would fill with black. strips: (from, to) in degrees."""
        turns = sorted({-width, -width + cut[0], width - cut[0], width, *[a for pair in strips for a in pair]})
        points, faces, colours, soft, quiet = [], [], [], set(), set()
        for a in turns:
            t = math.radians(a - 90)
            c = cut[1] if abs(a) == width else 0
            for z in (low + c, z0, z1, high - c):
                points.append(((r + out) * math.cos(t), (r + out) * math.sin(t), z))
            for z in (low + c, high - c):
                points.append(((r + back) * math.cos(t), (r + back) * math.sin(t), z))
        for i in range(len(turns) - 1):
            a, b = i * 6, i * 6 + 6
            painted = (turns[i], turns[i + 1]) in strips
            for k in range(3):
                faces.append((a + k, b + k, b + k + 1, a + k + 1))
                colours.append(strip_colour if painted and k == 1 else colour)
                if k:
                    soft.add((a + k, b + k))
            faces += [(a + 4, a + 5, b + 5, b + 4), (a + 3, b + 3, b + 5, a + 5), (a, a + 4, b + 4, b)]
            colours += [colour] * 3
            if i:
                soft |= {(a + k, a + k + 1) for k in (0, 1, 2, 4)}
                quiet |= {a + 1, a + 2}
        e = (len(turns) - 1) * 6
        faces += [(0, 1, 2, 3, 5, 4), (e, e + 4, e + 5, e + 3, e + 2, e + 1)]
        colours += [colour] * 2
        self.part(points, faces, colours, soft, quiet)

    def dial(self, r, thick, colour, marks, mark_colour, place):
        """A round face with painted marks at the given degrees (0 is up, right is plus), without ink. It lies in X
        and Y and looks along +Z."""
        middle = (0.0, 0.0, thick)
        turns = sorted({a % 360 for m in marks for a in (m - 9, m + 9)} | {a % 360 for a in range(0, 360, 30) if all(abs((a - m + 180) % 360 - 180) > 12 for m in marks)})
        n = len(turns)
        def ring(q, z):
            return [(q * math.sin(math.radians(a)), q * math.cos(math.radians(a)), z) for a in turns]
        points = ring(r, 0) + ring(r, thick) + ring(r * 0.92, thick) + ring(r * 0.66, thick) + [middle]
        faces, colours = [tuple(range(n))], [colour]
        for i in range(n):
            j = (i + 1) % n
            painted = any(abs(((turns[i] + 9) - m + 180) % 360 - 180) < 0.01 and abs((turns[j] - turns[i]) % 360 - 18) < 0.01 for m in marks)
            for k in range(3):
                faces.append((k * n + i, (k + 1) * n + i, (k + 1) * n + j, k * n + j))
                colours.append(mark_colour if painted and k == 2 else colour)
            faces.append((3 * n + i, 4 * n, 3 * n + j))
            colours.append(colour)
        self.part(points, faces, colours, (), range(len(points)), place)

    # ---- joining

    def object(self, name, origin=(0, 0, 0), material="paint", pictures=None):
        """pictures: {"wall": (file, uv, cuts)}. uv(point, normal, colour, middle of the face) gives a corner's place in the picture. Faces are cut level at
        the heights `cuts`, where the picture starts again. What follows the six digits of a colour is for uv to read."""
        origin = Vector(origin)
        pictures = pictures or {}
        points, faces, colours, soft, quiet = [], [], [], set(), set()
        for p, f, c, s, q in self.parts:
            k = len(points)
            points += [x - origin for x in p]
            faces += [tuple(i + k for i in one) for one in f]
            colours += c
            soft |= {(a + k, b + k) for a, b in s}
            quiet |= {i + k for i in q}
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata([tuple(p) for p in points], [], faces)
        mesh.update()
        work = bmesh.new()
        work.from_mesh(mesh)
        # Triangles as the game will have them. Cuts inside a flat face carry no edge.
        old = {tuple(sorted((e.verts[0].index, e.verts[1].index))) for e in work.edges}
        paint = work.faces.layers.int.new("paint")
        for f in work.faces:
            f[paint] = f.index
        hush = work.verts.layers.float.new("hush")          # a cut gives its new corners what lies between the old ones
        work.verts.ensure_lookup_table()
        for i in quiet:
            work.verts[i][hush] = 1.0
        if pictures:
            kept = work.edges.layers.int.new("kept")
            for e in work.edges:
                e[kept] = 1 if tuple(sorted((e.verts[0].index, e.verts[1].index))) in soft else 2
            for own, (_, _, cuts) in pictures.items():
                for z in cuts:
                    mine = [f for f in work.faces if colours[f[paint]].startswith(own + ":") and min(v.co.z for v in f.verts) < z - 1e-4 and max(v.co.z for v in f.verts) > z + 1e-4]
                    # The neighbours of a cut edge get its new points too, so nothing opens.
                    bmesh.ops.bisect_plane(work, geom=list({x for f in mine for x in (f, *f.edges, *f.verts)}), plane_co=(0, 0, z), plane_no=(0, 0, 1), dist=1e-5)
            work.normal_update()
        bmesh.ops.triangulate(work, faces=[f for f in work.faces if len(f.verts) > 3], quad_method="BEAUTY", ngon_method="BEAUTY")
        work.verts.index_update()
        for e in work.edges:
            pair = tuple(sorted((e.verts[0].index, e.verts[1].index)))
            flat = len(e.link_faces) == 2 and e.link_faces[0].normal.dot(e.link_faces[1].normal) > 0.9999
            e.smooth = (e[kept] != 2 or flat) if pictures else (pair in soft or pair not in old or flat)
        which = [f[paint] for f in work.faces]
        quiet = {v.index for v in work.verts if v[hush] > .99}
        work.to_mesh(mesh)
        work.free()
        for spare in ("paint", "kept", "hush"):
            if mesh.attributes.get(spare) is not None:
                mesh.attributes.remove(mesh.attributes[spare])
        mesh.polygons.foreach_set("use_smooth", [True] * len(mesh.polygons))
        shade = mesh.color_attributes.new("Color", "BYTE_COLOR", "CORNER")
        values, others = [], []
        for f, source in zip(mesh.polygons, which):
            own, _, hexed = colours[source].rpartition(":")         # hexed: #rrggbb, and perhaps more
            if own and own not in others:
                others.append(own)
            f.material_index = others.index(own) + 1 if own else 0
            rgb = [int(hexed[i:i + 2], 16) / 255 for i in (1, 3, 5)]
            for v in f.vertices:
                values += [*rgb, 0.0 if v in quiet else 1.0]
        shade.data.foreach_set("color_srgb", values)
        if pictures:
            lay = mesh.uv_layers.new(name="UVMap").data
            for f, source in zip(mesh.polygons, which):
                own = colours[source].rpartition(":")[0]
                if own in pictures:
                    for i in f.loop_indices:
                        lay[i].uv = pictures[own][1](mesh.vertices[mesh.loops[i].vertex_index].co + origin, f.normal, colours[source], f.center + origin)
        mesh.color_attributes.active_color = shade
        mesh.color_attributes.render_color_index = 0
        for called in [material] + others:
            paint = bpy.data.materials.get(called) or bpy.data.materials.new(called)
            paint.use_nodes = True
            paint.use_backface_culling = True
            node = paint.node_tree.nodes.get("Principled BSDF")
            node.inputs["Base Color"].default_value = (1, 1, 1, 1)
            node.inputs["Roughness"].default_value = 1.0
            node.inputs["Metallic"].default_value = 0.0
            if called in pictures and not any(n.type == "TEX_IMAGE" for n in paint.node_tree.nodes):
                image = paint.node_tree.nodes.new("ShaderNodeTexImage")
                image.image = bpy.data.images.load(os.path.abspath(pictures[called][0]))
                paint.node_tree.links.new(image.outputs["Color"], node.inputs["Base Color"])
            mesh.materials.append(paint)
        mesh.update()
        made = bpy.data.objects.new(name, mesh)
        made.location = origin
        bpy.context.scene.collection.objects.link(made)
        return made


def circle(r, n, at=(0, 0), about=0.0):
    return [(at[0] + r * math.cos(math.radians(about) + math.tau * i / n), at[1] + r * math.sin(math.radians(about) + math.tau * i / n)) for i in range(n)]


def gear(teeth, module, about=0.0, root=0.27, tip=0.13, high=0.9):
    """Outline of a gear with plain straight teeth, a little play between them. A tooth points along +X at about = 0."""
    out, step = [], math.tau / teeth
    r_out, r_in = module * (teeth / 2 + high), module * (teeth / 2 - 1.2)
    for i in range(teeth):
        a = math.radians(about) + i * step
        for part, r in ((-root, r_in), (-tip, r_out), (tip, r_out), (root, r_in)):
            out.append((r * math.cos(a + part * step), r * math.sin(a + part * step)))
    return out


def empty(name, at):
    made = bpy.data.objects.new(name, None)
    made.location = at
    bpy.context.scene.collection.objects.link(made)
    return made


def start():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def export(name):
    """Everything in the scene to kitewake/props/<name>, and what is in it."""
    folder = os.environ.get("PROPS_OUT") or os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
    path = os.path.abspath(os.path.join(folder, name))
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_yup=True, export_apply=True, export_animations=False,
                              export_vertex_color="ACTIVE", export_normals=True, export_texcoords=any(m.uv_layers for m in bpy.data.meshes), export_extras=False)
    print("WROTE", path)
