"""For the graders of both props sets. Measures a glTF model with the reader in fixtures/view.py."""
import sys
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent / 'fixtures'))
import view
from view import Model, bounds, camera, draw, person

def say(*a): print(*a, flush=True)
def mm(v): return f'{v * 1000:.0f} mm'
def ok(b): return 'ok  ' if b else 'FAIL'
def points(parts): return np.concatenate([p['pos'][p['tri']].reshape(-1, 3) for p in parts])
def tris(parts): return np.concatenate([p['pos'][p['tri']] for p in parts])
def count(parts): return sum(len(p['tri']) for p in parts)

def dense(parts, step=.01):
    """Points on every surface, at most about `step` apart."""
    out = []
    for t in tris(parts):
        n = int(min(200, np.ceil(max(np.linalg.norm(t[1] - t[0]), np.linalg.norm(t[2] - t[0]), np.linalg.norm(t[2] - t[1])) / step))) or 1
        i, j = np.mgrid[0:n + 1, 0:n + 1]; keep = i + j <= n; a, b = i[keep] / n, j[keep] / n; out.append(t[0] + a[:, None] * (t[1] - t[0]) + b[:, None] * (t[2] - t[0]))
    return np.concatenate(out)

def in_box(p, lo, hi): return ((p > lo) & (p < hi)).all(1)

def clean_nodes(m):
    """Nodes with a turn or a scale in the rest pose."""
    return [n['name'] for n in m.nodes if not np.allclose(n['local'][:3, :3], np.eye(3), atol=1e-4)]

def place(m, name, pose=None):
    i = m.find(name); return None if i is None else m.world(i, pose)[:3, 3]

def below(m, name, lod=0, pose=None): return [p for i, _, p in m.parts(lod, pose=pose) if m.under(i, name)]
def outside(m, names, lod=0, pose=None): return [p for i, _, p in m.parts(lod, pose=pose) if not any(m.under(i, n) for n in names)]

def cost(m, limits, calls=None, materials=2):
    for lod, most in enumerate(limits):
        parts = [p for _, _, p in m.parts(lod)]; n = count(parts)
        say(f'{ok(0 < n <= most)} LOD{lod}: {n} triangles (limit {most}), {len(parts)} draw calls' + (f' (limit {calls})' if calls and lod == 0 else ''))
        if calls and lod == 0 and len(parts) > calls: say('FAIL draw calls')
    used = {p['material'] for l in range(3) for _, _, p in m.parts(l)}; say(f'{ok(len(used) <= materials)} {len(used)} materials (limit {materials}), pictures: {[i.size for i in m.images] or "none"}')

def solid(m, lod=0):
    """Every separate piece: is it closed, does it face outwards, and does it touch something else?"""
    pieces = []
    for i, _, p in m.parts(lod):
        key = np.round(p['pos'], 5); _, back = np.unique(key, axis=0, return_inverse=True); back = back.reshape(-1); t = back[p['tri']]; q = np.zeros((back.max() + 1, 3)); q[back] = p['pos']
        root = np.arange(len(q))
        def find(a):
            while root[a] != a: root[a] = root[root[a]]; a = root[a]
            return a
        for a, b, c in t:
            ra = find(a)
            for o in (b, c): root[find(o)] = ra
        owner = np.array([find(a) for a in t[:, 0]])
        for o in np.unique(owner):
            f = t[owner == o]; f = f[(f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])]
            if not len(f): continue
            edges = {}
            for a, b, c in f:
                for e in ((a, b), (b, c), (c, a)): edges[e] = edges.get(e, 0) + 1
            loose = sum(1 for (a, b), n in edges.items() if edges.get((b, a), 0) != n)
            v = q[f]; mid = v.reshape(-1, 3).mean(0); vol = np.einsum('ij,ij->i', v[:, 0] - mid, np.cross(v[:, 1] - mid, v[:, 2] - mid)).sum() / 6
            pieces.append({'node': m.nodes[i]['name'], 'tri': v, 'open': loose, 'volume': vol, 'lo': v.reshape(-1, 3).min(0), 'hi': v.reshape(-1, 3).max(0)})
    turned = [p for p in pieces if p['volume'] < -1e-9]; gaps = [p for p in pieces if p['open']]
    alone = [p for k, p in enumerate(pieces) if not any(k != j and (p['lo'] <= o['hi'] + .002).all() and (p['hi'] >= o['lo'] - .002).all() for j, o in enumerate(pieces))]
    where = lambda ps: ', '.join(f"{p['node']} near {np.round((p['lo'] + p['hi']) / 2, 2).tolist()}" for p in ps[:4])
    say(f'{ok(not turned)} {len(pieces)} separate pieces, facing inwards: {len(turned)} {where(turned)}'); say(f'{ok(not gaps)} with open or badly joined edges: {len(gaps)} {where(gaps)}'); say(f'{ok(not alone)} floating free (nothing within 2 mm of their box): {len(alone)} {where(alone)}')
    share = [(a, b) for a, b in same_plane(m, lod)]; say(f'{ok(len(share) < 1)} places where two faces lie in the same plane and overlap (flicker): {len(share)} {share[:3]}')

