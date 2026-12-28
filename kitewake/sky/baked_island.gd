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
