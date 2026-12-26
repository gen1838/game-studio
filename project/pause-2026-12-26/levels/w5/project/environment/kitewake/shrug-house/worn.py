# Where the plaster of the potter's house is worn, measured in the approved picture. ../harbour-house/worn_picture.py paints it, shrug.py lays it flat into the wall.
# name: (origin, along, up, out of the wall), corner of its field in worn.png (metres from the left and from the bottom; the picture is 4 x 4 m, these fields lie in its lower half), (along, up) of the outline.
X,Y,Z=(1,0,0),(0,1,0),(0,0,1); N_=(0,-1,0); SIZE=(4.,4.)
NICHE=-3.80; FRONT=.78; EDGE=.40 # side of the door niche; front of the bench and the height of its edge
WORN=dict(
 corner_gable=(((0,0,0),X,Z,N_),(3.42,1.26),[(.06,.96),(-.06,.955),(-.10,.92),(-.14,.87),(-.22,.81),(-.25,.71),(-.23,.61),(-.16,.54),(-.09,.51),(-.06,.48),(.06,.48)]),
 corner_long=(((0,0,0),Y,Z,X),(3.42,1.26),[(-.06,.96),(.06,.955),(.13,.935),(.17,.90),(.21,.84),(.27,.795),(.36,.805),(.43,.76),(.46,.68),(.41,.60),(.35,.54),(.23,.51),(.14,.485),(.06,.48),(-.06,.48)]),
 door_gable=(((NICHE,0,0),X,Z,N_),(3.70,.50),[(.06,1.41),(-.055,1.41),(-.10,1.33),(-.15,1.24),(-.21,1.16),(-.29,1.135),(-.40,1.11),(-.42,1.0),(-.34,.965),(-.31,.90),(-.27,.845),(-.17,.825),(-.055,.78),(.06,.78)]),
 door_side=(((NICHE,0,0),Y,Z,X),(3.70,.50),[(-.06,1.41),(.055,1.41),(.08,1.25),(.12,1.12),(.105,1.0),(.06,.90),(.055,.78),(-.06,.78)]),
 bench_front=(((FRONT,0,EDGE),Y,Z,X),(-.96,.40),[(.99,0),(4.14,0),(4.14,-.30),(4.0,-.315),(3.86,-.32),(3.62,-.315),(3.55,-.30),(3.565,-.24),(3.50,-.19),(3.42,-.12),(3.34,-.075),(3.18,-.05),(3.02,-.065),(2.84,-.05),(2.60,-.085),(2.34,-.06),(2.16,-.055),(1.96,-.05),(1.80,-.075),(1.75,-.11),(1.71,-.17),(1.63,-.235),(1.50,-.265),(1.36,-.245),(1.20,-.255),(1.115,-.24),(.99,-.24)]),
 bench_side=(((0,1.05,EDGE),X,Z,N_),(3.18,.40),[(-.1,0),(.84,0),(.84,-.06),(.715,-.06),(.60,-.045),(.50,-.075),(.36,-.04),(.24,-.055),(.12,-.03),(.0,-.045),(-.1,-.045)]),
 bench_end=(((0,4.08,EDGE),X,Z,Y),(.12,1.90),[(-.1,0),(.84,0),(.84,-.30),(.715,-.30),(.64,-.22),(.55,-.12),(.42,-.06),(.24,-.075),(.12,-.04),(-.1,-.045)]))
TOP=((FRONT,0,EDGE),Y,(-1,0,0),Z) # the bench top goes on above the field of its front
def place(name,a,b): (cx,cy)=WORN[name][1]; return ((cx+a)/SIZE[0],(cy+b)/SIZE[1])
# up of the wall fields counts from here
BASE=dict(corner_gable=.40,corner_long=.40,door_gable=.70,door_side=.70,bench_front=0,bench_side=0,bench_end=0)
def field(name,a,b): return place(name,a,b-BASE[name])
