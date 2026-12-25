"""For the grader only. python3 evaluation/auditions/props/blind/check.py <candidate folder> <folder for pictures>"""
import json, sys
from pathlib import Path
sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from bench import *

folder, shots = Path(sys.argv[1]), Path(sys.argv[2]); m = Model(folder / 'crane.glb'); rest = [p for _, _, p in m.parts(0)]
if not rest: raise SystemExit('FAIL no mesh name ends in _LOD0')
card = json.loads((folder / 'crane.json').read_text()) if (folder / 'crane.json').exists() else {}; say('crane.json', card or 'MISSING'); luff = card.get('working_boom', -30)
say('--- names'); want = {'crane': None, 'slew': 'crane', 'boom': 'slew', 'tip': 'boom', 'drum': 'slew', 'crank': 'slew', 'grip_1': 'crank', 'grip_2': 'crank', 'hook': 'crane'}
for n, up in want.items():
    i = m.find(n)
    if i is None: say('FAIL missing', n)
    elif up and not m.under(m.nodes[i]['parent'], up): say(f'FAIL {n} is not under {up}')
bad = clean_nodes(m); say(ok(not bad), 'turned or scaled at rest:', bad or 'none'); say('root at', place(m, 'crane'), ' slew', place(m, 'slew'), ' boom', place(m, 'boom'), ' tip', place(m, 'tip'), ' drum', place(m, 'drum'), ' crank', place(m, 'crank'))
lo, hi = bounds(rest); say(f'travelling size: x {lo[0]:.3f} to {hi[0]:.3f}, y {lo[1]:.3f} to {hi[1]:.3f}, z {lo[2]:.3f} to {hi[2]:.3f}')

say('\n--- 1 tunnel, travelling (deck 1.05 above the rail, 0.05 spare)')
p = dense(rest, .02); h = p[:, 1] + 1.05 + .05; line = np.array([[0, 1.25], [2.35, 1.25], [2.75, 1.0], [3.05, .6]]); room = np.where(h > 3.05, -1, np.interp(h, line[:, 0], line[:, 1])) - np.abs(p[:, 0]) - .05; k = int(np.argmin(room))
say(f'{ok(room.min() >= -.0005)} highest point {hi[1]:.3f} above the deck = {hi[1] + 1.05:.3f} above the rail (limit 3.000), {(room < -.0005).mean():.1%} of the surface is outside. Worst place {np.round(p[k], 2).tolist()}, side room there {mm(room[k])}')
say(f'{ok(lo[2] >= -.95 and hi[2] <= 3.35)} along the wagon {lo[2]:.3f} to {hi[2]:.3f} (limits -0.950 to 3.350)'); say(f'{ok(lo[1] >= -.005)} lowest point {mm(lo[1])}')

