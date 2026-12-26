"""Draws a .glb or .gltf in the studio's plain light, with a person beside it for scale. Needs numpy and Pillow.

  python3 fixtures/view.py model.glb --from side --out views/side.png
  --from   front, back, left, right, top, game, or a camera place in metres such as --from=2,1.6,-3
           (front stands at -Z and looks at the end that faces -Z; game is the walking camera)
  --at     what the camera looks at, such as --at=0,0.8,-0.3 (default: the middle of the model)
  --lod    0, 1 or 2: draws the meshes whose name ends in _LOD0, _LOD1 or _LOD2 (default 0)
  --col    draws the col_ shapes on top, see-through
  --pose   a file such as {"wheel_L": {"turn_x": 90}, "hook": {"move": [0, 1, 0]}}
           turn_x, turn_y, turn_z in degrees and move in metres, in the node's own axes
  --person height and place of a standing figure, such as 1.75@0.8,0 (height@x,z). --person none for nobody
  --near   metres from the camera to the middle of the model in the game view (default 4.5)
"""
import argparse, base64, io, json, struct
from pathlib import Path
import numpy as np
from PIL import Image

KIND = {5120: 'i1', 5121: 'u1', 5122: 'i2', 5123: 'u2', 5125: 'u4', 5126: 'f4'}
WIDE = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}


class Model:
    """nodes: name, parent, local (4x4), mesh. parts(): every mesh in the world, in any pose."""

    def __init__(self, path):
        path = Path(path); raw = path.read_bytes(); blob = None
        if raw[:4] == b'glTF':
            at, self.doc = 12, None
            while at < len(raw):
                size, kind = struct.unpack_from('<I4s', raw, at); body = raw[at + 8:at + 8 + size]; at += 8 + size
                if kind == b'JSON': self.doc = json.loads(body)
                elif kind[:3] == b'BIN': blob = body
        else: self.doc = json.loads(raw)
        d = self.doc
        def uri(u): return base64.b64decode(u.split(',', 1)[1]) if u.startswith('data:') else (path.parent / u).read_bytes()
        self.buffers = [uri(b['uri']) if 'uri' in b else blob for b in d.get('buffers', [])]
        def image(i):
            m = d['images'][i]
            if 'uri' in m: return uri(m['uri'])
            v = d['bufferViews'][m['bufferView']]; s = v.get('byteOffset', 0); return self.buffers[v['buffer']][s:s + v['byteLength']]
        self.images = [Image.open(io.BytesIO(image(i))) for i in range(len(d.get('images', [])))]
        self.nodes = []
        for n in d.get('nodes', []):
            m = np.eye(4)
            if 'matrix' in n: m = np.array(n['matrix'], float).reshape(4, 4).T
            else:
                x, y, z, w = n.get('rotation', [0, 0, 0, 1])
                m[:3, :3] = np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)], [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)], [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]]) * np.array(n.get('scale', [1, 1, 1]))
                m[:3, 3] = n.get('translation', [0, 0, 0])
            self.nodes.append({'name': n.get('name', ''), 'parent': None, 'local': m, 'mesh': n.get('mesh'), 'mesh_name': d['meshes'][n['mesh']].get('name', '') if 'mesh' in n else ''})
        for i, n in enumerate(d.get('nodes', [])):
            for c in n.get('children', []): self.nodes[c]['parent'] = i
        self.meshes = [[self._primitive(p) for p in m['primitives']] for m in d.get('meshes', [])]

    def _read(self, i):
        a = self.doc['accessors'][i]; wide = WIDE[a['type']]; kind = np.dtype('<' + KIND[a['componentType']])
        if 'bufferView' not in a: return np.zeros((a['count'], wide))
        v = self.doc['bufferViews'][a['bufferView']]; start = v.get('byteOffset', 0) + a.get('byteOffset', 0); step = v.get('byteStride') or kind.itemsize * wide
        out = np.ndarray((a['count'], wide), kind, self.buffers[v['buffer']], start, (step, kind.itemsize)).astype(float)
        return out / np.iinfo(kind).max if a.get('normalized') else out

    def _primitive(self, p):
        if p.get('mode', 4) != 4: raise SystemExit('Only plain triangles are drawn here.')
        at = p['attributes']; pos = self._read(at['POSITION']); tri = self._read(p['indices']).astype(int).reshape(-1, 3) if 'indices' in p else np.arange(len(pos)).reshape(-1, 3)
        m = self.doc.get('materials', [{}])[p['material']] if 'material' in p else {}; pbr = m.get('pbrMetallicRoughness', {})
        t = pbr.get('baseColorTexture'); picture = None
        if t: picture = np.asarray(self.images[self.doc['textures'][t['index']]['source']].convert('RGB'), float) / 255
        return {'pos': pos, 'tri': tri, 'nor': self._read(at['NORMAL']) if 'NORMAL' in at else None, 'col': self._read(at['COLOR_0'])[:, :3] if 'COLOR_0' in at else None,
                'uv': self._read(at[f"TEXCOORD_{t.get('texCoord', 0)}"]) if t else None, 'picture': picture, 'base': np.array(pbr.get('baseColorFactor', [1, 1, 1, 1])[:3], float), 'both': m.get('doubleSided', False), 'material': p.get('material')}

    def find(self, name): return next((i for i, n in enumerate(self.nodes) if n['name'] == name), None)

    def world(self, i, pose=None):
        m = np.eye(4)
        while i is not None:
            n = self.nodes[i]; m = n['local'] @ turn((pose or {}).get(n['name'], {})) @ m; i = n['parent']
        return m

    def under(self, i, name):
        while i is not None:
            if self.nodes[i]['name'] == name: return True
            i = self.nodes[i]['parent']
        return False

    def lod(self, i):
        for name in (self.nodes[i]['name'], self.nodes[i]['mesh_name']):
            if len(name) > 5 and name[-5:-1] == '_LOD': return int(name[-1])

    def is_col(self, i): return any(n.startswith('col_') for n in (self.nodes[i]['name'], self.nodes[i]['mesh_name']))

    def parts(self, lod=0, col=False, pose=None):
        for i, n in enumerate(self.nodes):
            if n['mesh'] is None or (not self.is_col(i) if col else self.is_col(i) or self.lod(i) != lod): continue
            m = self.world(i, pose)
            for p in self.meshes[n['mesh']]:
                yield i, m, {**p, 'pos': p['pos'] @ m[:3, :3].T + m[:3, 3], 'nor': None if p['nor'] is None else p['nor'] @ np.linalg.inv(m[:3, :3])}


