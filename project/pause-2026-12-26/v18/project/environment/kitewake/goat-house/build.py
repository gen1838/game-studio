# python-with-bpy build.py [-x] [-v] [name ...]   builds the houses of Mind the Goat. -x writes the glb files here.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[HERE]+[os.path.join(HERE,'..',d) for d in ('sunday-house','shrug-house','harbour-house')]
import goat, make; make.run(goat,HERE)
