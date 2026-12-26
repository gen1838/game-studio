"""The small things round the harbour house. From new-designs/house-final-gemini.png and house-back-gemini.png, by props.
Run: <python with bpy> house_things.py

    house_bell, house_bell_clapper     origin: the point they hang from. The rope is tied to the clapper, so the bell
                                       stays still and only the clapper swings, round its own Z in the game.
    beehive                            origin: ground, middle. The bees' door looks to the front.
    weather_vane, weather_vane_arrow   origin: 0.24 m down in the thatch; the arrow's is on the mast. It points to the
                                       front at rest and turns upright. More area behind the axis than before it, so it
                                       points into the wind.
    house_fence                        all posts, ropes and nets of the approved picture. Origin: as the house.
    rope_fence, rope_fence_net         one post and the rope to the next, 2.5 m on along X. For the islands.
    woodpile, rope_coil, barrel        the back wall, left to right. Origin: ground; pile and coil stand against a wall that
                                       is right behind the origin. The pile is mending wood for deck and wings, so its
                                       ends have different ages. rope_coil is both coils: they are one rope.

Nets are flat strips without ink: at 20 m a net cord with ink on both sides would fill the holes.
"""
from kit import *

# The bell is a step lighter than in look-anime.md (#b0905c): under its roof it stands in shade and turned brown.
BELL, BELL_IN, THREAD = "#cfac60", "#7d6540", "#6b5a42"
ZINC = "#8f9596"  # the vane is so thin that dark iron and ink together gave one black shape
VANE_BLUE = "#93a7ae"
UP = Vector((0, 0, 1))


# ---- bell

CLAPPER_Z = -0.24


def bell():
    m = Model()
    m.box((-0.075, -0.06, -0.14), (0.075, 0.06, 0.0), WOOD)
    outer = [(0, -0.12), (0.09, -0.12), (0.16, -0.17), (0.195, -0.26), (0.22, -0.46), (0.255, -0.57), (0.335, -0.69), (0.33, -0.72)]
    inner = [(0.285, -0.72), (0.215, -0.57), (0.175, -0.40), (0.13, -0.21), (0, -0.21)]
    # A band a shade lighter where the lip begins: the game draws its two lines.
    colours = [BELL] * 4 + [other(BELL, 9)] + [BELL] * 2 + [BELL_IN] * 5
    m.lathe(outer + inner, 16, colours, soft_all=False)
    return m


def clapper():
    m = Model()
    m.rod((0, 0, 0.0), (0, 0, -0.42), 0.022, 6, IRON)
    m.lathe([(0, -0.38), (0.05, -0.41), (0.07, -0.47), (0.05, -0.53), (0, -0.56)], 8, IRON)
    m.tube([(0, 0, -0.52), (0, 0, -0.72), (0.01, 0, -0.88), (0.045, 0, -1.02)], 0.028, 6, ROPE)
    return m


# ---- hive

def hive():
    m = Model()
    w, d = 0.34, 0.24
    z = [0.22, 0.43, 0.64, 0.85]
    p, f, c = [], [], []
    for h in z:
        p += [(-w, -d, h), (w, -d, h), (w, d, h), (-w, d, h)]
    p += [(0, -d, 1.09), (0, d, 1.09)]
    f.append((3, 2, 1, 0)); c.append(HIVE)
    for k in range(3):
        for i in range(4):
            j = (i + 1) % 4
            f.append((k * 4 + i, k * 4 + j, k * 4 + j + 4, k * 4 + i + 4)); c.append(other(HIVE, 8) if k == 1 else HIVE)
    f += [(12, 13, 16), (14, 15, 17), (13, 14, 17, 16), (15, 12, 16, 17)]; c += [other(HIVE, 8)] * 2 + [HIVE] * 2
    m.part(p, f, c)
    # Roof: one bent slab, three boards to a side.
    out = Vector((w + 0.09, 0.80)); top = Vector((0, 1.145))
    left = [Vector((-out.x, out.y)).lerp(top, t) for t in (0, 1 / 3, 2 / 3)]
    right = [top.lerp(out, t) for t in (1 / 3, 2 / 3, 1)]
    outline = [tuple(q) for q in (*left, top, *right)] + [(w + 0.06, 0.765), (0, 1.075), (-w - 0.06, 0.765)]
    boards = [WOOD, other(WOOD, 8), WOOD, WOOD, other(WOOD, 8), WOOD]
    m.plate(outline, 2 * d + 0.16, [WOOD_LIGHT] * 2 + boards + [WOOD] * 4, Matrix.Translation((0, d + 0.08, 0)) @ Matrix.Rotation(math.radians(90), 4, "X"))
    # Dark holes: ink does the most of it.
    m.lathe([(0, 0), (0.032, 0), (0.032, 0.012), (0, 0.012)], 8, INKY, turned((0, -1, 0), (0, -d - 0.001, 0.92)))
    m.box((-0.085, -d - 0.013, 0.525), (0.085, -d - 0.001, 0.55), INKY)
    # Landing board and stand.
    m.box((-0.17, -d - 0.07, 0.225), (0.17, -d + 0.02, 0.285), WOOD_LIGHT)
    m.box((-w - 0.04, -d - 0.09, 0.16), (w + 0.04, d + 0.05, 0.219), WOOD_LIGHT)
    for x in (-0.29, 0.29):
        for y in (-0.255, 0.215):
            m.box((x - 0.045, y - 0.045, -0.10), (x + 0.045, y + 0.045, 0.161), WOOD)
    return m


