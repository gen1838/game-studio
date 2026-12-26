# python-with-bpy build.py [-x] [-v] [name ...]   builds the houses and the windmill of Halfloaf. -x writes the glb files here.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[HERE]+[os.path.join(HERE,'..',d) for d in ('goat-house','ladle-house','sunday-house','shrug-house','harbour-house')]
import loaf, make; make.run(loaf,HERE)
