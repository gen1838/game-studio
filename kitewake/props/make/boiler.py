"""The copper boiler of the harbour house, from new-designs/house-final-gemini.png. By props.
Run: <python with bpy> boiler.py      writes boiler.glb and boiler_pipe.glb

Sizes were read off the picture with the camera the house was fitted with, about 50 pixels a metre, so to about 3 cm.
The chain: water comes up from the spring by the thick pipe, the fire behind the door boils it, steam leaves by the
neck and the house pipe. The gauge and its cock tell, the small valve on the shoulder lets go, the plug beside the
door is where the mender scrapes out the lime.
"""
from kit import *

BODY = 0.41        # radius
SIDES = 20
NECK_TOP = 2.17    # steam leaves here
GAUGE = Vector((0.76, -0.02, 1.86))
GAUGE_R = 0.20
PIPE = 0.065


def boiler():
    m = Model()
    # Shell: bowl, low band, wall, rim, dome. Each step out of the outline is a rolled edge.
    dome = [(BODY * math.cos(t), 1.275 + 0.29 * math.sin(t)) for t in (math.radians(a) for a in (0, 24, 46, 66))]
    m.lathe([(0, 0.15), (0.27, 0.15), (0.375, 0.21), (BODY, 0.30), (BODY + 0.018, 0.30), (BODY + 0.018, 0.355), (BODY, 0.355),
             (BODY, 1.215), (BODY + 0.022, 1.215), (BODY + 0.022, 1.275), *dome, (0.13, 1.555), (0, 1.555)], SIDES, COPPER, about=9)
    # Neck with a collar below and an open mouth above.
    m.lathe([(0, 1.50), (0.145, 1.50), (0.145, 1.60), (0.10, 1.625), (0.10, 2.075), (0.137, 2.075), (0.137, NECK_TOP), (0.092, NECK_TOP),
             (0.092, 2.09), (0, 2.09)], 12, [COPPER] * 7 + [COPPER_DEEP] * 2, about=15)
    # Four legs.
    for a in (45, 135, 225, 315):
        x, y = math.cos(math.radians(a - 6)), math.sin(math.radians(a - 6))
        m.rod((x * 0.27, y * 0.27, 0.24), (x * 0.385, y * 0.385, -0.03), 0.05, 6, COPPER, 0.04)
    # Fire door: frame, door, five slots.
    def leaf(width, low, high, cut, steps):
        across = [-width, -width + cut[0], *[-width + cut[0] + (2 * width - 2 * cut[0]) * k / steps for k in range(1, steps)], width - cut[0], width]
        return [(a, low + (cut[1] if abs(a) == width else 0), high - (cut[1] if abs(a) == width else 0)) for a in across]
    m.wrap(leaf(41, 0.42, 0.86, (6, 0.045), 4), BODY, 0.028, -0.03, COPPER)
    m.wrap(leaf(33, 0.465, 0.815, (5, 0.04), 4), BODY, 0.052, 0.0, other(COPPER, 6))
    for a in (-21, -10.5, 0, 10.5, 21):
        m.wrap([(a - 3.0, 0.53, 0.75), (a + 3.0, 0.53, 0.75)], BODY, 0.058, 0.03, COPPER_DEEP)
    # The mender's plug, left of the door.
    way = Vector((math.sin(math.radians(-58)), -math.cos(math.radians(-58)), 0))
    m.lathe([(0, 0.36), (0.085, 0.36), (0.085, 0.445), (0.055, 0.445), (0.055, 0.505), (0, 0.505)], 8, COPPER, turned(way, (0, 0, 0.66)))
    # Water in, from the ground.
    m.lathe([(0, 0.36), (0.125, 0.36), (0.125, 0.45), (0, 0.45)], 12, COPPER, turned("X", (0, 0, 0.68)))
    m.tube([(0.38, 0, 0.68), (0.72, 0, 0.68), (0.72, 0, -0.05)], 0.08, 10, COPPER, bend=0.15, cuts=4)
    m.lathe([(0, 0.27), (0.1, 0.27), (0.1, 0.35), (0, 0.35)], 10, COPPER, turned("Z", (0.72, 0, 0)))
    # To the gauge: pipe, cock with its key, neck, case.
    x, y, z = GAUGE
    m.lathe([(0, 0.36), (0.09, 0.36), (0.09, 0.44), (0, 0.44)], 10, COPPER, turned("X", (0, y, 1.03)))
    m.tube([(0.38, y, 1.03), (x, y, 1.03), (x, y, 1.36)], 0.045, 8, COPPER, bend=0.12, cuts=3)
    m.lathe([(0, 1.31), (0.06, 1.31), (0.06, 1.37), (0.085, 1.42), (0.085, 1.49), (0.045, 1.54), (0.045, 1.68), (0, 1.68)], 8, BRASS, turned("Z", (x, y, 0)))
    m.lathe([(0, 0.05), (0.03, 0.05), (0.03, 0.115), (0.075, 0.115), (0.075, 0.155), (0, 0.155)], 8, BRASS, turned("X", (x, y, 1.455)))
    # Case: the glass side looks to the front. Rim, cream face, five marks, none of them red.
    front = turned((0, -1, 0), (x, y + 0.07, z))
    m.lathe([(0, 0), (GAUGE_R, 0), (GAUGE_R, 0.14), (GAUGE_R - 0.04, 0.14), (GAUGE_R - 0.04, 0.128), (0, 0.128)], 16, [BRASS] * 4 + [CREAM], front)
    for a in (-120, -60, 0, 60, 120):
        out = Vector((math.sin(math.radians(a)), 0, math.cos(math.radians(a))))
        middle = Vector((x, y - 0.057, z)) + out * 0.128
        m.beam(middle - out * 0.02, middle + out * 0.02, 0.024, 0.010, INKY, (0, 1, 0))
    # Safety valve on the shoulder.
    place = Vector((-0.235, -0.235, 0))
    m.rod(place + Vector((0, 0, 1.36)), place + Vector((0, 0, 1.60)), 0.03, 6, BRASS)
    m.lathe([(0, -0.03), (0.085, -0.03), (0.085, 0.03), (0.04, 0.03), (0.04, 0.055), (0, 0.055)], 10, BRASS, turned((0, -1, 0), place + Vector((0, 0, 1.66))))
    return m


