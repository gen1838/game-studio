extends RefCounted
## Finds places for the quilts on the baked Long Breath and writes them to quilts.json. Environment B only.
const S := "/tmp/claude-0/s/599889995537/scratchpad/env-b/"
## On each house: where a window's sill is. x, y, z, yaw, size (house's own metres)
const SILLS := {
	"longbreath_low": [[0.0, 3.36, 2.83, 0.0, 0.75], [0.7, 1.61, -2.83, PI, 0.72], [2.53, 1.61, 0.0, PI / 2.0, 0.72], [-2.53, 1.61, 0.0, -PI / 2.0, 0.72]],
	"longbreath_tall": [[0.0, 4.86, 2.63, 0.0, 0.95], [0.95, 3.11, 2.63, 0.0, 0.7], [0.7, 3.11, -2.63, PI, 1.2], [2.43, 3.11, 1.1, PI / 2.0, 1.2], [2.43, 3.11, -1.1, PI / 2.0, 1.2], [-2.43, 3.11, 0.0, -PI / 2.0, 1.2]],
	"longbreath_store": [[-3.43, 1.59, 0.0, -PI / 2.0, 0.72], [3.43, 1.59, 0.0, PI / 2.0, 0.72], [0.0, 1.54, -2.53, PI, 0.72]]}
