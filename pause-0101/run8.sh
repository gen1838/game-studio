SH="/home/user/game-studio/kitewake/.tools/own/flights+look+look-effects+pilots+props+sky+story+tests-test_sky_world.gd/shots"
BAKE= bash /tmp/claude-0/s/599889995537/scratchpad/t8.sh deck_far; cp "$SH/deck_far/deck_far.png" /tmp/claude-0/s/599889995537/scratchpad/v7/deck_before.png
python3 - <<'P'
p='/home/user/game-studio/kitewake/sky/kit.gd';s=open(p).read()
a="	box(at(Vector3(0.0, -0.46, 0.0)), Vector3(0.7, 0.5, l * 0.72), LIME)\n"
assert s.count(a)==1
s=s.replace(a,"	box(at(Vector3(0.0, -0.56, 0.0)), Vector3(w - 0.4, 0.42, l - 0.4), WOODL.darkened(0.22)) # joists: without them cloud shines through every gap, and from afar the deck flickers\n"+a)
open(p,'w').write(s)
p='/home/user/game-studio/kitewake/sky/island_maker.gd';s=open(p).read()
s=s.replace("const VERSION := 18","const VERSION := 19");open(p,'w').write(s)
P
node sky/make/bake.mjs 2>&1 | grep "BAKED\|ERROR" | cut -c1-150
BAKE= bash /tmp/claude-0/s/599889995537/scratchpad/t8.sh deck_far m_wheel; cp "$SH/deck_far/deck_far.png" /tmp/claude-0/s/599889995537/scratchpad/v7/deck_after.png; cp "$SH/m_wheel/m_wheel.png" /tmp/claude-0/s/599889995537/scratchpad/v7/m_wheel.png
rm -rf /tmp/claude-0/s/599889995537/scratchpad/copy/kitewake/sky /tmp/claude-0/s/599889995537/scratchpad/copy/kitewake/look /tmp/claude-0/s/599889995537/scratchpad/copy/kitewake/flights /tmp/claude-0/s/599889995537/scratchpad/copy/kitewake/props /tmp/claude-0/s/599889995537/scratchpad/copy/kitewake/tests /tmp/claude-0/s/599889995537/scratchpad/copy/kitewake/core /tmp/claude-0/s/599889995537/scratchpad/copy/kitewake/story /tmp/claude-0/s/599889995537/scratchpad/copy/kitewake/pilots /tmp/claude-0/s/599889995537/scratchpad/copy/kitewake/ui; tar -C /home/user/game-studio/kitewake --exclude=./.tools --exclude=./builds -cf - . | tar -C /tmp/claude-0/s/599889995537/scratchpad/copy/kitewake -xf -
python3 - <<'P'
p='/tmp/claude-0/s/599889995537/scratchpad/copy/kitewake/look/land.gdshader';s=open(p).read()
a="		// Rock shades without a tint of its own"
assert s.count(a)==1
s=s.replace(a,"		{ // checker: cubes of 4 m in the coordinates that the blocks are drawn in\n			ivec3 c4 = ivec3(floor(lb_bend(lp) / 4.0));\n			col = ((c4.x + c4.y + c4.z) & 1) == 0 ? vec3(0.92) : vec3(0.16, 0.3, 0.75);\n			ink = 0.0; face = n; grown = 0.0; open = step(0.3, COLOR.r);\n		}\n"+a)
open(p,'w').write(s)
P
cd /tmp/claude-0/s/599889995537/scratchpad/copy/kitewake; for n in m_side m_near under; do timeout 500 node tools/shot.mjs /tmp/claude-0/s/599889995537/scratchpad/$n.json --size 1920x1080 2>&1 | grep -E "^kite-|ERROR|^picture|^NO" | cut -c1-200 | head -5; done; echo DONE8
