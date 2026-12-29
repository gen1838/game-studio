import os,sys; D='/tmp/claude-0/s/599889995537/scratchpad/newv/test/look/soft/'
import shutil; O='/tmp/claude-0/s/599889995537/scratchpad/look/soft/f/look/soft/' # fresh copies of art's files
for f in ('soft.gdshaderinc','soft_piece.gdshader','soft_paint.gdshader'): shutil.copy(O+f,D+f)
def sub(f,L):
    s=open(D+f).read()
    if 'so_courses' in s : return
    for a,b in L: assert s.count(a)==1,(f,s.count(a),a); s=s.replace(a,b)
    open(D+f,'w').write(s)
sub('soft.gdshaderinc',[("const int S_GLOW = 13;","const int S_GLOW = 13; const int S_RUBBLE = 14; const int S_BLOCKS = 15;"),
 ("// `p` metres on the thing, `fine`",open('/tmp/claude-0/s/599889995537/scratchpad/newv/courses.glsl').read()+"// `p` metres on the thing, `fine`"),
 ("	} else if (kind == S_PLASTER) {","	} else if (kind == S_RUBBLE || kind == S_BLOCKS) { // the colour is laid in so_courses, here only the brush goes over it\n		col *= 1.0 + k * 0.22;\n	} else if (kind == S_PLASTER) {")])
for f in ('soft_piece.gdshader','soft_paint.gdshader'):
    sub(f,[("	Soft m = so_made(own, what,","	own = so_courses(own, what, UV.y, wp.y);\n	Soft m = so_made(own, what,")])