def far_hive():
    m = Model()
    m.box((-0.34, -0.24, 0.05), (0.34, 0.24, 0.85), HIVE)
    m.plate([(-0.42, 0.79), (0.42, 0.79), (0, 1.145)], 0.62, WOOD, Matrix.Translation((0, 0.31, 0)) @ Matrix.Rotation(math.radians(90), 4, "X"))
    return m


# ---- weather vane

def vane():
    m = Model()
    m.rod((0, 0, -0.4), (0, 0, 1.64), 0.03, 6, ZINC, 0.024)
    m.lathe([(0, 1.60), (0.045, 1.65), (0.03, 1.72), (0, 1.76)], 6, ZINC)
    for way, z in ((Vector((1, 0, 0)), 0.80), (Vector((0, 1, 0)), 0.69)):  # east to west above north to south
        m.rod(way * -0.4 + UP * z, way * 0.4 + UP * z, 0.018, 5, ZINC)
        for s in (-1, 1):
            m.lathe([(0, -0.055), (0.05, -0.025), (0.05, 0.025), (0, 0.055)], 6, ZINC, turned("Z", way * 0.42 * s + UP * z))
    return m


def vane_arrow():
    m = Model()
    m.lathe([(0, -0.05), (0.05, -0.05), (0.05, 0.05), (0, 0.05)], 6, ZINC)
    m.rod((0, -0.35, 0), (0, 0.20, 0), 0.018, 5, ZINC)
    side = Matrix(((0, 0, 1, -0.0125), (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1)))  # a plate standing upright along Y
    m.plate([(-0.56, 0), (-0.34, -0.10), (-0.34, 0.10)], 0.025, VANE_BLUE, side)
    m.plate([(0.18, 0), (0.29, 0.155), (0.58, 0.155), (0.49, 0), (0.58, -0.155), (0.29, -0.155)], 0.025, VANE_BLUE, side)
    return m


def far_vane():
    m = Model()
    m.rod((0, 0, 0), (0, 0, 1.7), 0.04, 4, ZINC)
    return m


# ---- fence

def post(m, foot, top, r=0.13, tie=None):
    """A round post from below the ground, with its lashing `tie` metres along it. Gives back the middle of the lashing."""
    foot, top = Vector(foot), Vector(top)
    way = (top - foot).normalized()
    deep = foot - way * 0.5
    m.lathe([(0, 0), (r * 1.08, 0), (r, (top - deep).length), (0, (top - deep).length)], 8, [WOOD, WOOD, WOOD_LIGHT], turned(way, deep))
    at = foot + way * tie
    ring = [(r - 0.03, -0.12)]
    for k in range(3):
        ring += [(r + 0.02, -0.12 + k * 0.08), (r + 0.045, -0.08 + k * 0.08), (r + 0.02, -0.04 + k * 0.08 - 0.001)]
    ring += [(r - 0.03, 0.119)]
    shades = [ROPE] + [ROPE, ROPE, other(ROPE, -9)] * 3
    m.lathe(ring, 10, shades[:len(ring) - 1] + [ROPE], turned(way, at), ring=True)
    return at


