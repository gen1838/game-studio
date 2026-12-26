import sys,glob,os; import numpy as np; from PIL import Image
# comp.py out.png in1.png [in2.png ...]: average passes, lay over the plain grey of look.md
A=np.mean([np.asarray(Image.open(p).convert('RGBA'),float) for p in sys.argv[2:]],0); a=A[...,3:]/255; o=A[...,:3]*a+np.array([0xD9,0xD9,0xD7])*(1-a)
Image.fromarray(np.uint8(np.clip(o+.5,0,255))).save(sys.argv[1])
