"""For the grader only. python3 evaluation/auditions/props/check.py <candidate folder> <folder for pictures>"""
import sys
from pathlib import Path
sys.dont_write_bytecode = True
from bench import *

folder, shots = Path(sys.argv[1]), Path(sys.argv[2]); m = Model(folder / 'handcart.glb'); near = [p for _, _, p in m.parts(0)]
if not near: raise SystemExit('FAIL no mesh name ends in _LOD0')
names = [n['name'] for n in m.nodes]; need = ['handcart', 'wheel_L', 'wheel_R', 'drop_board', 'grip_L', 'grip_R', 'box_1', 'box_2', 'box_3', 'box_4', 'col_1']
say('--- names'); missing = [n for n in need if n not in names]; say(ok(not missing), 'missing nodes:', missing or 'none'); bad = clean_nodes(m); say(ok(not bad), 'turned or scaled at rest:', bad or 'none')
lo, hi = bounds(near); say(f'size: {hi[0] - lo[0]:.3f} wide, {hi[1] - lo[1]:.3f} high, {hi[2] - lo[2]:.3f} long. Root {place(m, "handcart")}. Lowest point {mm(lo[1])}')

say('\n--- 1 gates'); wide = 2 * max(-lo[0], hi[0]); say(f'{ok(wide <= .7805)} width with hubs {wide:.3f} m. The sea wall gate is 0.84, less 0.03 on each side: 0.780')

say('\n--- 2 moving parts'); axle = None; hubs = {}
for side, n in ((-1, 'wheel_L'), (1, 'wheel_R')):
    c = place(m, n); w = points(below(m, n)) if c is not None else []
    if not len(w): say('FAIL', n, 'has no mesh under it'); continue
    r = np.hypot(w[:, 1] - c[1], w[:, 2] - c[2]); a = np.arctan2(w[:, 1] - c[1], w[:, 2] - c[2]); rim = np.array([r[(a > t) & (a <= t + np.pi / 6)].max(initial=0) for t in np.linspace(-np.pi, np.pi, 12, endpoint=False)]); R = r.max(); axle = c; hubs[n] = w
    say(f'{ok(c[0] * side > 0 and rim.min() > .95 * R)} {n} at {np.round(c, 3).tolist()}, radius {R:.4f} m, rim even within {(1 - rim.min() / R):.1%} (an off-centre pivot shows here)')
    say(f'{ok(abs(2 * np.pi * R - 2.07) <= .062)} one turn rolls {2 * np.pi * R:.3f} m (animation 2.07, 3% allowed), lowest point {mm(w[:, 1].min())}, {ok(abs(w[:, 1].min()) <= .005)}')
if place(m, 'drop_board') is not None and below(m, 'drop_board'):
    c = place(m, 'drop_board'); shut = points(below(m, 'drop_board')); way = {'drop_board': {'turn_x': -180}}; hang = points(below(m, 'drop_board', pose=way)); half = points(below(m, 'drop_board', pose={'drop_board': {'turn_x': -90}}))
    say(f'{ok(abs(shut[:, 1].min() - c[1]) <= .02)} drop_board turns {mm(c[1] - shut[:, 1].min())} above its lower edge; closed it stands {mm(shut[:, 1].max() - c[1])} high'); say(f'{ok(hang[:, 1].min() >= .0995)} open it hangs {mm(hang[:, 1].min())} above the ground (needs 100 mm)'); say(f'{ok(half[:, 2].min() < lo[2])} half open it sticks out to the front')
    rest = dense(outside(m, ['drop_board']), .015); a, b = hang.min(0) + .004, hang.max(0) - .004; say(f'{ok(not in_box(rest, a, b).any())} open, it cuts through other parts at {int(in_box(rest, a, b).sum())} sample points')

say('\n--- 3 cargo'); body = dense(outside(m, ['wheel_L', 'wheel_R']), .015); half = np.array([.14, .14, .21]); at = [place(m, f'box_{k}') for k in range(1, 5)]
for k, c in enumerate(at):
    if c is None: say(f'FAIL box_{k + 1} missing'); continue
    cut = in_box(body, c - half + .002, c + half - .002).sum(); under = body[(np.abs(body[:, 0] - c[0]) < .12) & (np.abs(body[:, 2] - c[2]) < .19) & (body[:, 1] < c[1])]; gap = c[1] - .14 - under[:, 1].max() if len(under) else 9
    clash = [j + 1 for j, o in enumerate(at) if o is not None and j != k and (np.abs(o - c) < 2 * half - .001).all()]; say(f'{ok(not cut and -.003 <= gap <= .01 and not clash)} box_{k + 1} at {np.round(c, 3).tolist()}: {cut} sample points of the cart inside it, {mm(gap)} above the floor, overlaps {clash or "none"}')