def hang(a, b, sag, n):
    a, b = Vector(a), Vector(b)
    return [a.lerp(b, i / n) - UP * sag * 4 * (i / n) * (1 - i / n) for i in range(n + 1)]


def rope(m, a, b, sag, n=8, r=0.036):
    m.tube(hang(a, b, sag, n), r, 6, ROPE)


def strip(m, line, wide, flat):
    """A flat band along a line, facing along `flat`, seen from both sides, without ink."""
    p = []
    for i, q in enumerate(line):
        way = (line[min(i + 1, len(line) - 1)] - line[max(i - 1, 0)]).normalized()
        across = way.cross(flat).normalized() * wide / 2
        p += [q - across, q + across]
    faces = [(i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2) for i in range(len(line) - 1)]
    m.parts.append(([Vector(q) for q in p], faces, [THREAD] * len(faces), {(i * 2, i * 2 + 1) for i in range(1, len(line) - 1)}, set(range(len(p)))))


def net(m, a, b, upper, lower, cells, rows=5):
    """Gathered at both ends, hanging between two curves: `upper` and `lower` metres of sag."""
    a, b = Vector(a), Vector(b)
    flat = (b - a).cross(UP).normalized()
    at = lambda u, v: a.lerp(b, u) - UP * 4 * u * (1 - u) * (upper + (lower - upper) * v)
    for v in (0, 1):
        strip(m, [at(i / 14, v) for i in range(15)], 0.045, flat)
    for s in (-1, 1):
        for k in range(-rows, cells + rows):
            line = [((k + 0.5 + (s * (j - rows / 2) + rows / 2)) / cells, j / rows) for j in range(rows + 1)]
            line = [at(u, v) for u, v in line if 0.02 <= u <= 0.98]
            if len(line) > 1:
                strip(m, line, 0.024, flat)


# Feet and heads of the posts, measured in the approved picture on flat ground; the house builder's axes.
HOUSE = Vector((-2.83, 5.8, 0))
SIDE = Vector((0.777, 0.629, 0))  # to the right in the picture
POSTS = {1: ((-5.88, -3.85), 1.31, -0.12, 0.88), 2: ((-8.33, -0.33), 1.21, -0.10, 0.84), 3: ((-0.66, -6.12), 0.80, -0.03, 0.46),
         4: ((-0.02, -5.60), 0.26, 0.0, 0.13), 5: ((1.39, 11.04), 1.37, 0.13, 1.08), 6: ((4.83, 8.19), 1.38, 0.20, 0.98)}


def house_fence(nets, thin=False):
    m, tie = Model(), {}
    for k, (foot, high, lean, at) in POSTS.items():
        foot = Vector((*foot, 0)) - HOUSE
        tie[k] = post(m, foot, foot + UP * high + SIDE * lean, 0.10 if k == 4 else 0.135, at) if not thin else foot + UP * at
        if thin:
            m.rod(foot - UP * 0.4, foot + UP * high + SIDE * lean, 0.13, 4, WOOD)
    wall = Vector((-7.98, 0.3, 0.80)) - HOUSE      # the storeroom's front corner
    back = Vector((0.0, 11.5, 1.05)) - HOUSE       # the house's far corner
    for a, b, sag in ((tie[1], tie[2], 0.32), (tie[2], wall, 0.10), (tie[1], tie[3], 0.40), (tie[3], tie[4], 0.06), (tie[5], tie[6], 0.32), (back, tie[5], 0.10)):
        if thin:
            m.tube(hang(a, b, sag, 2), 0.04, 3, ROPE)
        else:
            rope(m, a, b, sag, 10 if (b - a).length > 2 else 5)
    if not thin:
        m.tube([tie[6], tie[6] + SIDE * 0.42 - UP * 1.1], 0.03, 5, ROPE)
    net(nets, tie[5] - UP * 0.06, tie[6] - UP * 0.10, 0.60, 0.92, 10, 4) if nets else None
    net(nets, back - UP * 0.04, tie[5] - UP * 0.10, 0.10, 0.72, 5, 4) if nets else None
    return m


