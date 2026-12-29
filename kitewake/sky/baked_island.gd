class_name BakedIsland
extends Resource
## One finished island as sky/make/bake.mjs saved it in sky/baked/. Its middle is at zero.

## What it was made from. If the map or the style has changed since, IslandMaker.key() differs.
## What its rock was shaped from: while this stays the same, only the things on it are placed anew.
@export var rock_key := ""
@export var key := ""
@export var near_rock: ArrayMesh
@export var far_rock: ArrayMesh
## Plants and small wooden things, and everything that moves in the wind. Null when there is none.
@export var things: ArrayMesh
@export var cloth: ArrayMesh
## The bodies of what SkyPieces calls grown, where they are too many to be drawn as far as `things`. Otherwise null.
@export var plants: ArrayMesh
## Level slices through the rock for SkyBrow: {"from", "cell", "apart", "wide", "deep", "high", "full": 1 where all is rock}.
@export var brow: Dictionary = {}
## Every built thing by its name in pieces.json: name -> Array of Transform3D.
@export var pieces: Dictionary = {}
## And the measures they had then: name -> SkyPieces.measure().
@export var measures: Dictionary = {}
## What a kite can hit: the rock, and boxes as [Transform3D, Vector3 size].
@export var land: ConcavePolygonShape3D
@export var solids: Array = []
## Where steam leaves chimneys and pipes: [Vector3, size]. None on an island its people have left.
@export var vents: Array = []
## For an island whose style says "two_states": what only one of them has. "alive" and "closed" -> {"things", "cloth": ArrayMesh or null,
## "pieces", "solids", "vents": as above}. All above is there in both.
@export var loose: Dictionary = {}


## The island as it is in `state`. It shares all meshes with this one.
func in_state(state: String) -> BakedIsland:
	if loose.is_empty():
		return self
	var found := duplicate() as BakedIsland
	var more: Dictionary = loose.get(state, {})
	found.pieces = pieces.duplicate()
	for called: String in more.get("pieces", {}):
		found.pieces[called] = pieces[called] + more["pieces"][called] if pieces.has(called) else more["pieces"][called]
	found.solids = solids + more.get("solids", [])
	found.vents = vents + more.get("vents", [])
	return found