def turn(p):
    m = np.eye(4); m[:3, 3] = p.get('move', [0, 0, 0])
    for k, (a, b) in enumerate([(1, 2), (2, 0), (0, 1)]):
        t = np.radians(p.get('turn_' + 'xyz'[k], 0)); r = np.eye(4); r[a, a] = r[b, b] = np.cos(t); r[a, b] = -np.sin(t); r[b, a] = np.sin(t); m = m @ r
    return m


def cube(x0, y0, z0, x1, y1, z1, colour):
    p = np.array([[x, y, z] for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)], float)
    t = np.array([[0, 1, 3], [0, 3, 2], [4, 6, 7], [4, 7, 5], [0, 4, 5], [0, 5, 1], [2, 3, 7], [2, 7, 6], [0, 2, 6], [0, 6, 4], [1, 5, 7], [1, 7, 3]])
    return {'pos': p, 'tri': t, 'nor': None, 'col': None, 'uv': None, 'picture': None, 'base': np.array(colour), 'both': True}


def person(h, x, z):
    k = h / 1.75; c = (.30, .42, .62); s = (.78, .62, .50)
    return [cube(x - .17 * k, 0, z - .08 * k, x - .02 * k, .84 * k, z + .08 * k, c), cube(x + .02 * k, 0, z - .08 * k, x + .17 * k, .84 * k, z + .08 * k, c), cube(x - .21 * k, .84 * k, z - .11 * k, x + .21 * k, 1.46 * k, z + .11 * k, c),
            cube(x - .29 * k, .74 * k, z - .05 * k, x - .22 * k, 1.44 * k, z + .05 * k, s), cube(x + .22 * k, .74 * k, z - .05 * k, x + .29 * k, 1.44 * k, z + .05 * k, s), cube(x - .09 * k, 1.50 * k, z - .10 * k, x + .09 * k, h, z + .10 * k, s)]


