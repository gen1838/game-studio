import subprocess
G=lambda f:subprocess.check_output(['git','-C','/home/user/game-studio','show','1512f07:kitewake/look/'+f],text=True)
def r(s,a,b):
    assert s.count(a)==1,(s.count(a),a); return s.replace(a,b)
s=G('kite_line.gdshader')
s=r(s,"varying float strong;","// At night a pale cool light grows inside the dark border of a rival's cloth, or nobody finds him. 0 by day. The dark\n// stays on both sides of it: before a bright evening sky or cloud that is what shows.\nuniform float night = 0.0;\nconst vec3 NIGHT_EDGE = vec3(0.74, 0.86, 0.96);\n\nvarying float strong;\nvarying float glow;\nvarying float across;")
s=r(s,"	strong = an_line(at, way, UV, PROJECTION_MATRIX[1][1], px * COLOR.a, wing ? cap_wing : cap * COLOR.a","	glow = wing ? night : 0.0;\n	across = UV.x;\n	strong = an_line(at, way, UV, PROJECTION_MATRIX[1][1], px * COLOR.a * (1.0 + 0.8 * glow), wing ? cap_wing * (1.0 + 3.6 * night) : cap * COLOR.a")
s=r(s,"	ALBEDO = an_screen(an_ink(COLOR.rgb) * day, white);","	float soft = max(fwidth(across), 0.001);\n	float core = clamp((0.66 * glow - abs(across)) / soft + 0.5, 0.0, 1.0) * step(0.001, glow);\n	ALBEDO = an_screen(mix(an_ink(COLOR.rgb) * day, NIGHT_EDGE, core), white);")
open('edge/look/kite_line.gdshader','w').write(s)
s=G('kite_model.gd')
s=r(s,"const LINES_UNTIL := 60.0\n","const LINES_UNTIL := 60.0\n## Between these brightnesses of the shade, see _see_scene, the pale edge of the night comes in: at half past six in the evening.\nconst DUSK := Vector2(0.76, 0.72)\n")
s=r(s,"	for paint in _paints:\n		paint.set_shader_parameter(&\"white\", white)\n","	var night := 0.0 if person == \"tam\" or lamp else smoothstep(DUSK.x, DUSK.y, bright)\n	for paint in _paints:\n		paint.set_shader_parameter(&\"white\", white)\n		paint.set_shader_parameter(&\"night\", night)\n")
i=s.index("var _paints: Array"); s=s[:i]+"## Carries a lamp, which shows him well enough: no pale edge at night.\nvar lamp := false\n"+s[i:]
open('edge/look/kite_model.gd','w').write(s)
