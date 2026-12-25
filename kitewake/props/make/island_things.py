"""Light models that stand on the islands in rows. By props.
Run: PROPS_OUT=<folder> <python with bpy> island_things.py      (names that sky/pieces.json already loads: see wheel.py)

    drum     the harbour house's boiler, simplified: steam and water part in it, no fire. Within 1.6 x 2.2 x 1.6 m.
    hive     the harbour house's beehive at 1.63 times its size, so that a kite can still read it.
Origin: ground, middle. Front -Y.
"""
from kit import *
from house_things import hive, far_hive


def drum():
    m = Model()
    r = 0.70
    m.lathe([(0, 0.14), (r - .10, 0.14), (r, 0.30), (r, 1.38), (r + .04, 1.38), (r + .04, 1.48), (r * .62, 1.80), (.17, 1.92), (.13, 2.20), (0, 2.20)],
            12, [COPPER] * 9, about=15)
    for a in (45, 135, 225, 315):
        x, y = math.cos(math.radians(a)), math.sin(math.radians(a))
        m.beam((x * .48, y * .48, .25), (x * .60, y * .60, -.05), .12, .12, COPPER)
    m.wrap([(-30, .46, .98), (0, .46, .98), (30, .46, .98)], r * .98, .05, -.04, other(COPPER, 8))
    # The gauge sits on the shoulder. Two marks and a needle would be ink only, so its face is plain.
    m.lathe([(0, 0), (.17, 0), (.17, .09), (0, .09)], 10, [BRASS, BRASS, CREAM], turned((0, -1, .25), (0, -.62, 1.62)))
    return m


def far_drum():
    m = Model()
    m.lathe([(0, 0), (.70, .1), (.72, 1.45), (0, 2.2)], 6, COPPER)
    return m


if __name__ == "__main__":
    assert os.environ.get("PROPS_OUT"), "set PROPS_OUT to a folder outside kitewake/props"
    start()
    drum().object("drum")
    far_drum().object("far_drum")
    export("drum.glb")
    start()
    for name, m in (("hive", hive()), ("far_hive", far_hive())):
        m.parts = [([q * 1.63 for q in part[0]], *part[1:]) for part in m.parts]
        m.object(name)
    export("hive.glb")