def camera(name, lo, hi, near=4.5):
    """Returns (eye, look at, straight-on width in metres or None)."""
    mid = (lo + hi) / 2; x, y, z = hi - lo
    ways = {'front': (0, 0, -1), 'back': (0, 0, 1), 'left': (-1, 0, 0), 'right': (1, 0, 0), 'top': (0, 1, 1e-4), 'side': (-1, 0, 0)}
    if name in ways:
        across, up = {'top': (x, z), 'front': (x, y), 'back': (x, y)}.get(name, (z, y)); return mid + 20 * np.array(ways[name]), mid, 1.25 * max(across, up * 16 / 9)
    if name == 'game': return np.array([mid[0] - near * .62, 1.9, mid[2] + near * .78]), mid, None
    return np.array([float(v) for v in name.split(',')]), mid, None


def draw(parts, eye, look, span=None, size=(1280, 720), back=(196, 202, 206), light=(-.45, .8, .35), overlay=(), grid=True, smooth=2, flat_mask=False):
    """Plain z-buffer. span = width in metres for a straight-on view, None for a 45 degree lens."""
    W, H = size[0] * smooth, size[1] * smooth; f = look - eye; f = f / np.linalg.norm(f); r = np.cross(f, [0, 1, 0]); r /= np.linalg.norm(r); u = np.cross(r, f)
    rgb = np.empty((H, W, 3)); rgb[:] = (np.array(back) / 255) ** 2.2; depth = np.full((H, W), np.inf); hit = np.zeros((H, W), bool); sun = np.array(light, float); sun /= np.linalg.norm(sun)
    def view(p):
        q = p - eye; x, y, z = q @ r, q @ u, q @ f
        if span: return W / 2 + x * W / span, H / 2 - y * W / span, z, np.ones(len(z))
        k = 1 / np.maximum(z, 1e-6); s = W / 2 / np.tan(np.radians(22.5)) * k * 1.0
        return W / 2 + x * s, H / 2 - y * s, z, k
    def fill(p, see=1.0):
        X, Y, Z, K = view(p['pos']); T = p['tri']
        face = np.cross(p['pos'][T[:, 1]] - p['pos'][T[:, 0]], p['pos'][T[:, 2]] - p['pos'][T[:, 0]]); face /= np.maximum(np.linalg.norm(face, axis=1, keepdims=True), 1e-12)
        area = (X[T[:, 1]] - X[T[:, 0]]) * (Y[T[:, 2]] - Y[T[:, 0]]) - (X[T[:, 2]] - X[T[:, 0]]) * (Y[T[:, 1]] - Y[T[:, 0]])
        for n, (a, b, c) in enumerate(T):
            if min(Z[a], Z[b], Z[c]) < .05 or abs(area[n]) < 1e-9 or (area[n] > 0 and not p['both']): continue
            xs, ys = X[[a, b, c]], Y[[a, b, c]]; x0, x1, y0, y1 = max(0, int(np.floor(xs.min()))), min(W - 1, int(np.ceil(xs.max()))), max(0, int(np.floor(ys.min()))), min(H - 1, int(np.ceil(ys.max())))
            if x0 > x1 or y0 > y1: continue
            gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + .5, np.arange(y0, y1 + 1) + .5)
            w1 = ((gx - xs[0]) * (ys[2] - ys[0]) - (xs[2] - xs[0]) * (gy - ys[0])) / area[n]; w2 = ((xs[1] - xs[0]) * (gy - ys[0]) - (gx - xs[0]) * (ys[1] - ys[0])) / area[n]; w0 = 1 - w1 - w2
            ok = (w0 >= -1e-6) & (w1 >= -1e-6) & (w2 >= -1e-6)
            if not ok.any(): continue
            k = np.stack([w0[ok] * K[a], w1[ok] * K[b], w2[ok] * K[c]], 1); z = w0[ok] * Z[a] + w1[ok] * Z[b] + w2[ok] * Z[c] if span else 1 / k.sum(1); k = k / k.sum(1, keepdims=True)
            yy, xx = np.nonzero(ok); yy += y0; xx += x0; near = z < depth[yy, xx] - 1e-6
            if not near.any(): continue
            yy, xx, k, z = yy[near], xx[near], k[near], z[near]; ids = [a, b, c]
            if flat_mask: hit[yy, xx] = True; depth[yy, xx] = z; continue
            colour = np.tile(p['base'], (len(z), 1))
            if p['col'] is not None: colour = colour * (k @ p['col'][ids])
            if p['picture'] is not None:
                uv = k @ p['uv'][ids]; h, w = p['picture'].shape[:2]; colour = colour * p['picture'][np.floor(uv[:, 1] % 1 * h).astype(int) % h, np.floor(uv[:, 0] % 1 * w).astype(int) % w] ** 2.2
            nn = k @ p['nor'][ids] if p['nor'] is not None else np.tile(face[n], (len(z), 1)); nn /= np.maximum(np.linalg.norm(nn, axis=1, keepdims=True), 1e-9)
            if p['both']: nn[(nn @ f) > 0] *= -1
            shade = .34 + .16 * nn[:, 1:2] + .78 * np.clip(nn @ sun, 0, None)[:, None]
            if see < 1: rgb[yy, xx] = rgb[yy, xx] * (1 - see) + colour * see
            else: rgb[yy, xx] = np.clip(colour * shade, 0, 1); depth[yy, xx] = z; hit[yy, xx] = True
    if grid and not flat_mask:
        tiles = [cube(i * .5, -.004, j * .5, i * .5 + .5, -.002, j * .5 + .5, (.42, .43, .42) if (i + j) % 2 else (.50, .51, .50)) for i in range(-8, 8) for j in range(-8, 8)]
        for t in tiles: fill(t)
    for p in parts: fill(p)
    for p in overlay: fill(p, .35)
    if flat_mask: return hit
    img = Image.fromarray((np.clip(rgb, 0, 1) ** (1 / 2.2) * 255).astype(np.uint8))
    return img.resize(size, Image.LANCZOS) if smooth > 1 else img


