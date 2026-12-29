class_name SoftIsland
extends Resource
## What an island has besides, for the new look (D45): made by sky/make/bake.mjs from the same recipe as its BakedIsland.
## What a kite can hit stays as it is.

@export var key := ""
@export var near_rock: ArrayMesh
@export var far_rock: ArrayMesh
@export var things: ArrayMesh
@export var cloth: ArrayMesh
## Square of SkyGrass.FIELD metres -> its tufts as a MultiMesh's buffer: 12 numbers for the place, 4 of its own.
@export var grass: Dictionary[Vector2i, PackedFloat32Array] = {}
## How many of them, the first ones, are still seen from SkyGrass.NEAR to SkyGrass.END.
@export var grass_far: Dictionary[Vector2i, int] = {}
## Flowers in the same squares: for each kind of SkyGrass.FLOWERS their places, as in `grass`.
@export var flowers: Array[Dictionary] = []
## What stands in place of the old clumps: "heather" and "bush" -> Array of Transform3D.
@export var plants: Dictionary = {}
## And how high the ground lies in the middle of the field.
@export var grass_high: Dictionary[Vector2i, float] = {}
## What only one state of the island has, as in BakedIsland: state -> {"things", "cloth"}.
@export var loose: Dictionary = {}
