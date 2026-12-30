class_name SkyQuay
extends RefCounted
## What a harbour in a cliff needs: straight stairs up its wall, and what stands by it.


## A flight of steps from "from" up to "to", [x, y, z] each, "wide" m. Under it a wall goes down to the rock.
static func stairway(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var from := RockShape.v3(p["from"])
	var to := RockShape.v3(p["to"])
	var stone := Color.html(p["stone"])
	var wide: float = p.get("wide", 2.4)
	var count := ceili((to.y - from.y) / 0.32)
	var way := Vector3(to.x - from.x, 0.0, to.z - from.z)
	var long := way.length() / count
	var yaw := atan2(way.x, way.z)
	var side := way.normalized().cross(Vector3.UP)
	for i in count:
		var at := from.lerp(to, (i + 0.5) / count)
		at.y = from.y + (to.y - from.y) * (i + 1) / count
		var ground := m.rock.ground(at.x, at.z, at.y + 0.5)
		if i % 3 == 0: # the wall under three steps, in courses
			var middle := from.lerp(to, minf((i + 1.5) / count, 1.0))
			var high := at.y - 0.3 - ground + 1.0
			if ground > at.y - 30.0 and high > 0.6:
				kit.box(kit.at(Vector3(middle.x, ground - 1.0, middle.z), yaw), Vector3(wide * 0.94, high, long * 3.0 + 0.02), kit.vary(stone.darkened(0.12), 0.06))
		kit.box(kit.at(at + Vector3.DOWN * 0.42, yaw + kit.r.randf_range(-0.015, 0.015)), Vector3(wide, 0.42, long + 0.16), kit.vary(stone, 0.07))
		m._walks.append(at)
	var top := to
	for end: Array in [[top + way.normalized() * 0.9, 2.4], [Vector3(from.x, from.y, from.z) - way.normalized() * 0.7, 1.9]]: # a flat stone at each end
		kit.box(kit.at(end[0] + Vector3.DOWN * 0.5, yaw), Vector3(wide + 0.3, 0.52, end[1]), kit.vary(stone, 0.05))
	for across: float in [-1.0, 1.0]: # a kerb on both sides
		for i in range(0, count, 6):
			var a := from.lerp(to, float(i) / count) + side * across * (wide * 0.5 - 0.1)
			var b := from.lerp(to, minf(float(i + 6) / count, 1.0)) + side * across * (wide * 0.5 - 0.1)
			kit.beam(a + Vector3.UP * 0.2, b + Vector3.UP * 0.2, 0.3, kit.vary(stone.lightened(0.05), 0.05))


## An old bakehouse chimney: square, of slate, leaning a little, wider at its foot and at its head. "high" m.
static func stack(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var at := m._spot(p)
	at.y = m._drawn_ground(at) - 1.0
	var high: float = p["high"] + 1.0
	var stone := Color.html(p["stone"])
	var rows := ceili(high / 1.1)
	var lean := Vector3(0.018, 0.0, 0.01)
	for i in rows:
		var y := high * i / rows
		var share := float(i) / rows
		var size := lerpf(3.4, 2.1, minf(share * 1.3, 1.0)) + (0.5 if i == rows - 2 else 0.25 if i == rows - 3 else 0.0)
		kit.box(kit.at(at + lean * y + Vector3.UP * y, float(p.get("yaw", 0.0)) + kit.r.randf_range(-0.02, 0.02)), Vector3(size, high / rows + 0.02, size), kit.vary(stone, 0.09), 0.985)
	m.out.solids.append([kit.at(at + lean * high * 0.5 + Vector3.UP * high * 0.5, p.get("yaw", 0.0)), Vector3(2.9, high, 2.9)])