say(f'\n--- 2 working: slew 90, boom {luff}'); pose = {'slew': {'turn_y': 90}, 'boom': {'turn_x': luff}}; tip = place(m, 'tip', pose); hook = place(m, 'hook')
if tip is not None and hook is not None:
    pose['hook'] = {'move': (tip + [0, -.05, 0] - hook).tolist()}; say(f'{ok(-45 <= luff <= -5)} angle allowed'); say(f'{ok(abs(tip[0] - 2.6) <= .05 and abs(tip[2]) <= .05)} hook hangs {tip[0]:.3f} m from the post, {tip[2]:.3f} to the side (needs 2.60, 0.05 allowed)'); say(f'     tip {tip[1]:.3f} above the deck = {tip[1] + 1.05:.3f} above the rail (the director wants more than 4)')
    b = points(below(m, 'hook', pose=pose)); say(f'{ok(len(b) and b[:, 1].min() >= 2.30)} bottom of the raised hook {b[:, 1].min():.3f} above the deck (needs 2.30)'); say(f'{ok(points(below(m, "hook"))[:, 1].min() >= 0)} at rest the hook hangs {points(below(m, "hook"))[:, 1].min():.3f} above the deck')
    w = dense([q for i, _, q in m.parts(0, pose=pose) if not m.under(i, 'hook')], .02); q = w[(w[:, 0] >= .9) & (w[:, 0] <= 2.3) & (np.abs(w[:, 2]) < .3)]; low = q[:, 1].min() if len(q) else 9; say(f'{ok(low >= 2.01)} lowest part over the walkway {low:.3f} (Bram 1.86, cap 0.05, room 0.10: 2.01)')
    inside = []
    for i, n in enumerate(m.nodes):
        if n['mesh'] is None or not m.is_col(i): continue
        w4 = m.world(i, pose); v = np.concatenate([q['pos'] for q in m.meshes[n['mesh']]]); a, b = v.min(0), v.max(0); g = np.array([[x, y, z] for x in np.linspace(.9, 2.3, 29) for y in np.linspace(.02, 1.96, 20) for z in np.linspace(-.25, .25, 6)]); loc = (g - w4[:3, 3]) @ w4[:3, :3]; hit = in_box(loc, a, b).sum()
        if hit: inside.append(n['name'])
    say(f'{ok(not inside)} collision in the walkway while it works: {inside or "none"}')
    cols = [(i, q) for i, _, q in m.parts(col=True)]; boom = m.find('boom'); say(f'{ok(1 <= len(cols) <= 8 and all(count([c]) == 12 for _, c in cols))} {len(cols)} collision boxes: {[m.nodes[i]["name"] + " under " + m.nodes[m.nodes[i]["parent"]]["name"] for i, _ in cols if m.nodes[i]["parent"] is not None]}')
    solidp = dense([q for _, _, q in m.parts(0, pose=pose)], .05); far = {}
    for i, c in [(i, q) for i, _, q in m.parts(col=True, pose=pose)]:
        g = dense([c], .1); d = np.array([np.linalg.norm(solidp - o, axis=1).min() for o in g]).max(); far[m.nodes[i]['name']] = round(float(d), 2)
    say(f'{ok(max(far.values(), default=9) <= .3)} farthest that each collision box stands off from the crane, working: {far} (0.30 at most)')
    post = dense(rest, .03); post = post[(np.hypot(post[:, 0], post[:, 2]) < .2) & (post[:, 1] < 1.6)]; got = np.zeros(len(post), bool)
    for _, c in cols: got |= in_box(post, c['pos'].min(0) - .03, c['pos'].max(0) + .03)
    if len(post): say(f'{ok(got.mean() > .8)} {got.mean():.0%} of the post is inside collision')

say('\n--- 3 moving parts')
def ring(name, only=None):
    c, v = place(m, name), points(below(m, name)); r = np.hypot(v[:, 1] - c[1], v[:, 2] - c[2]); return c, v, r, np.arctan2(v[:, 1] - c[1], v[:, 2] - c[2])
def rim(name, x, bins=7200):
    """Cut the part at x. The farthest radius in each of many directions round its axle."""
    c = place(m, name); T = tris(below(m, name)); T = T[(T[:, :, 0].min(1) < x) & (T[:, :, 0].max(1) > x)]; far = np.zeros(bins)
    for t in T:
        q = [t[a] + (t[b] - t[a]) * (x - t[a][0]) / (t[b][0] - t[a][0]) for a, b in ((0, 1), (1, 2), (2, 0)) if (t[a][0] - x) * (t[b][0] - x) < 0]
        if len(q) != 2: continue
        k = np.linspace(0, 1, 400)[:, None]; s = q[0] + (q[1] - q[0]) * k - c; r = np.hypot(s[:, 1], s[:, 2]); np.maximum.at(far, (np.arctan2(s[:, 2], s[:, 1]) / (2 * np.pi) * bins).astype(int) % bins, r)
    for _ in range(40):
        gap = far == 0
        if not gap.any() or gap.all(): break
        far[gap] = np.maximum(np.roll(far, 1), np.roll(far, -1))[gap]
    return far
