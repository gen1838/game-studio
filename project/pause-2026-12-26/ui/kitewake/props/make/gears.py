"""Do the winch's gears clash? Turns both through one tooth of the large gear in 60 steps and looks for crossing sides. No Blender window."""
from winch import *
def at(shape, middle, turn):
    c, s = math.cos(turn), math.sin(turn)
    return [(middle[0] + x * c - y * s, middle[1] + x * s + y * c) for x, y in shape]
def cross(a, b, c, d):
    o = lambda p, q, r: (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0])
    return o(a, b, c) * o(a, b, d) < 0 and o(c, d, a) * o(c, d, b) < 0
large, small = gear(LARGE, MODULE, LARGE_TURN), gear(SMALL, MODULE, SMALL_TURN)
clash = 0
for k in range(60):
    t = math.tau / LARGE * k / 60
    a, b = at(large, (0, 0), t), at(small, (CRANK_AXLE.x, CRANK_AXLE.z - AXLE.z), -t * LARGE / SMALL)
    hits = sum(cross(a[i], a[i - 1], b[j], b[j - 1]) for i in range(len(a)) for j in range(len(b)))
    clash += hits > 0
print("steps with crossing teeth:", clash, "of 60")