if all(c is not None for c in at):
    top = min(c[1] for c in at) - .14; low = [body[(body[:, 0] * s > .2) & (np.abs(body[:, 2] - at[0][2]) < .2)][:, 1].max(initial=0) - top for s in (-1, 1)]; say(f'{ok(min(low) >= .15)} sides stand {mm(min(low))} above the floor (needs 150 mm)')

say('\n--- 4 hands and legs')
g = [place(m, n) for n in ('grip_L', 'grip_R')]
if axle is not None and all(c is not None for c in g):
    t = np.radians(4); lift = lambda p: np.stack([p[:, 0], axle[1] + (p[:, 1] - axle[1]) * np.cos(t) + (p[:, 2] - axle[2]) * np.sin(t), axle[2] - (p[:, 1] - axle[1]) * np.sin(t) + (p[:, 2] - axle[2]) * np.cos(t)], 1); h = lift(np.array(g)); allp = dense(outside(m, ['wheel_L', 'wheel_R', 'drop_board']), .01)
    say(f'{ok(np.abs(h[:, 1] - .74).max() <= .02)} hands when she pushes: {h[0, 1]:.3f} and {h[1, 1]:.3f} m up (animation 0.74, 0.02 allowed). At rest {g[0][1]:.3f}'); say(f'{ok(abs(g[1][0] - g[0][0] - .5) <= .02)} hands {g[1][0] - g[0][0]:.3f} m apart (0.50)')
    for n, c in zip(('grip_L', 'grip_R'), g):
        q = allp[(np.abs(allp[:, 2] - c[2]) < .03) & (np.hypot(allp[:, 0] - c[0], allp[:, 1] - c[1]) < .06)]; size = (q.max(0) - q.min(0))[:2] if len(q) else [0, 0]; say(f'{ok(len(q) > 0 and .022 <= min(size) and max(size) <= .055)} {n}: wood in her hand is {mm(size[0])} by {mm(size[1])}')
    z = min(c[2] for c in g); leg = allp[(np.abs(allp[:, 0]) < .2) & (allp[:, 1] > .05) & (allp[:, 1] < .7) & (allp[:, 2] > z - .45) & (allp[:, 2] < z + .3)]; say(f'{ok(not len(leg))} parts of the cart in the 0.45 m she needs for her legs: {len(leg)} sample points'); up = lift(allp); say(f'{ok(up[:, 1].min() >= .01)} lifted by 4 degrees, the lowest part of the body is {mm(up[:, 1].min())} above the ground'); say(f'{ok(abs(allp[:, 1].min()) <= .01)} at rest the legs reach {mm(allp[:, 1].min())}')

say('\n--- 5 cost'); cost(m, (3500, 1200, 500)); outline(m)
cols = [p for _, _, p in m.parts(col=True)]; say(f'{ok(1 <= len(cols) <= 5 and all(count([c]) == 12 for c in cols))} {len(cols)} collision shapes, triangles {[count([c]) for c in cols]}')
if cols: a, b = bounds(cols); say(f'{ok(np.abs(a[0] - lo[0]) <= .05 and np.abs(b[0] - hi[0]) <= .05 and abs(a[2] - lo[2]) <= .08)} collision reaches x {a[0]:.2f} to {b[0]:.2f}, z {a[2]:.2f} to {b[2]:.2f}, y {a[1]:.2f} to {b[1]:.2f}; the model x {lo[0]:.2f} to {hi[0]:.2f}, z {lo[2]:.2f} to {hi[2]:.2f}, top {hi[1]:.2f}')
say('\n--- 6 solid'); solid(m)
say(''); z = max((c[2] for c in g if c is not None), default=1) + .12; oda = [(1.58, 0, z)]; open_ = {'drop_board': {'turn_x': -180}}
picture(m, shots / 'game.png', people=oda); picture(m, shots / 'corner.png', '-1.5,1.4,-2.0', people=oda); picture(m, shots / 'side.png', 'left', people=oda); picture(m, shots / 'front.png', 'front'); picture(m, shots / 'top.png', 'top'); picture(m, shots / 'open.png', '-1.5,1.2,-2.0', pose=open_)
picture(m, shots / 'lod1.png', lod=1, near=12); picture(m, shots / 'lod2.png', lod=2, near=30); picture(m, shots / 'lod2-close.png', lod=2)
c = place(m, 'grip_L')
if c is not None: picture(m, shots / 'grips.png', f'{c[0] - .7},{c[1] + .8},{c[2] + .8}', at=[0, c[1] - .1, c[2] - .15])
if cols: picture(m, shots / 'collision.png', extra=[{**p, 'base': np.array([.1, .8, .2]), 'col': None, 'picture': None} for p in cols])