def fence_unit(nets):
    m = Model()
    a = post(m, (0, 0, 0), (0.05, 0, 1.3), 0.13, 0.95)
    b = a + Vector((2.5, 0, 0))
    rope(m, a, b, 0.28)
    if nets:
        net(nets, a - UP * 0.06, b - UP * 0.06, 0.45, 0.82, 7, 4)
    return m


def far_unit():
    m = Model()
    m.rod((0, 0, -0.4), (0.05, 0, 1.3), 0.13, 4, WOOD)
    m.tube(hang((0.04, 0, 0.95), (2.54, 0, 0.95), 0.28, 2), 0.04, 3, ROPE)
    return m


# ---- barrel and rope

def barrel():
    m = Model()
    wood = [(0, 0), (0.31, 0), (0.385, 0.20), (0.42, 0.50), (0.42, 0.56), (0.385, 0.86), (0.32, 1.06), (0.27, 1.06), (0.27, 0.98), (0, 0.98)]
    m.lathe(wood, 14, [WOOD] * 6 + [WOOD_LIGHT, WOOD, other(WOOD, 8)])
    points, faces, colours, soft, quiet = m.parts[0]
    for i, f in enumerate(faces):  # every second stave a shade lighter: the game draws the seams
        mid = sum((points[q] for q in f), Vector()) / len(f)
        if math.hypot(mid.x, mid.y) > 0.3 and len(f) == 4 and colours[i] == WOOD and int((math.atan2(mid.y, mid.x) % math.tau) / math.tau * 14) % 2:
            colours[i] = other(WOOD, 9)
    for lo, hi, a, b in ((0.22, 0.30, 0.392, 0.402), (0.76, 0.84, 0.402, 0.392)):
        m.lathe([(a - 0.05, lo), (a + 0.018, lo), (b + 0.018, hi), (b - 0.05, hi)], 14, IRON, ring=True)
    m.parts = [([Vector((q.x * 1.08, q.y * 1.08, q.z * 1.06)) for q in part[0]], *part[1:]) for part in m.parts]  # as drawn
    return m


def woodpile():
    """Logs at right angles to the wall, ends to the front, between four posts. 1.6 m wide, 0.8 m high."""
    import random
    dice = random.Random(7)
    m = Model()
    for x in (-0.82, 0.82):
        for y, high in ((-0.10, 1.12), (-0.66, 1.04)):
            m.lathe([(0, 0), (0.072, 0), (0.066, high + 0.4), (0, high + 0.4)], 7, [WOOD, WOOD, WOOD_LIGHT], Matrix.Translation((x, y, -0.4)))
    m.box((-0.60, -0.62, 0.05), (0.60, -0.08, 0.70), "#5b4a3d", quiet=True)  # the dark between the logs
    ages = ("#e8cb9e", "#dfbd8f", "#d8c6a6", "#c4b194")              # fresh to grey
    rows = [7, 7, 7, 7, 5]
    z = 0.10
    for k, count in enumerate(rows):
        for i in range(count):
            x = (i - (count - 1) / 2) * 0.207 + (0.045 if k % 2 else -0.045) + dice.uniform(-0.022, 0.022)
            split = k > 0 and dice.random() < 0.35                   # some are split, most are round
            r = dice.uniform(0.098, 0.108) if not split else 0.108
            n = 5 if split else 7
            turn = dice.uniform(0, 360)
            lift = z + (dice.uniform(-0.02, 0.02) if k else 0)
            ring = [(x + r * q * math.cos(a), lift + r * 0.95 * q * math.sin(a)) for q, a in ((dice.uniform(0.80, 1.0) if split else dice.uniform(0.94, 1.0), math.radians(turn) + math.tau * j / n) for j in range(n))]
            front, back = -0.74 + dice.uniform(-0.035, 0.035), -0.03
            points = [(px, front, pz) for px, pz in ring] + [(px, back, pz) for px, pz in ring]
            faces = [tuple(range(n)), tuple(reversed(range(n, 2 * n)))] + [(j, j + n, (j + 1) % n + n, (j + 1) % n) for j in range(n)]
            bark = [WOOD, other(WOOD, -8), other(WOOD, 8)][dice.randrange(3)]
            soft = [] if split else [(j, j + n) for j in range(n)]
            m.part(points, faces, [ages[dice.choice((0, 0, 1, 1, 2, 3))], bark] + [bark] * n, soft)
        z += 0.168
    return m