def same_plane(m, lod):
    """Coarse: larger faces that face the same way, in the same plane within 0.2 mm, from different pieces, that overlap by more than 1 cm each way."""
    T = tris([p for _, _, p in m.parts(lod)]); n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]); size = np.linalg.norm(n, axis=1); T, n = T[size > 4e-4], n[size > 4e-4] / size[size > 4e-4][:, None]; d = np.einsum('ij,ij->i', n, T[:, 0]); found = []
    for i in range(len(T)):
        near = np.nonzero((n @ n[i] > .99999) & (np.abs(d - d[i]) < 2e-4))[0]
        for j in near[near > i]:
            k = int(np.argmax(np.abs(n[i]))); ax = [a for a in range(3) if a != k]
            if overlap(T[i][:, ax], T[j][:, ax]) > 1e-4: found.append((np.round(T[i].mean(0), 2).tolist(), np.round(T[j].mean(0), 2).tolist()))
    return found

def overlap(a, b):
    """Area shared by two flat triangles."""
    def cross(u, v): return u[0] * v[1] - u[1] * v[0]
    if cross(b[1] - b[0], b[2] - b[0]) < 0: b = b[::-1]
    poly = list(a)
    for k in range(3):
        p, q = b[k], b[(k + 1) % 3]; out = []
        for i in range(len(poly)):
            c, e = poly[i], poly[(i + 1) % len(poly)]; sc, se = cross(q - p, c - p), cross(q - p, e - p)
            if sc >= 0: out.append(c)
            if (sc >= 0) != (se >= 0): out.append(c + (e - c) * sc / (sc - se))
        poly = out
        if len(poly) < 3: return 0
    x, y = np.array(poly).T; return abs(np.dot(x, np.roll(y, 1)) - np.dot(y, np.roll(x, 1))) / 2

def outline(m, needs=(.90, .75), pose=None):
    """How much of the outline of the near version the far ones keep, from three sides."""
    lo, hi = bounds([p for _, _, p in m.parts(0, pose=pose)])
    for lod in (1, 2):
        got = []
        for way in ('left', 'front', 'game'):
            eye, look, span = camera(way, lo, hi); a, b = [draw([p for _, _, p in m.parts(l, pose=pose)], eye, look, span, (640, 360), smooth=1, flat_mask=True) for l in (0, lod)]; got.append((a & b).sum() / max(1, (a | b).sum()))
        say(f'{ok(min(got) >= needs[lod - 1])} LOD{lod} keeps {min(got):.0%} of the outline (needs {needs[lod - 1]:.0%})')

def picture(m, file, way='game', lod=0, pose=None, people=(), near=4.5, extra=(), at=None):
    parts = [p for _, _, p in m.parts(lod, pose=pose)]
    if not parts: return
    lo, hi = bounds(parts); eye, look, span = camera(way, lo, hi, near); look = look if at is None else np.array(at); file = Path(file); file.parent.mkdir(parents=True, exist_ok=True)
    draw(parts + [q for h, x, z in people for q in person(h, x, z)], eye, look, span, overlay=extra).save(file); say('picture', file)