def needle():
    """Its origin is the pin. At rest it points straight up: half pressure. 120 degrees left is nothing."""
    m = Model()
    m.plate([(-0.022, -0.05), (0.022, -0.05), (0.016, 0.05), (0.0, 0.118), (-0.016, 0.05)], 0.012, INKY, Matrix.Rotation(math.radians(90), 4, "X"))
    m.lathe([(0, 0), (0.028, 0), (0.028, 0.02), (0, 0.02)], 8, BRASS, turned((0, -1, 0)))
    return m


def far():
    m = Model()
    m.lathe([(0, 0.15), (BODY, 0.28), (BODY, 1.27), (0.12, 1.56), (0.12, NECK_TOP), (0, NECK_TOP)], 8, COPPER)
    m.box((0.55, -0.09, 1.66), (0.96, 0.05, 2.06), BRASS)
    m.beam((0.3, 0, 0.68), (0.78, 0, 0.1), 0.16, 0.16, COPPER)
    m.box((-0.3, -0.3, -0.03), (0.3, 0.3, 0.2), COPPER)
    return m


def house_pipe():
    """From the neck round the corner of the harbour house and into its long wall. Same origin as the boiler, which
    must stand with its middle 0.75 m before the door wall and 0.95 m from the corner."""
    m = Model()
    path = [(0, 0, 2.08), (0, 0, 2.33), (0.03, 0.62, 2.35), (0.03, 0.62, 2.57), (1.08, 0.62, 2.57), (1.08, 1.55, 2.57), (1.08, 1.55, 3.10), (0.90, 1.55, 3.10)]
    m.tube(path, PIPE, 8, COPPER, bend=0.11, cuts=3)
    def ring(at, way, wide=0.085, long=0.07):
        m.lathe([(0, -long / 2), (wide, -long / 2), (wide, long / 2), (0, long / 2)], 8, COPPER, turned(way, at, 22.5))
    ring((0.02, 0.44, 2.344), (0.03, 0.62, 0.02))
    ring((0.20, 0.62, 2.57), "X")
    ring((0.92, 0.62, 2.57), "X")
    ring((1.08, 0.78, 2.57), "Y")
    ring((1.08, 1.38, 2.57), "Y")
    ring((1.08, 1.55, 2.76), "Z")
    ring((0.965, 1.55, 3.10), "X", 0.12, 0.05)
    return m


def far_pipe():
    m = Model()
    m.beam((0, 0, 2.1), (0.03, 0.62, 2.57), 0.13, 0.13, COPPER)
    m.beam((0.0, 0.62, 2.57), (1.14, 0.62, 2.57), 0.13, 0.13, COPPER)
    m.beam((1.08, 0.56, 2.57), (1.08, 1.6, 2.57), 0.13, 0.13, COPPER)
    m.beam((1.08, 1.55, 2.5), (1.08, 1.55, 3.16), 0.13, 0.13, COPPER)
    return m


if __name__ == "__main__":
    start()
    boiler().object("boiler")
    needle().object("needle").location = GAUGE + Vector((0, -0.062, 0))
    far().object("far_boiler")
    empty("vent", (0, 0, NECK_TOP))
    export("boiler.glb")
    start()
    house_pipe().object("boiler_pipe")
    far_pipe().object("far_boiler_pipe")
    export("boiler_pipe.glb")
