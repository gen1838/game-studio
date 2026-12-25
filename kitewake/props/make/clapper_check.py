"""At which angle does the harbour bell's clapper touch the bell? From the same outlines as the models. By props.
Run: <python with bpy> clapper_check.py"""
import math
K, DROP, PIVOT, SIDES = 5.5, -.42, -1.30, 20
inner = [(x * K, z * K + DROP) for x, z in [(.33, -.665), (.285, -.665), (.215, -.50), (.175, -.33), (.13, -.12), (0, -.12)]]
flat = math.cos(math.pi / SIDES)                       # the middle of a flat side lies nearer than its corners
ball = [(.24, -2.21), (.42, -2.55), (.30, -2.89), (.085, -.4), (.085, -2.1), (.06, -3.27)]


def wall(z):
    for (r0, z0), (r1, z1) in zip(inner, inner[1:]):
        if min(z0, z1) <= z <= max(z0, z1) and z0 != z1:
            return (r0 + (r1 - r0) * (z - z0) / (z1 - z0)) * flat
    return 99 if z < inner[0][1] else 0


for tenth in range(600):
    a = math.radians(tenth / 10)
    hit = [(r, z) for r, z in ball if r * math.cos(a) - z * math.sin(a) >= wall(PIVOT + z * math.cos(a) + r * math.sin(a))]
    if hit:
        print("touches at", tenth / 10, "degrees, with the point", hit[0], "- that is", round(tenth / 3600, 4), "turns; the rope's end moves aside", round(3.27 * math.sin(a), 2), "m")
        break
