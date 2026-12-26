"""The harbour's great wheel, 14 m. Doorstep's is copper, all others are wood with thin brass teeth (the owner's choice,
project/props/kitewake/harbour-wheel-choice.png). After the concept by the house builder. By props.
Run: <python with bpy> wheel.py

    wheel_copper, wheel             origin: on the axle, middle of the rim. The rope drum behind is part of it.
    wheel_copper_gear, wheel_gear   origin: on their axle. Teeth of the same pitch as their wheel.
    harbour_winch                   frame, crane, rope, shelf for eight drums, steam pipes. Origin: ground, under the axle.

All turn round their own Z in the game. Ratio 3.5 for both pairs: 28 to 8 teeth, 56 to 16. Wheel and gear stand right for
each other at angle 0, so they must start together, with spins of 1 to -3.5.

The chain: spring, drums, steam, round engine case, gear, wheel, rope drum, rope, crane. The rope is a loop: off the
top of its drum, over the crane, down, round the low pulley and back under the drum. So it can run for ever, and nothing
hangs from it that would have to rise. It lies behind the wheel and crosses no spoke.
"""
from kit import *

GOLD, GOLD_2 = "#d0b577", "#c3a668"
COPPERS = ("#af7e5d", "#a27253", "#bd8b68")
GREEN, GREEN_2 = "#86a894", "#9cb8a3"
WOODS = ("#8a7358", "#7c6955", "#99815f")
PEG = "#c9b48a"
STEP = math.tau
AXLE_HIGH = 8.0
GEAR_AT = Vector((-7.9, 0, 0))                       # from the wheel's axle; its height follows from the teeth
COPPER_M = 7.0 / 14.9                                # 28 teeth, 14 m over the tips
APART = COPPER_M * 18
WOOD_M = APART / 36                                  # 56 and 16 teeth between the same axles; 13.6 m over the tips
GEAR_AT.z = -math.sqrt(APART ** 2 - GEAR_AT.x ** 2)
TOWARDS = math.degrees(math.atan2(GEAR_AT.z, GEAR_AT.x))
DRUM_Y = (1.25, 2.95)                                # the rope drum, behind the rim
ROPE_AT = 1.08                                       # radius of the wound rope


def P(r, a, y=0.0):
    return Vector((r * math.cos(a), y, r * math.sin(a)))


def sector(m, r0, r1, a0, a1, y0, y1, colour, n=2, stain=None, stain_colour=GREEN, outside=None):
    """A piece of a rim. stain: one radius for each of the n + 1 cuts; the metal is green from the inner edge up to there."""
    rows = 3 if stain else 2
    p, f, c, soft = [], [], [], set()
    for y in (y0, y1):
        for i in range(n + 1):
            a = a0 + (a1 - a0) * i / n
            for r in ([r0, stain[i], r1] if stain else [r0, r1]):
                p.append(P(r, a, y))
    at = lambda s, i, k: s * (n + 1) * rows + i * rows + k
    for i in range(n):
        for k in range(rows - 1):
            shade = stain_colour if stain and k == 0 else colour
            f += [(at(0, i, k), at(0, i, k + 1), at(0, i + 1, k + 1), at(0, i + 1, k)), (at(1, i, k), at(1, i + 1, k), at(1, i + 1, k + 1), at(1, i, k + 1))]
            c += [shade] * 2
        f += [(at(0, i, rows - 1), at(1, i, rows - 1), at(1, i + 1, rows - 1), at(0, i + 1, rows - 1)), (at(0, i, 0), at(0, i + 1, 0), at(1, i + 1, 0), at(1, i, 0))]
        c += [outside or colour, stain_colour if stain else colour]
        if i:
            soft |= {(at(0, i, 0), at(1, i, 0)), (at(0, i, rows - 1), at(1, i, rows - 1))}
            soft |= {(at(s, i, k), at(s, i, k + 1)) for s in (0, 1) for k in range(rows - 1)}
    ring = lambda i: tuple(at(0, i, k) for k in range(rows)) + tuple(at(1, i, k) for k in reversed(range(rows)))
    f += [tuple(reversed(ring(0))), ring(n)]
    c += [colour] * 2
    m.part(p, f, c, soft)


