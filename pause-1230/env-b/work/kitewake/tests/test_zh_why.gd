extends RefCounted
## Why no house stands on a nose of Goat's horns. For environment B only.
func test_why(t: Check) -> void:
	var place: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://flights/map.json"))["islands"]["goat_island"]
	var m := IslandMaker.new()
	m.make("goat_island", place, true)
	var style := IslandMaker.style_of("goat_island")
	for p: Dictionary in style["machines"]:
		if p["type"] != "homesteads":
			continue
		var why := {}
		var add := func(k: String) -> void: why[k] = why.get(k, 0) + 1
		var ys := []
		for i in 8:
			for k in 8:
				var x := lerpf(p["x"][0], p["x"][1], i / 7.0)
				var z := lerpf(p["z"][0], p["z"][1], k / 7.0)
				var y := m.rock.ground(x, z, float(p["y"][1]) + 4.0)
				var at := Vector3(x, y, z)
				if i == k: ys.append(snappedf(y, 0.1))
				if y < p["y"][0] or y > p["y"][1]: add.call("height"); continue
				if m._near_deck(at, 8.0): add.call("deck"); continue
				if m._in_lane(at): add.call("lane"); continue
				if m._kit.near_step(at, 5.0): add.call("step")
				if m._kit.near_house(at, p["clear"]): add.call("house")
				if absf(m.rock.ground(x + 1.5, z, y + 4.0) - y) + absf(m.rock.ground(x, z + 1.5, y + 4.0) - y) > p["slope"]: add.call("slope"); continue
				var yaw := atan2(260.0 - x, -z)
				if not m._stands(at, yaw, 1.6, 1.1): add.call("stands"); continue
				var kind: String = p["kinds"][0]
				var stands := SkyPlaceThings._at_its_door(m, kind, m._kit.at(at, yaw, 1.0))
				if absf(stands.origin.y - y) > 1.6: add.call("door height"); continue
				if not SkyPlaceThings._has_yard(m, kind, stands): add.call("yard"); continue
				add.call("GOOD")
		print("NOTE home %s y %s: %s, ground %s" % [p["x"], p["y"], why, ys])
	t.ok(true, "")
