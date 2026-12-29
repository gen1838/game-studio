"""Doorstep, "Packed since May": plain boxes under one dull cloth, tied with string, standing against a house wall. For environment A. By props.
Run: RAW=<folder> <python with bpy> packed.py , then SOURCE=<folder> PROPS_OUT=<folder> round.py packed packed_few
Origin: ground, middle of the flat back; front to +Z in the game (here -Y). Nothing on it may catch the eye: no letters, no strong colour.
"""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from market import AT, OAK, ROPE, Model, crate, start, export
DULL = "#a59b86"


def under_cloth(boxes, wide, deep, strings, bare, seed):
    """boxes: x from, x to, depth, height. bare: how wide the piece at the right end is where the cloth has slipped up."""
    m, d = Model(), random.Random(seed)
    left, right = -wide / 2, wide / 2
    def high(x, y):                                                  # the cloth hangs from box to box
        return max([h - max(0, -y - t) * 1.1 for a, b, t, h in boxes if a - .07 < x < b + .07] or [.3]) + .035
    for k, (a, b, t, h) in enumerate(boxes):
        crate(m, b - a - .02, t - .06, h - .02, AT((a + b) / 2, -t / 2, 0), k)
    xs = sorted({left - .03, right + .03} | {b + s for _, b, _, _ in boxes[:-1] for s in (-.20, -.05, .05, .20)})
    n, ys = len(xs) - 1, [0, -deep * .4, -deep * .86, -deep + .02]
    p, f = [], []
    for y in ys:
        p += [(x, y, high(x, y)) for x in xs]
    row = n + 1
    for j in range(3):
        f += [(j * row + i + 1, j * row + i, (j + 1) * row + i, (j + 1) * row + i + 1) for i in range(n)]
    rim = [j * row for j in range(3)] + [3 * row + i for i in range(n + 1)] + [j * row + n for j in (2, 1, 0)]     # left side, front, right side
    count = len(rim)
    for ring in (1, 2):                                              # hangs down in folds
        for q, r in enumerate(rim):
            x, y, z = p[r]
            hem = .10 + d.uniform(0, .07) + (.38 * min(1, max(0, (x - right + bare) / (bare * .45))) if y < -deep * .5 else 0)
            out = (.012 if ring == 1 else .035) + (.035 * ring / 2 if q % 2 else 0)
            sx, sy = (-1 if x < left else 1 if x > right else 0), (-1 if y < -deep + .1 else 0)
            p.append((x + sx * out, y + sy * out if y < 0 else 0, z - .12 if ring == 1 else hem))
    base = 4 * row
    for a, b in ((rim, range(base, base + count)), (range(base, base + count), range(base + count, base + 2 * count))):
        f += [(a[i], b[i], b[i + 1], a[i + 1]) for i in range(count - 1)]
    inner = len(p)                                                   # inside and back: closed, nobody sees it
    p.append((0, -.02, min(h for *_, h in boxes) * .5))
    p.append((0, 0, .3))
    hem = [base + count + i for i in range(count)]
    f += [(hem[i + 1], hem[i], inner) for i in range(count - 1)]
    back = [hem[-1], base + count - 1] + [i for i in range(n, -1, -1)] + [base, hem[0]]
    f += [(back[i + 1], back[i], inner + 1) for i in range(len(back) - 1)] + [(inner, hem[0], inner + 1), (hem[-1], inner, inner + 1)]
    m.part(p, f, DULL)
    for x in strings:
        way = [(x, -.01, high(x, 0) + .012), (x, -deep * .4, high(x, -deep * .4) + .014), (x, -deep * .86, high(x, -deep * .86) + .014), (x, -deep - .01, high(x, -deep) + .012), (x, -deep - .055, high(x, -deep) - .14), (x, -deep - .085, .20)]
        m.tube(way, .013, 4, ROPE)
    return m


def far(boxes):
    m = Model()
    for a, b, t, h in boxes:
        m.box((a - .02, -t - .02, 0), (b + .02, 0, h + .02), DULL)
    return m


FOUR = [(-1.17, -.52, 1.10, .92), (-.52, .22, 1.22, 1.36), (.22, .74, 1.05, 1.02), (.74, 1.17, 1.16, .70)]
TWO = [(-.67, .10, .92, 1.16), (.10, .67, .94, .72)]
if __name__ == "__main__":
    for name, boxes, made in (("packed", FOUR, lambda: under_cloth(FOUR, 2.34, 1.22, (-.82, -.12, .50), .55, 5)), ("packed_few", TWO, lambda: under_cloth(TWO, 1.34, .95, (-.28, .30), .45, 8))):
        start(); made().object(name); far(boxes).object("far_" + name); export(name)