def pin(m, r, a, y, colour, size=0.085, sides=5, aside=0.0):
    """One bolt right through: it shows as a rivet on both sides."""
    q = P(r, a) + Vector((-math.sin(a), 0, math.cos(a))) * aside
    m.rod(q - Vector((0, y, 0)), q + Vector((0, y, 0)), size, sides, colour)


def tooth(m, module, teeth, a, foot, y, colour):
    """The same flanks as kit.gear, on a foot that reaches down to radius `foot`."""
    step, r_in, r_out = STEP / teeth, module * (teeth / 2 - 1.2), module * (teeth / 2 + 0.9)
    outline = [(r_in, -0.27 * step), (r_out, -0.13 * step), (r_out, 0.13 * step), (r_in, 0.27 * step)]
    wide = r_in * 0.27 * step / foot
    p = [P(foot, a - wide, s * y) if i == 0 else P(foot, a + wide, s * y) if i == 5 else P(outline[i - 1][0], a + outline[i - 1][1], s * y) for s in (-1, 1) for i in range(6)]
    p = [q for i, q in enumerate(p) if i % 6 not in (0, 5)] if foot >= r_in - 0.02 else p
    n = len(p) // 2
    m.part(p, [tuple(range(n)), tuple(reversed(range(n, 2 * n)))] + [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)], colour)
    m._outward()


def disc(m, r, y0, y1, colour, n=16, at=(0, 0, 0)):
    m.lathe([(0, y0), (r, y0), (r, y1), (0, y1)], n, colour, Matrix.Translation(Vector(at)) @ turned("Y", (0, 0, 0), 180 / n))


def rope_drum(m, wood):
    """Turns with the wheel, on the same axle, behind it."""
    lo, hi = DRUM_Y
    disc(m, 0.62, 0.3, lo, wood[1], 10)
    turns = 7
    step = (hi - lo) / turns
    outline = [(0, lo)] + [(ROPE_AT, lo + step * i) for i in range(turns + 1)] + [(0, hi)]
    m.lathe(outline, 14, [ROPE] + [ROPE if i % 2 else other(ROPE, 9) for i in range(turns)] + [ROPE], turned("Y"))
    for y in (lo - 0.07, hi - 0.07):
        m.boards(1.42, 0.14, (wood[0], wood[1], wood[2]), Matrix.Translation((0, y + 0.14, 0)) @ Matrix.Rotation(math.radians(90), 4, "X"))


# ---- Doorstep's copper wheel

SEAMS = 14
FIRST = math.radians(TOWARDS) + STEP / 56             # a gap between two teeth looks at the small gear


