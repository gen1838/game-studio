"""At which angle does a clapper touch its bell? From the same outlines as the models. By props.
Run: python3 clapper_check.py"""
import math
INNER = [(.33, -.665), (.285, -.665), (.215, -.50), (.175, -.33), (.13, -.12), (0, -.12)]


def touch(name, k, wide, tall, drop, pivot, sides, clapper):
    inner = [(x * k * wide, z * k * tall + drop) for x, z in INNER]
    flat = math.cos(math.pi / sides)                   # the middle of a flat side lies nearer than its corners

    def wall(z):
        for (r0, z0), (r1, z1) in zip(inner, inner[1:]):
            if min(z0, z1) <= z <= max(z0, z1) and z0 != z1:
                return (r0 + (r1 - r0) * (z - z0) / (z1 - z0)) * flat
        return 99 if z < inner[0][1] else 0

    for tenth in range(600):
        a = math.radians(tenth / 10)
        hit = [(r, z) for r, z in clapper if r * math.cos(a) - z * math.sin(a) >= wall(pivot + z * math.cos(a) + r * math.sin(a))]
        if hit:
            print(name, "touches at", tenth / 10, "degrees,", round(tenth / 3600, 4), "turns, with the point", hit[0])
            return


touch("great bell", 5.5, 1, 1, -.42, -1.30, 20, [(.24, -2.21), (.42, -2.55), (.30, -2.89), (.085, -.4), (.085, -2.1), (.06, -3.27)])
touch("handle bell", 2.55, .88, 1.06, -.24, -.70, 16, [(.10, -1.08), (.145, -1.22), (.10, -1.36), (.035, -.2), (.035, -1.0)])
