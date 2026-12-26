"""Pasco's hand winch for sacks, on the balcony of the harbour house, and its rope. From new-designs/house-final-gemini.png.
By props. Run: <python with bpy> winch.py      writes winch.glb, winch_drum.glb, winch_crank.glb and hoist_rope.glb

Origin: middle of the base on the floor. The drum lies along Y, the crank is at the +Y end. Both moving parts turn round
Blender's Y, which is Z in the game, as `spin` in sky/pieces.json wants it. Each is a file of its own, because that list
turns everything in a file together.

The chain: hand, crank, small gear, large gear, drum, rope, pulley, hook. A pawl leans on the large gear, so that a load
cannot run away. Gears: 6 and 16 teeth of module 0.036 m, so 0.396 m between the axles; the crank turns 2 2/3 times
for one turn of the drum, the other way round. With 150 N on the crank of 0.30 m the rope, 0.215 m from the axle, pulls
150 x 0.30 / 0.215 x 16 / 6 = 558 N: a sack of 57 kg, without friction (computed). Fewer teeth would be cruder than a smith
makes them; more, and the game's ink fills the gaps at 20 m. The wheel is wood with a brass rim, because metal is scarce.
"""
from kit import *

MODULE, LARGE, SMALL = 0.036, 16, 6
AXLE = Vector((0, 0, 0.55))
LEAN = math.radians(15)  # the small gear sits this much above level, towards +X
APART = MODULE * (LARGE + SMALL) / 2
CRANK_AXLE = AXLE + Vector((APART * math.cos(LEAN), 0, APART * math.sin(LEAN)))
LARGE_TURN = math.degrees(LEAN) + 180 / LARGE  # a gap of the large gear meets a tooth of the small one
SMALL_TURN = math.degrees(LEAN) + 180
REST = math.radians(-50)
GEAR_Y = 0.55            # its +Y side; it is 0.07 thick
GOLD = "#d3b56f"         # brass a step lighter than on the boiler, so that the small gear reads as brass
ROPE_R = 0.215
# From the winch's origin to where the block hangs, for the places in project/props/kitewake.md.
HOIST = Vector((2.63 - 1.85, 8.72 - 7.75, 5.76 - 3.18))


def across(at):
    """For plates: X stays, Y becomes up, the thickness goes towards -Y from `at`."""
    return Matrix.Translation(Vector(at)) @ Matrix.Rotation(math.radians(90), 4, "X")


def frame():
    m = Model()
    top = [(0.12 * math.cos(math.radians(a)), 0.55 + 0.12 * math.sin(math.radians(a))) for a in (20, 55, 90, 125, 160)]
    side = [(0.32, 0.0), (0.32, 0.06), *top, (-0.32, 0.06), (-0.32, 0.0)]
    for y in (-0.99, 0.68):
        m.plate(side, 0.06, WOOD, across((0, y, 0)), [[(-0.15, 0.09), (0.15, 0.09), (0.0, 0.38)]], soft_round=40)
    for x in (-0.235, 0.235):
        m.box((x - 0.05, -1.12, 0.004), (x + 0.05, 0.74, 0.075), WOOD_LIGHT)
    # The arm that carries the crank's axle.
    y, c = 0.65, CRANK_AXLE
    m.beam((0.05, y, 0.52), (c.x + 0.05, y, c.z + 0.012), 0.055, 0.11, WOOD)
    # The pawl and its foot.
    y = GEAR_Y - 0.035
    m.box((0.27, y - 0.05, 0.002), (0.50, y + 0.05, 0.06), WOOD_LIGHT)
    m.beam((0.44, y, 0.05), (0.245, y, 0.325), 0.055, 0.055, GOLD, (0, 1, 0), 0.6)
    return m


def drum():
    """Origin on the axle, level with the middle of the base."""
    m = Model()
    boards = [WOOD_LIGHT, WOOD, other(WOOD_LIGHT, -7)]  # three boards show that it turns
    m.rod((0, -1.09, 0), (0, 0.72, 0), 0.04, 8, IRON)
    m.boards(0.27, 0.045, boards, across((0, -0.915, 0)))
    m.boards(0.235, 0.045, boards, across((0, 0.43, 0)))  # smaller, so that the brass shows
    m.rod((0, -0.93, 0), (0, 0.40, 0), 0.17, 12, WOOD)
    # Eleven turns of rope in two hardly different colours, so that the game draws a line between turns.
    turns, first, last = 11, -0.913, 0.22
    step = (last - first) / turns
    outline = [(0, first)] + [(ROPE_R, first + step * i) for i in range(turns + 1)] + [(0, last)]
    m.lathe(outline, 14, [ROPE] + [ROPE if i % 2 else other(ROPE, 9) for i in range(turns)] + [ROPE], turned("Y"))
    m.plate(gear(LARGE, MODULE, LARGE_TURN), 0.07, GOLD, across((0, GEAR_Y, 0)), [circle(0.13, 16)], quiet=True)
    m.boards(0.135, 0.094, boards, across((0, GEAR_Y + 0.012, 0)))
    return m