def copper_wheel():
    m = Model()
    each = STEP / SEAMS
    whole = {3: GREEN_2, 9: GREEN, 10: GREEN_2}        # plates gone green all over
    stains = {0: (.30, .12, .42), 5: (.10, .34, .16), 7: (.44, .20, .08), 11: (.36, .55, .30), 12: (.12, .26, .10), 4: (.40, .14, .10)}
    for i in range(SEAMS):
        a = FIRST + STEP / 56 + each * i
        colour = whole.get(i, COPPERS[i % 3])
        if i in whole:                                 # copper still shows along its outer edge
            sector(m, 4.72, 6.05, a + .002, a + each - .002, -.46, .46, COPPERS[1], 2, (5.86, 5.62, 5.9), colour)
        elif i in stains:                              # rain runs inwards and stands in the corner of the inner edge
            sector(m, 4.72, 6.05, a + .002, a + each - .002, -.46, .46, colour, 2, [4.72 + s for s in stains[i]], GREEN_2 if i % 2 else GREEN)
        else:
            sector(m, 4.72, 6.05, a + .002, a + each - .002, -.46, .46, colour)
        sector(m, 4.67, 6.09, a - .05, a + .05, -.53, .53, COPPERS[(i + 1) % 2], 1)     # strap over the seam
        for r in (4.98, 5.78):
            pin(m, r, a, .59, GOLD, .09)
        pin(m, 5.80, a + each * .5, .52, GOLD_2, .08, 4)
        pin(m, 5.00, a + each * .5, .52, GOLD_2, .08, 4)
    for i in range(28):
        tooth(m, COPPER_M, 28, FIRST + STEP / 28 * (i + .5) - STEP / 56, 6.0, .42, GOLD if i % 2 else GOLD_2)
    for i in range(7):
        a = FIRST + STEP / 7 * (i + .25)
        t = Vector((-math.sin(a), 0, math.cos(a)))
        green = i == 4
        for wide, end, y, colour in (((.62, .40), 4.9, .30, GREEN_2 if green else COPPERS[i % 2 * 2]), ((.20, .13), 4.85, .40, COPPERS[1])):
            p = [P(r, a, s * y) + t * g * w for r, w in ((1.0, wide[0]), (end, wide[1])) for g, s in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
            m.part(p, [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], colour)
            m._outward()
        for r in (2.2, 3.8):
            pin(m, r, a, .46, GOLD_2, .075)
    disc(m, 1.45, -.48, .48, COPPERS[0])
    disc(m, .95, -.60, .60, GOLD_2)
    for i in range(7):
        pin(m, 1.2, STEP * i / 7, .54, GOLD, .08)
    lid(m, FIRST + STEP / 56 + each * 2 + .035, 5.36)
    rope_drum(m, WOODS)
    return m


def lid(m, a, r):
    """Pasco's pan lid, painted with what the hives left over, on a crack beside a seam. Story: project/story/kitewake.md, 2b."""
    at = P(r, a, 0)
    place = turned((0, -1, 0), at)
    m.lathe([(0, .40), (.70, .40), (.70, .60), (.62, .645), (0, .66)], 18, HIVE, place)
    m.lathe([(0, .64), (.09, .64), (.09, .72), (.13, .75), (.10, .82), (0, .83)], 8, IRON, place)
    for turn in (8, 61, 139, 171, 238, 322):           # he is a beekeeper
        q = place @ Vector((.56 * math.cos(math.radians(turn)), .56 * math.sin(math.radians(turn)), .60))
        m.rod(q, q - Vector((0, .10, 0)), .05, 6, GOLD_2)


def copper_far():
    """The harbour's landmark is first seen from 250 m: the same plates, green where the near wheel is greenest, and all its teeth."""
    m = Model()
    each = STEP / SEAMS
    green = {3: GREEN_2, 9: GREEN, 10: GREEN_2}
    for i in range(SEAMS):
        a = FIRST + STEP / 56 + each * i
        if i in green:                                 # copper stays along the outer edge
            sector(m, 4.72, 6.05, a + .002, a + each - .002, -.46, .46, COPPERS[1], 1, (5.80, 5.80), green[i])
        elif i in (7, 11):                             # the two widest stains
            sector(m, 4.72, 6.05, a + .002, a + each - .002, -.46, .46, COPPERS[i % 3], 1, (5.25, 5.05), GREEN)
        else:
            sector(m, 4.72, 6.05, a + .002, a + each - .002, -.46, .46, COPPERS[i % 3], 1)
    for i in range(28):
        tooth(m, COPPER_M, 28, FIRST + STEP * i / 28, COPPER_M * 12.8, .42, GOLD if i % 2 else GOLD_2)
    for i in range(7):
        a = FIRST + STEP / 7 * (i + .25)
        m.beam(P(.8, a), P(4.85, a), .62, .95, GREEN_2 if i == 4 else COPPERS[i % 2 * 2], (0, 1, 0))
    disc(m, 1.45, -.48, .48, COPPERS[0], 10)
    disc(m, .95, -.60, .60, GOLD_2, 8)
    return m


def far_rim(m, r0, r1, colour, teeth, first, module, spokes, spoke_first, spoke_colour, thick):
    m.lathe([(r0, -.45), (r1 + .1, -.45), (r1 + .1, .45), (r0, .45)], 12, colour, turned("Y"), ring=True)
    n = min(teeth, 28)
    for i in range(n):
        a = first + STEP * i / n
        top = module * (teeth / 2 + .9)
        w = .5 / 6
        p = [P(r1, a - w, 0), P(r1, a + w, -.35), P(r1, a + w, .35), P(top, a, 0)]
        m.part(p, [(0, 1, 2), (0, 1, 3), (1, 2, 3), (2, 0, 3)], GOLD_2)
        m._outward()
    for i in range(spokes):
        a = spoke_first + STEP * i / spokes
        m.rod(P(.2, a), P(r0 + .1, a), thick, 3, spoke_colour)


def copper_gear():
    m = Model()
    m.plate(gear(8, COPPER_M, TOWARDS + 180), .9, GOLD_2, Matrix.Translation((0, .45, 0)) @ Matrix.Rotation(math.radians(90), 4, "X"))
    disc(m, .86, -.54, .54, COPPERS[0], 14)
    disc(m, .30, -.64, .64, IRON, 8)
    for i in range(6):
        pin(m, .62, STEP * i / 6, .60, GOLD, .075)
    return m


# ---- the wooden wheel

WOOD_FIRST = math.radians(TOWARDS) + STEP / 112


def wood_wheel():
    m = Model()
    n = 12
    each = STEP / n
    inner, outer = 5.10, WOOD_M * 26.8 + .02
    for layer, (y0, y1) in enumerate(((-.42, -.01), (.01, .42))):
        for i in range(n):
            a = each * (i + .5 * layer)
            sector(m, inner, outer, a + .004, a + each - .004, y0, y1, WOODS[(i * 2 + layer) % 3], 2, outside=GOLD_2)
    for i in range(24):
        pin(m, 5.45 if i % 2 else 5.95, STEP * (i + .5) / 24, .48, PEG, .08)
    for i in range(56):
        tooth(m, WOOD_M, 56, WOOD_FIRST + STEP * i / 56, WOOD_M * 26.8, .24, GOLD if i % 2 else GOLD_2)
    for i in range(n):
        a = each * (i + .5)
        m.beam(P(.9, a), P(5.4, a), .46, .50, WOODS[i % 2 * 2], (0, 1, 0))
        b = each * i
        m.beam(P(3.1, b + .012), P(3.1, b + each - .012), .30, .66, WOODS[1 if i % 2 else 0], (0, 1, 0))
        pin(m, 3.02, a, .40, PEG, .08)
    disc(m, 1.35, -.50, .50, WOODS[1], 12)
    disc(m, .85, -.60, .60, GOLD_2, 14)
    rope_drum(m, WOODS)
    return m


def wood_far():
    m = Model()
    far_rim(m, 5.1, 6.25, WOODS[0], 56, WOOD_FIRST, WOOD_M, 6, 0.0, WOODS[1], .34)
    return m


def wood_gear():
    m = Model()
    m.plate(gear(16, WOOD_M, TOWARDS + 180 + 180 / 16 * 0), .6, GOLD_2, Matrix.Translation((0, .30, 0)) @ Matrix.Rotation(math.radians(90), 4, "X"))
    m.boards(1.35, .84, WOODS, Matrix.Translation((0, .42, 0)) @ Matrix.Rotation(math.radians(90), 4, "X"))
    disc(m, .30, -.64, .64, IRON, 8)
    return m


# ---- what stands still

DRUMS = [(x, y) for x in (-13.3, -11.3) for y in (.5, 2.5)]  # as in sky/pieces.json, 0.8 m further out; y here is -z there
SHELF = 3.1


def setting():
    m = Model()
    up = Vector((0, 0, AXLE_HIGH))
    wood, light = WOODS[1], WOODS[0]
    # Two trestles, one before the rim, one behind the rope drum.
    for y in (-1.25, 3.55):
        for s in (-1, 1):
            m.beam((s * 4.3, y, 0.2), (s * .28, y, 9.0), .42, .46, wood, (0, 1, 0))
        m.beam((-3.72, y, 1.45), (3.72, y, 1.45), .34, .34, light)
        m.box((-.75, y - .32, 7.45), (.75, y + .32, 8.55), light)
    for s in (-1, 1):
        m.box((s * 4.3 - .32, -1.75, -1.5), (s * 4.3 + .32, 4.05, .34), light)
    m.rod(up + Vector((0, -1.72, 0)), up + Vector((0, 4.0, 0)), .32, 10, IRON)
    # The crane, in the rope drum's plane and inside the wheel's width as far as it can be.
    y, mast, tip, high = sum(DRUM_Y) / 2, 6.3, 7.75, 10.3
    r, line = .5, .075
    m.beam((mast, y, -1.5), (mast, y, high + .55), .42, .42, wood, (1, 0, 0))
    m.beam((mast - .75, y, high + .72), (tip + .55, y, high + .72), .40, .36, light)
    m.beam((mast + .1, y, high - 1.1), (tip + .1, y, high + .6), .26, .26, light, (0, 1, 0))
    top, low = Vector((tip, y, high)), Vector((tip, y, .72))
    for at in (top, low):
        m.lathe([(0, -.14), (r + .05, -.14), (r - .05, 0), (r + .05, .14), (0, .14)], 14, GOLD_2, turned("Y", at))
        m.rod(at - Vector((0, .34, 0)), at + Vector((0, .34, 0)), .09, 6, IRON)
    for s in (-1, 1):
        m.box((tip - .1, y + s * .26 - .05, high - .12), (tip + .1, y + s * .26 + .05, high + .60), IRON)
        m.box((tip - .16, y + s * .30 - .09, -.6), (tip + .16, y + s * .30 + .09, .95), wood)
    # The rope: a loop round the drum and both pulleys, drawn as three straight lines that touch them.
    big, small = ROPE_AT + line, r - .05 + line
    def touch(a, ra, b, rb, side):
        d = b - a
        long, way = d.length, math.atan2(d.z, d.x)
        n = way + side * math.acos((ra - rb) / long)
        o = Vector((math.cos(n), 0, math.sin(n)))
        return a + o * ra, b + o * rb
    hub = up + Vector((0, y, 0))
    a1, b1 = touch(hub, big, top, small, 1)
    b2, c1 = touch(top, small, low, small, 1)
    c2, a2 = touch(low, small, hub, big, 1)
    def bend(at, p, q, cuts):                          # clockwise round a pulley from p to q
        t0 = math.atan2(p.z - at.z, p.x - at.x)
        t1 = math.atan2(q.z - at.z, q.x - at.x)
        t1 -= math.tau if t1 > t0 else 0
        return [at + Vector((math.cos(t0 + (t1 - t0) * k / cuts), 0, math.sin(t0 + (t1 - t0) * k / cuts))) * small for k in range(cuts + 1)]
    m.tube([a1, *bend(top, b1, b2, 4), *bend(low, c1, c2, 5), a2], line, 5, ROPE)
    # Goods waiting beside it.
    for k in range(3):
        m.box((4.95, y + .55, k * .34 + (.0 if k else -.5)), (6.55, y + 1.75, k * .34 + .33), WOODS[k % 2 * 2])
    # Shelf for the upper four drums.
    x0, x1, y0, y1 = -14.25, -10.42, -.42, 3.42
    for x in (x0 + .16, x1 - .16):
        for yy in (y0 + .16, y1 - .16):
            m.beam((x, yy, -1.5), (x, yy, SHELF - .40), .30, .30, wood, (1, 0, 0))
    for yy in (y0 + .16, y1 - .16):
        m.box((x0, yy - .16, SHELF - .40), (x1, yy + .16, SHELF - .13), light)
    for k in range(4):
        a = x0 + (x1 - x0) * k / 4
        m.box((a + .012, y0 - .08, SHELF - .128), (a + (x1 - x0) / 4 - .012, y1 + .08, SHELF - .005), WOODS[k % 3])
    # Water below, steam above. Every pair of drums stands on one line.
    pipe, back = COPPERS[0], 1.5
    for x, yy in DRUMS:
        m.rod((x, yy, 2.12), (x, yy, SHELF - .13), .11, 5, pipe)
        m.tube([(x, yy, SHELF + 2.1), (x, yy, 5.85), (x, back, 5.85)], .11, 5, pipe, .25, 2)
    m.rod((-13.45, back, 5.85), (-10.4, back, 5.85), .17, 8, pipe)
    m.rod((-10.4, back, 5.68), (-10.4, back, 8.0), .17, 8, pipe)
    m.lathe([(0, 7.95), (.24, 7.95), (.24, 8.12), (.16, 8.12), (.16, 8.02), (0, 8.02)], 8, GOLD_2, Matrix.Translation((-10.4, back, 0)))
    m.tube([(-15.0, back, -.4), (-15.0, back, .34), (-11.2, back, .34)], .15, 8, pipe, .3, 3)
    # The round engine case behind the small gear, on two posts.
    g = GEAR_AT + up
    m.lathe([(0, .85), (.95, .85), (1.08, .98), (1.08, 1.62), (.95, 1.75), (0, 1.75)], 16, [COPPERS[2], COPPERS[0], COPPERS[0], COPPERS[0], COPPERS[2]], turned("Y", (g.x, 0, g.z)))
    m.rod((g.x, -.98, g.z), (g.x, 1.95, g.z), .17, 8, IRON)
    for yy in (-.82, .74, 1.88):
        m.box((g.x - .22, yy - .10, -1.5), (g.x + .22, yy + .10, g.z + .34), wood)
    m.box((g.x - .5, .64, 2.0), (g.x + .5, 1.98, 2.3), light)
    m.tube([(-10.4, back, 6.6), (g.x, back, 6.6), (g.x, back, g.z + 1.0)], .17, 8, pipe, .3, 3)
    return m


def setting_far():
    m = Model()
    wood = WOODS[1]
    for y in (-1.25, 3.55):
        m.plate([(-4.5, 0), (-4.0, 0), (0, 8.4), (4.0, 0), (4.5, 0), (.3, 9.0), (-.3, 9.0)], .44, wood, Matrix.Translation((0, y + .22, 0)) @ Matrix.Rotation(math.radians(90), 4, "X"))
    m.beam((6.3, 2.1, -1), (6.3, 2.1, 11.2), .45, .45, wood, (1, 0, 0))
    m.beam((5.5, 2.1, 11.02), (8.3, 2.1, 11.02), .4, .4, wood)
    m.box((-14.25, -.5, 2.7), (-10.42, 3.5, 3.1), wood)
    m.box((-8.2, .9, 3.9), (-7.0, 1.7, 6.0), COPPERS[0])
    m.box((-8.1, .9, -1), (-7.7, 1.7, 3.9), wood)
    return m


if __name__ == "__main__":
    # sky/pieces.json already loads wheel.glb and harbour_winch.glb. Until its new places are in, write elsewhere.
    assert os.environ.get("PROPS_OUT"), "set PROPS_OUT to a folder outside kitewake/props"

    def save(name, near, far=None, **marks):
        start()
        near.object(name)
        if far:
            far.object("far_" + name)
        for called, at in marks.items():
            empty(called, at)
        export(name + ".glb")
    save("wheel_copper", copper_wheel(), copper_far())
    save("wheel_copper_gear", copper_gear())
    save("wheel", wood_wheel(), wood_far())
    save("wheel_gear", wood_gear())
    save("harbour_winch", setting(), setting_far(), wheel=(0, 0, AXLE_HIGH), gear=(GEAR_AT.x, 0, AXLE_HIGH + GEAR_AT.z), vent=(-10.4, 1.5, 8.2))
    print("GEAR at", round(GEAR_AT.x, 3), round(GEAR_AT.z + AXLE_HIGH, 3), "apart", round(APART, 3))
