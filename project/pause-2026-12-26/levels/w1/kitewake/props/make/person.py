"""A plain figure 1.70 m tall, to judge sizes by. Not for the game: set PROPS_OUT to a scratch folder."""
from kit import *
start()
m = Model()
m.lathe([(0, 1.46), (0.075, 1.48), (0.105, 1.58), (0.085, 1.67), (0, 1.70)], 10, CREAM, soft_all=True)
m.lathe([(0, 0.80), (0.16, 0.80), (0.14, 1.02), (0.19, 1.36), (0.07, 1.45), (0, 1.45)], 10, "#3f5f61", soft_all=True)
for s in (-1, 1):
    m.rod((s * 0.09, 0, 0), (s * 0.085, 0, 0.86), 0.06, 8, "#38352f", 0.08)
    m.beam((s * 0.09, 0.05, 0.04), (s * 0.09, -0.17, 0.04), 0.09, 0.08, "#7e5238")
    m.rod((s * 0.2, 0, 1.36), (s * 0.27, -0.03, 0.78), 0.05, 8, "#3f5f61", 0.04)
m.object("person")
export("person.glb")