def crank():
    """Origin on its own axle. At rest the arm points outwards and down."""
    m = Model()
    m.plate(gear(SMALL, MODULE, SMALL_TURN), 0.09, WOOD_LIGHT, across((0, GEAR_Y + 0.01, 0)), quiet=True)
    m.rod((0, 0.43, 0), (0, 0.83, 0), 0.035, 8, IRON)
    way = Vector((math.cos(REST), 0, math.sin(REST)))
    m.beam(way * -0.05 + Vector((0, 0.78, 0)), way * 0.34 + Vector((0, 0.78, 0)), 0.05, 0.075, WOOD_LIGHT, way.cross(Vector((0, 1, 0))))
    m.rod(way * 0.30 + Vector((0, 0.74, 0)), way * 0.30 + Vector((0, 1.10, 0)), 0.036, 8, WOOD_LIGHT)
    return m


def hoist():
    """Block, rope and hook. Origin: where the block hangs from the end of the beam."""
    m = Model()
    drop = Vector((0, 0, -0.33))                          # middle of the pulley
    lead = Vector((0, 0.10, 0.55 + ROPE_R + 0.02)) - HOIST  # where the rope leaves the drum
    level = Vector((lead.x, lead.y, 0)).normalized()        # level, from the pulley towards the winch
    axle = Vector((-level.y, level.x, 0))
    up = Vector((0, 0, 1))
    wheel = 0.105
    m.lathe([(0, -0.03), (wheel + 0.02, -0.03), (wheel - 0.015, 0), (wheel + 0.02, 0.03), (0, 0.03)], 12, IRON, turned(axle, drop))
    cheek = [(0.12, 0.10), (0.05, 0.19), (-0.05, 0.19), (-0.12, 0.10), (-0.12, -0.10), (-0.05, -0.19), (0.05, -0.19), (0.12, -0.10)]
    turn = Matrix((level, up, axle)).transposed().to_4x4()
    for s in (-1, 1):
        m.plate(cheek, 0.03, WOOD, Matrix.Translation(drop + axle * (0.05 * s - 0.015)) @ turn)
    m.rod(drop - axle * 0.085, drop + axle * 0.085, 0.03, 6, IRON)
    m.tube([(0, 0, 0.02), (0, 0, -0.2)], 0.045, 6, ROPE)
    # Up from the drum, a tangent to the pulley, over it and down to the hook.
    r = wheel + 0.01
    flat = Vector(((lead - drop).dot(level), (lead - drop).z))
    touch = math.atan2(flat.y, flat.x) + math.acos(r / flat.length)
    round_ = [touch + (math.pi - touch) * k / 4 for k in range(5)]
    path = [lead] + [drop + (level * math.cos(a) + up * math.sin(a)) * r for a in round_]
    end = path[-1] - up * 3.0
    m.tube([*path, end - up * 0.02], 0.026, 5, ROPE)
    m.lathe([(0, 0.05), (0.045, 0.02), (0.055, -0.05), (0.03, -0.10), (0, -0.10)], 8, ROPE, turned("Z", end))
    ring = [end - up * 0.09]
    for a in (90, 45, 0, -45, -90, -135, -180, -210):
        ring.append(end - up * 0.255 + (level * math.cos(math.radians(a)) + up * math.sin(math.radians(a))) * 0.085)
    m.tube(ring, 0.026, 6, IRON)
    return m


def far():
    m = Model()
    for y in (-1.02, 0.65):
        m.plate([(-0.32, 0), (0.32, 0), (0, 0.72)], 0.06, WOOD, across((0, y + 0.03, 0)))
    m.box((-0.285, -1.12, 0.004), (0.285, 0.74, 0.075), WOOD_LIGHT)
    return m


def far_drum():
    m = Model()
    m.rod((0, -0.93, 0), (0, 0.38, 0), 0.24, 6, ROPE)
    m.rod((0, 0.48, 0), (0, 0.55, 0), 0.3, 8, GOLD)
    return m


def far_hoist():
    m = Model()
    m.beam(Vector((0, 0.10, 0.785)) - HOIST, (0, 0, -0.25), 0.05, 0.05, ROPE)
    m.beam((0, 0, 0), (0, 0, -3.65), 0.05, 0.05, ROPE)
    m.box((-0.12, -0.12, -0.52), (0.12, 0.12, -0.14), WOOD)
    return m


if __name__ == "__main__":
    start()
    frame().object("winch")
    far().object("far_winch")
    empty("drum_axle", AXLE)
    empty("crank_axle", CRANK_AXLE)
    export("winch.glb")
    start()
    drum().object("winch_drum")
    far_drum().object("far_winch_drum")
    export("winch_drum.glb")
    start()
    crank().object("winch_crank")
    export("winch_crank.glb")
    start()
    hoist().object("hoist_rope")
    far_hoist().object("far_hoist_rope")
    export("hoist_rope.glb")
    print("AXLES", [round(x, 4) for x in AXLE], [round(x, 4) for x in CRANK_AXLE])