def far_woodpile():
    m = Model()
    m.box((-0.76, -0.74, 0), (0.76, -0.03, 0.84), [WOOD, WOOD, "#b8925f", WOOD, WOOD, WOOD])
    return m


def far_barrel():
    m = Model()
    m.lathe([(0, 0), (0.34, 0), (0.45, 0.56), (0.34, 1.12), (0, 1.12)], 6, WOOD)
    return m


def coil():
    m = Model()
    m.rod((-0.03, 0.05, 1.36), (-0.05, -0.33, 1.60), 0.045, 6, WOOD_LIGHT)
    # Loose turns over the peg: narrow above, wide below, each of another length and hanging a little to one side.
    for k, (wide, high, aside) in enumerate(((0.125, 0.80, 0.015), (0.175, 0.93, -0.02), (0.215, 1.00, 0.03), (0.25, 1.10, -0.015))):
        turn = []
        for i in range(17):
            t = math.tau * i / 16
            down = (1 - math.cos(t)) / 2                                     # 0 on the peg, 1 at the lowest point
            x = wide * math.sin(t) * (0.62 + 0.50 * down) + aside * down * 2
            turn.append(Vector((-0.04 + x, -0.10 - 0.035 * k - 0.02 * math.sin(2 * t + k), 1.49 + 0.018 * k - high * down)))
        turn[-1] = turn[0] + Vector((0.004, 0, 0))
        m.tube(turn, 0.028, 6, other(ROPE, 8) if k % 2 else ROPE)
    m.tube([(0.06, -0.20, 0.52), (0.13, -0.24, 0.40), (0.17, -0.33, 0.16)], 0.030, 6, ROPE)
    m.tube([(-0.05, -0.23, 1.50), (-0.12, -0.26, 1.42), (-0.15, -0.26, 1.18), (-0.12, -0.27, 1.02)], 0.028, 6, ROPE)  # the free end
    # Turns lying on the ground, wound as one body.
    ring = [(0.24, 0.0), (0.38, 0.0)]
    for k in range(3):
        ring += [(0.415 - 0.012 * k, 0.035 + 0.07 * k), (0.385 - 0.012 * k, 0.07 + 0.07 * k)]
    ring += [(0.31, 0.225), (0.26, 0.20)]
    shade = [ROPE] + [x for k in range(3) for x in [other(ROPE, 7) if k == 1 else ROPE] * 2] + [ROPE] * 3
    m.lathe(ring, 16, shade[:len(ring)], Matrix.Translation((0, -0.62, 0)), ring=True)
    m.tube([(0.30, -0.80, 0.045), (0.52, -0.86, 0.04), (0.68, -0.98, 0.036)], 0.034, 6, ROPE)
    return m


def far_coil():
    m = Model()
    m.lathe([(0, 0), (0.4, 0), (0.36, 0.2), (0, 0.2)], 6, ROPE, Matrix.Translation((0, -0.62, 0)))
    m.box((-0.2, -0.17, 0.47), (0.2, -0.05, 1.45), ROPE)
    return m


if __name__ == "__main__":
    def save(name, near, far=None, nets=None):
        start()
        near.object(name)
        if nets:
            nets.object(name + "_mesh")
        if far:
            far.object("far_" + name)
        if name == "house_bell":
            empty("clapper", (0, 0, CLAPPER_Z))
        if name == "weather_vane":
            empty("arrow", (0, 0, 1.27))
        export(name + ".glb")

    far_bell = Model()
    far_bell.lathe([(0, -0.12), (0.15, -0.14), (0.22, -0.5), (0.33, -0.72), (0, -0.72)], 6, BELL)
    save("house_bell", bell(), far_bell)
    save("house_bell_clapper", clapper())
    save("beehive", hive(), far_hive())
    save("weather_vane", vane(), far_vane())
    save("weather_vane_arrow", vane_arrow())
    n = Model(); save("house_fence", house_fence(n), house_fence(None, True), n)
    save("rope_fence", fence_unit(None), far_unit())
    n = Model(); save("rope_fence_net", fence_unit(n), far_unit(), n)
    save("barrel", barrel(), far_barrel())
    save("rope_coil", coil(), far_coil())
    save("woodpile", woodpile(), far_woodpile())
