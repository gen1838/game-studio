class_name BakedIsland
extends Resource
## One finished island as sky/make/bake.mjs saved it in sky/baked/. Its middle is at zero.

## What it was made from. If the map or the style has changed since, IslandMaker.key() differs.
@export var key := ""
@export var near_rock: ArrayMesh
@export var far_rock: ArrayMesh
## Plants and small wooden things, and everything that moves in the wind. Null when there is none.
@export var things: ArrayMesh
@export var cloth: ArrayMesh
## Every built thing by its name in pieces.json: name -> Array of Transform3D.
@export var pieces: Dictionary = {}
## What a kite can hit: the rock, and boxes as [Transform3D, Vector3 size].
@export var land: ConcavePolygonShape3D
@export var solids: Array = []