## Where those who fly in look from, on the island: far out, before the harbour and over its deck.
const EYES: Array[Vector3] = [Vector3(150, 40, -140), Vector3(112, 20, -62), Vector3(106, 13, 34)]
func test_places(t: Check) -> void:
	Game.load_progress("")
	Game.start_flight("zz_q0", 1)
	await t.ticks(3)
	var space := Game.world.get_world_3d().direct_space_state
	var middle := Vector3(20, 210, 4000)
	var place: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://flights/map.json"))["islands"]["long_breath"]
	var baked := load(IslandMaker.file("long_breath", place)) as BakedIsland
	var soft := load("res://sky/baked/soft_long_breath.res") as SoftIsland
	var drawn: PackedVector3Array = soft.things.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var recipe: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://sky/islands/long_breath.json"))
	var ways: Array[Vector2] = []
	for one: Dictionary in recipe["machines"]:
		if one["type"] == "lane":
			for i in one["through"].size() - 1:
				var a := Vector2(one["through"][i][0], one["through"][i][1])
				var b := Vector2(one["through"][i + 1][0], one["through"][i + 1][1])
				for k in 9: ways.append(a.lerp(b, k / 8.0))
	var ground := func(x: float, z: float) -> float:
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(middle + Vector3(x, 12, z), middle + Vector3(x, -6, z), 1))
		return hit["position"].y - middle.y if not hit.is_empty() else INF
	var hang := []
	var doors: Array[Vector3] = []
	var flags: Array[Vector3] = [] # along the wind flag's cloth
	var all := []
	var house := 0
	for called: String in baked.pieces:
		for x: Transform3D in baked.pieces[called]:
			if called == "wind_flag":
				for k in 6: flags.append(x * Vector3(k * 2.0, 12.3, 0))
				for k in 5: flags.append(x * Vector3(0, k * 3.0, 0))
			if not called.begins_with("longbreath_"): continue
			var door: Array = SkyPieces.about(called).get("door", [])
			if not door.is_empty(): doors.append(x * Vector3(door[0][0], 0, door[0][1] + 1.5))
			house += 1
			for sill: Array in SILLS.get(called.trim_suffix("_b"), []):
				var at := x * Vector3(sill[0], sill[1], sill[2])
				var yaw: float = x.basis.get_euler().y + sill[3]
				var out := Vector3(sin(yaw), 0, cos(yaw))
				var clear := space.intersect_ray(PhysicsRayQueryParameters3D.create(middle + at + out * 0.25 + Vector3.DOWN * 0.8, middle + at + out * 1.6 + Vector3.DOWN * 0.8, 1)).is_empty()
				var foot: float = ground.call(at.x + out.x * 0.25, at.z + out.z * 0.25)
				var hem := at + Vector3.DOWN * 1.9 * float(sill[4])
				if not clear or foot > hem.y - 0.05: continue
				var seen := 0.0 # how much of it one sees flying in
				for eye in EYES:
					var on := at + out * 0.3 + Vector3.DOWN * 0.8 * float(sill[4])
					var faces := out.dot((eye - on).normalized())
					if faces > 0.25 and space.intersect_ray(PhysicsRayQueryParameters3D.create(middle + eye, middle + on, 1)).is_empty():
						seen += faces * float(sill[4])
				all.append({"house": house, "seen": seen, "one": ["", snappedf(at.x, 0.01), snappedf(at.y, 0.01), snappedf(at.z, 0.01), snappedf(yaw, 0.001), sill[4]]})
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["seen"] > b["seen"])
	var on_house: Dictionary[int, int] = {}
	var front := 0
	for one: Dictionary in all: # first those that are seen from the air, at most three on a house
		if one["seen"] > 0.3 and front < 22 and on_house.get(one["house"], 0) < 3:
			on_house[one["house"]] = on_house.get(one["house"], 0) + 1
			one["one"][0] = "quilt_gable_" + ["blue", "green", "lilac"][front % 3]
			front += 1
			hang.append(one["one"])
	var back := 0
	for one: Dictionary in all: # and a few on the street side
		if one["one"][0] == "" and hang.size() < 28 and one["seen"] < 0.05 and on_house.get(one["house"], 0) < 3:
			on_house[one["house"]] = on_house.get(one["house"], 0) + 1
			one["one"][0] = "quilt_gable_" + ["cream", "green", "grey"][back % 3]
			back += 1
			hang.append(one["one"])
	print("NOTE windows: %d possible, %d seen from the air, %d of them hung, %d on the street side, on %d houses" % [all.size(), all.filter(func(o: Dictionary) -> bool: return o["seen"] > 0.3).size(), front, back, on_house.size()])
	var gables := hang.size()
	var rails := []
	var dice := RandomNumberGenerator.new()
	dice.seed = 25
	var box := BoxShape3D.new()
	var ask := PhysicsShapeQueryParameters3D.new()
	ask.shape = box
	ask.collision_mask = 1
	var set_ := []
	var blues := ["blue", "brown", "lilac"]
	for turn in 24000:
		if hang.size() - gables >= 19 or rails.size() >= 7: break
		var many := (4 if rails.size() < 2 else 3)
		var half := many * 2.35 * 0.5 + 0.1
		var on := Vector2(dice.randf_range(60, 84), dice.randf_range(-46, -8)) if turn < 12000 and rails.size() < 4 else Vector2(dice.randf_range(56, 84), dice.randf_range(-48, 30)) if turn < 18000 else Vector2(dice.randf_range(28, 84), dice.randf_range(-48, 56)) # first where one sees them coming in
		var yaw := -0.75 + dice.randf_range(-0.3, 0.3) + (PI if dice.randf() < 0.5 else 0.0) # broad side to those who fly in from the sunlit rock
		var along := Vector2(cos(yaw), -sin(yaw)) # the rail's way; the quilts look along +Z turned by yaw
		var near := func(list: Array, far: float) -> bool:
			return list.any(func(w: Variant) -> bool:
				var q: Vector2 = w if w is Vector2 else Vector2(w.x, w.z)
				return Geometry2D.get_closest_point_to_segment(q, on - along * half, on + along * half).distance_to(q) < far)
		var hidden := false # by the wind flag, for those who fly in
		for eye: Vector3 in [EYES[1]]:
			for end: float in [-1.0, 0.0, 1.0]:
				var there := Vector3(on.x + along.x * half * end, 1.5, on.y + along.y * half * end) - eye
				for q in flags:
					if there.angle_to(q - eye) < deg_to_rad(2.0): hidden = true
		if hidden: continue
		if near.call(ways, 3.2) or near.call(doors, 3.6) or near.call(set_, 6.0): continue
		var heights := []
		for k in 5:
			var q := on + along * half * (k / 2.0 - 1.0)
			heights.append(ground.call(q.x, q.y))
		if heights.max() > 3.0 or heights.max() - heights.min() > 0.55: continue
		var y: float = heights.max()
		box.size = Vector3(half * 2.0 + 0.6, 1.5, 2.2)
		ask.transform = Transform3D(Basis(Vector3.UP, yaw), middle + Vector3(on.x, y + 1.25, on.y))
		if not space.intersect_shape(ask, 1).is_empty(): continue
		var own := Transform3D(Basis(Vector3.UP, yaw), Vector3(on.x, y, on.y)).affine_inverse()
		var full := false
		for v in drawn:
			var l := own * v
			if absf(l.x) < half + 0.3 and absf(l.z) < 0.8 and l.y > 0.3 and l.y < 2.6: full = true; break
		if full: continue
		var top := y + 2.0
		rails.append([[snappedf(on.x - along.x * half, 0.01), snappedf(top - 0.05, 0.01), snappedf(on.y - along.y * half, 0.01)], [snappedf(on.x + along.x * half, 0.01), snappedf(top - 0.05, 0.01), snappedf(on.y + along.y * half, 0.01)], snappedf(top - heights.min() + 0.4, 0.01)])
		set_.append(on)
		for k in many:
			var q := on + along * (k - (many - 1) * 0.5) * 2.35
			hang.append(["quilt_rail_" + blues[(k + rails.size()) % 3], snappedf(q.x, 0.01), snappedf(top, 0.01), snappedf(q.y, 0.01), snappedf(yaw + dice.randf_range(-0.03, 0.03), 0.001), 1.25])
	for one: Array in rails: print("NOTE rail %s to %s" % [one[0], one[1]])
	print("NOTE quilts: %d at gables, %d on %d rails" % [gables, hang.size() - gables, rails.size()])
	FileAccess.open(S + "quilts.json", FileAccess.WRITE).store_string(JSON.stringify({"hang": hang, "rails": rails}))
	t.ok(hang.size() >= 40 and hang.size() <= 50, "40 to 50 quilts, found %d" % hang.size())
