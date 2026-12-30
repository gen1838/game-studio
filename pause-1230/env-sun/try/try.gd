extends SceneTree
## Moves the bay's back wall in, metre by metre, until flight 12's 55 m are clear of rock; prints how far the rock stands behind.
func _init() -> void:
	var place: Dictionary = IslandMaker.read("res://flights/map.json")["islands"]["sunday"]
	for back in range(0, 9):
		seed(7)
		var maker := IslandMaker.new()
		maker._style = IslandMaker.style_of("sunday").duplicate(true); maker._place = IslandMaker.local(place)
		var done := false
		for one: Dictionary in maker._style["extra"]:
			if one.get("mode", "") == "cut" and float(one["at"][0]) == 4.0:
				one["at"][2] = 61.5 - back * 0.5; one["size"][2] = 24.3 + back * 0.5; done = true
		assert(done)
		maker.rock = RockShape.new({"shape": maker._shape(), "limewash": [], "grass_above": -4.0, "damp": 0.0})
		var found := {}
		for away in [0, 10, 20, 30, 40, 50, 55, 60, 70]:
			var ball := Vector3(4.0, -1.0 + maxf(away - 30.0, 0.0) * 0.12, 104.0 - away)
			var hit := 0
			for i in 4000:
				var u := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1))
				if u.length() < 1.0 and maker.rock.sdf(ball + u * 10.0) < 0.0: hit += 1
			found[away] = hit
		var box := 0
		for i in 8000:
			var z := randf_range(44.0, 104.0)
			if maker.rock.sdf(Vector3(randf_range(-8.0, 16.0), randf_range(-11.0, 9.0) + (2.5 if z < 54.0 else 0.0), z)) < 0.0: box += 1
		var wall := {}
		for y: float in [-8.0, -4.0, 0.0, 4.0]:
			var z := 60.0
			while z > 0.0 and maker.rock.sdf(Vector3(4.0, y, z)) > 0.0: z -= 0.25
			wall[y] = 2000.0 + z
		print("BALL back %.1f m: inside %s, box %d, wall's world z by local height %s" % [back * 0.5, found, box, wall])
		if found[50] == 0 and found[55] == 0 and box == 0:
			print("BACK %.1f" % (back * 0.5)); quit(); return
	print("BACK none"); quit()