if all(place(m, n) is not None and below(m, n) for n in ('drum', 'crank')):
    dc, dv, dr, da = ring('drum'); cc, cv, cr, ca = ring('crank'); C = np.hypot(*(dc - cc)[1:]); big = dr.max(); wide = dv[dr > big - .004]; x0, x1 = wide[:, 0].min(), wide[:, 0].max()
    spread = np.array([dr[(da > t) & (da <= t + np.pi / 6)].max(initial=0) for t in np.linspace(-np.pi, np.pi, 12, endpoint=False)]); say(f'{ok(spread.min() > .97 * big)} drum turns about its own middle: rim even within {1 - spread.min() / big:.1%}'); say(f'     slew axis at x {place(m, "slew")[0]:.3f}, z {place(m, "slew")[2]:.3f} (the post must be round this line)')
    prof = [f'{x:.2f}: {rim("drum", x).max():.3f}' for x in np.linspace(dv[:, 0].min(), dv[:, 0].max(), 13)[1:-1]]
    say('     drum, outer radius along x:', '  '.join(prof))
    say('\n--- 4 winding'); z1, z2, rd = card.get('small_wheel_teeth', 0), card.get('big_wheel_teeth', 0), card.get('drum_radius', 0)
    if z1 and z2 and rd:
        up = 2 * np.pi * (rd + .007) * z1 / z2; say(f'{ok(abs(up - .10) <= .002)} one turn lifts {up:.4f} m by crane.json, rope 0.014 thick on a drum of {rd:.4f} (needs 0.100, 2% allowed)')
        mod = 2 * C / (z1 + z2); xm = (x0 + x1) / 2; one, two = rim('drum', xm), rim('crank', xm); big, small = one.max(), two.max()
        say(f'     axles {C:.4f} m apart, tooth size {mod * 1000:.2f} mm. Cut at x {xm:.3f}: big wheel radius {big:.4f} (expected about {mod * (z2 / 2 + 1):.4f}), small wheel {small:.4f} (about {mod * (z1 / 2 + 1):.4f})')
        say(f'{ok(abs(big / (mod * (z2 / 2 + 1)) - 1) < .04 and abs(small / (mod * (z1 / 2 + 1)) - 1) < .12)} the sizes of the wheels fit the teeth and the axles'); say(f'{ok(0 < big + small - C <= 2.6 * mod)} the teeth reach {mm(big + small - C)} into each other (0 to {mm(2.6 * mod)})')
        def teeth(f): f = np.median([np.roll(f, k) for k in range(-6, 7)], 0); h = f > (f.max() + max(f.min(), f.max() - 3 * mod)) / 2; return int((h & ~np.roll(h, 1)).sum())
        say(f'{ok(teeth(one) == z2 and teeth(two) == z1)} teeth counted on the model: big {teeth(one)} (crane.json {z2}), small {teeth(two)} (crane.json {z1})')
        y, z = np.meshgrid(np.linspace(cc[1] - small, cc[1] + small, 500), np.linspace(cc[2] - small, cc[2] + small, 500)); at = lambda f, c: np.hypot(y - c[1], z - c[2]) < f[(np.arctan2(z - c[2], y - c[1]) / (2 * np.pi) * len(f)).astype(int) % len(f)]
        both = (at(one, dc) & at(two, cc)).sum(); lens = ((np.hypot(y - dc[1], z - dc[2]) < big) & (np.hypot(y - cc[1], z - cc[2]) < small)).sum(); say(f'{ok(both < .15 * max(1, lens))} teeth of one wheel inside teeth of the other: {both / max(1, lens):.0%} of the place where they meet (0 to 15%)')
    say('\n--- 5 crank'); g = [place(m, n) for n in ('grip_1', 'grip_2')]
    if all(c is not None for c in g):
        still = dense([q for i, _, q in m.parts(0) if not m.under(i, 'crank') and not m.under(i, 'hook')], .015); own = dense(below(m, 'crank'), .01); still2 = dense([q for i, _, q in m.parts(0, pose={'boom': {'turn_x': luff}}) if not m.under(i, 'crank') and not m.under(i, 'hook')], .015)
        for n, c in zip(('grip_1', 'grip_2'), g):
            R = np.hypot(c[1] - cc[1], c[2] - cc[2]); say(f'{ok(.25 <= R <= .40 and cc[1] - R >= .45 and cc[1] + R <= 1.22)} {n}: arm {R:.3f}, hand between {cc[1] - R:.3f} and {cc[1] + R:.3f} above the deck (0.45 to 1.22, Ines)')
            near = 9
            for t in np.linspace(0, 2 * np.pi, 48, endpoint=False):
                o = np.array([c[0], cc[1] + (c[1] - cc[1]) * np.cos(t) - (c[2] - cc[2]) * np.sin(t), cc[2] + (c[1] - cc[1]) * np.sin(t) + (c[2] - cc[2]) * np.cos(t)]); near = min(near, np.linalg.norm(still - o, axis=1).min(), np.linalg.norm(still2 - o, axis=1).min())
            say(f'{ok(near >= .099)} {n}: nearest other part in a whole turn {mm(near)} (needs 100 mm)'); q = own[(np.abs(own[:, 0] - c[0]) < .06) & (np.hypot(own[:, 1] - c[1], own[:, 2] - c[2]) < .05)]; say(f'{ok(len(q) > 0)} {n}: there is a handle in the hand, {mm(np.ptp(q[:, 1])) if len(q) else 0} thick')
        say(f'{ok(g[0][0] * g[1][0] < 0)} one handle at each end: x {g[0][0]:.2f} and {g[1][0]:.2f}')

