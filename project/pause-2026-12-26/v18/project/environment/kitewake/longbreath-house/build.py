# python-with-bpy build.py [-x] [-v] [name ...]   builds the houses of Long Breath. -x writes the glb files here.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[HERE]+[os.path.join(HERE,'..',d) for d in ('goat-house','halfloaf-house','ladle-house','sunday-house','shrug-house','harbour-house')]
import breath, make; make.run(breath,HERE)
