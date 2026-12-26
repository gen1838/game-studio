"""large side views"""
import sys;sys.argv=['x'];exec(open('vview.py').read().split("if __name__")[0])
P=H.head();f=Image.open('vesna_face_calm.png');o=Image.new('RGB',(2100,1400))
for i,a in enumerate((60,90,135,180,-135,-90)): o.paste(render(P,Rz(-a),np.array([0,.03,.150]),.40,700,700,f),(700*(i%3),700*(i//3)))
o.save('z.png')