say('\n--- 6 cost'); cost(m, (8000, 2500, 600), 8); outline(m, pose={'boom': {'turn_x': luff}}); solid(m)
say('\n--- 7 yellow'); seen = {}
for i, _, q in m.parts(0):
    t = q['tri']; c = np.tile(q['base'], (len(t), 1)) * (q['col'][t].mean(1) if q['col'] is not None else 1)
    if q['picture'] is not None: uv = q['uv'][t].mean(1); hh, ww = q['picture'].shape[:2]; c = c * q['picture'][np.floor(uv[:, 1] % 1 * hh).astype(int) % hh, np.floor(uv[:, 0] % 1 * ww).astype(int) % ww] ** 2.2
    c = np.clip(c, 0, 1) ** (1 / 2.2); v = c.max(1); d = v - c.min(1); hue = np.where(d > 0, 60 * (c[:, 1] - c[:, 2]) / np.maximum(d, 1e-9), 0); yes = (c[:, 0] >= c[:, 1]) & (c[:, 1] > c[:, 2]) & (hue > 38) & (hue < 66) & (d / np.maximum(v, 1e-9) > .5) & (v > .45)
    if yes.any(): v = q['pos'][t[yes]].reshape(-1, 3); area = np.linalg.norm(np.cross(q['pos'][t[yes, 1]] - q['pos'][t[yes, 0]], q['pos'][t[yes, 2]] - q['pos'][t[yes, 0]]), axis=1).sum() / 2; seen[m.nodes[i]['name']] = f'{area:.3f} m2, from {np.round(v.min(0), 2).tolist()} to {np.round(v.max(0), 2).tolist()}'
say('     yellow surfaces:', seen or 'none'); say('')

bram, ines = (1.86, 1.6, .0), (1.50, -.9, -.5); picture(m, shots / 'travelling.png', people=[(1.86, 1.2, 1.2)], near=6); picture(m, shots / 'travelling-side.png', 'right'); picture(m, shots / 'travelling-front.png', 'front'); picture(m, shots / 'working.png', '5.0,1.9,7.4', pose=pose, people=[bram]); picture(m, shots / 'working-front.png', 'front', pose=pose, people=[bram]); picture(m, shots / 'working-low.png', '6.4,0.9,-5.0', pose=pose, people=[bram])
c = place(m, 'drum')
if c is not None: 
    for name, side in (('gears', 1), ('gears-other-side', -1)): picture(m, shots / f'{name}.png', f'{c[0] + 1.7 * side},{c[1] + .7},{c[2] - .9}', at=c + [0, .1, 0])
cols = [q for _, _, q in m.parts(col=True, pose=pose)]
if cols: picture(m, shots / 'collision.png', '5.0,1.9,7.4', pose=pose, people=[bram], extra=[{**q, 'base': np.array([.1, .8, .2]), 'col': None, 'picture': None} for q in cols])
for l, d in ((1, 15), (2, 40)): picture(m, shots / f'lod{l}.png', lod=l, near=d); picture(m, shots / f'lod{l}-close.png', lod=l, near=6)
