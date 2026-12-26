"""Shrug's prize pumpkin: many lie on the island, so it is light. Shape and colours after the pumpkins in Shrug's yard (house-shrug-gemini.jpg). By props.
Run: PROPS_OUT=<folder> <python with bpy> prize_pumpkin.py

    shrug_pumpkin    1 m wide at size 1. Origin: on the ground under its middle; it reaches 5 cm into the ground, so it sits on slopes too
"""
from kit import *

PUMPKIN, PUMPKIN_2, STEM, LEAF = "#e39238", "#d0802c", "#77804a", "#7f9148"
RIBS = 8


def pumpkin():
    m = Model()
    n, p, f, c = RIBS * 2, [], [], []
    rings = ((.64, -.05), (1, .22), (.88, .49), (.38, .62))                     # part of the radius, height
    for k, (q, z) in enumerate(rings):
        for i in range(n):
            a = math.tau * (i - 1) / n                                         # a ridge lies on X, so it is just 1 m wide
            r = .5 * q * ((1 if i % 2 else .88) if k < 3 else (1 if i % 2 else .80))
            p.append((r * math.cos(a), r * math.sin(a), z - (0 if i % 2 or k != 2 else .012)))
    p.append((0, 0, .55))                                                      # the hollow the stem grows from
    for k in range(3):
        for i in range(n):
            j = (i + 1) % n
            f.append((k * n + i, k * n + j, k * n + n + j, k * n + n + i))
            c.append(PUMPKIN if (((i + 1) % n) // 2) % 2 else other(PUMPKIN, 8))
    f += [tuple(range(n))[::-1]] + [(3 * n + i, 3 * n + (i + 1) % n, 4 * n) for i in range(n)]
    c += [PUMPKIN_2] * (n + 1)
    soft = [(k * n + i, k * n + (i + 1) % n) for k in (1, 2) for i in range(n)] + [(k * n + i, k * n + n + i) for k in range(3) for i in range(1, n, 2)]
    soft += [(3 * n + i, 4 * n) for i in range(n)]
    m.part(p, f, c, soft)
    # Stem: three-sided, bent, cut off slantwise; one leaf beside it.
    s = []
    for x, y, z, r in ((0, 0, .52, .075), (.05, -.02, .79, .042)):
        s += [(x + r * math.cos(a), y + r * math.sin(a), z + .5 * r * math.cos(a)) for a in (.4, .4 + math.tau / 3, .4 + 2 * math.tau / 3)]
    m.part(s, [(2, 1, 0), (3, 4, 5)] + [(i, (i + 1) % 3, 3 + (i + 1) % 3, 3 + i) for i in range(3)], STEM, [])
    m.part([(-.02, .05, .600), (-.24, .02, .655), (-.33, .24, .565), (-.10, .27, .640), (-.17, .14, .570)], [(0, 1, 2, 3), (1, 0, 4), (2, 1, 4), (3, 2, 4), (0, 3, 4)], LEAF)
    return m


def far():
    m = Model()
    m.lathe([(0, -.05), (.33, -.05), (.49, .23), (.30, .58), (0, .58)], 6, PUMPKIN)
    s = [(.07 * math.cos(a), .07 * math.sin(a), .56) for a in (0, 2.1, 4.2)] + [(.05, 0, .79)]
    m.part(s, [(2, 1, 0), (0, 1, 3), (1, 2, 3), (2, 0, 3)], STEM)
    return m


if __name__ == "__main__":
    assert os.environ.get("PROPS_OUT"), "set PROPS_OUT to a folder outside kitewake/props"
    start()
    pumpkin().object("shrug_pumpkin")
    far().object("far_shrug_pumpkin")
    export("shrug_pumpkin.glb")
