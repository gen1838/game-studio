# python-with-bpy build.py [-x] [-v] [name ...]   builds the houses of Sunday. -x writes the glb files here.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[HERE,os.path.join(HERE,'..','harbour-house')]
import sunday, make; make.run(sunday,HERE)