def bounds(parts): p = np.concatenate([q['pos'] for q in parts]); return p.min(0), p.max(0)


if __name__ == '__main__':
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); a.add_argument('model'); a.add_argument('--from', dest='way', default='game'); a.add_argument('--at'); a.add_argument('--lod', type=int, default=0); a.add_argument('--col', action='store_true')
    a.add_argument('--pose'); a.add_argument('--person', default='1.75@'); a.add_argument('--near', type=float, default=4.5); a.add_argument('--out', default='view.png'); o = a.parse_args()
    m = Model(o.model); pose = json.loads(Path(o.pose).read_text()) if o.pose else None; parts = [p for _, _, p in m.parts(o.lod, pose=pose)]
    if not parts: raise SystemExit(f'No mesh name ends in _LOD{o.lod}.')
    lo, hi = bounds(parts); eye, look, span = camera(o.way, lo, hi, o.near); people = []
    if o.at: at = np.array([float(v) for v in o.at.split(',')]); eye, look = (eye + at - look if span else eye), at
    if o.person != 'none':
        h, at = o.person.split('@'); x, z = [float(v) for v in at.split(',')] if at else (hi[0] + .45, (lo[2] + hi[2]) / 2); people = person(float(h), x, z)
    out = Path(o.out); out.parent.mkdir(parents=True, exist_ok=True)
    over = [{**p, 'base': np.array([.1, .8, .2]), 'col': None, 'picture': None} for _, _, p in m.parts(col=True, pose=pose)] if o.col else []
    draw(parts + people, eye, look, span, overlay=over).save(out)
    print(f"{out}  {sum(len(p['tri']) for p in parts)} triangles in LOD{o.lod}")
