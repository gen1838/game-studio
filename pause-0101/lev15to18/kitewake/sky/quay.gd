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


## The lane's lamp on its mast: two spars, one fished to the other, in a stone foot, held by ropes no further out than
## "ropes" m. "at" [x, z] on the rock, "top": how high the lamp hangs, local. Dark glass while the island is closed.
static func mast(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var foot := m._spot(p)
	foot.y = m._drawn_ground(foot)
	var top: float = p["top"]
	var high := top - foot.y
	var wood := Color.html(p.get("wood", "#8d8580"))
	var stone := Color.html(p["stone"])
	var iron := Color(0.2, 0.19, 0.21)
	var rope := Color(0.5, 0.45, 0.4)
	kit.houses.append(foot)
	kit.box(kit.at(foot + Vector3.DOWN * 1.2, 0.4), Vector3(4.0, 2.0, 4.0), kit.vary(stone, 0.06), 0.96)
	kit.box(kit.at(foot + Vector3.UP * 0.8, 0.4), Vector3(2.5, 0.9, 2.5), kit.vary(stone, 0.06), 0.92)
	var joint := high * 0.55
	kit.rod(foot, foot + Vector3.UP * (joint + 3.0), 0.55, 0.42, wood, 10)
	kit.rod(foot + Vector3(0.0, joint, 0.62), foot + Vector3(0.0, high - 1.6, 0.0), 0.36, 0.24, wood.darkened(0.08), 8)
	for up: float in [0.4, 1.5, 2.6]: # iron bands where the upper spar is lashed to the lower
		kit.box(kit.at(foot + Vector3(0.0, joint + up, 0.3)), Vector3(1.15, 0.28, 1.6), iron)
	for i in int((high - 5.0) / 0.9): # cleats to climb by, left and right in turn
		var y := 2.4 + i * 0.9
		kit.box(kit.at(foot + Vector3(0.62 if i % 2 == 0 else -0.62, y, 0.0)), Vector3(0.5, 0.12, 0.16), wood.darkened(0.2))
	var out: float = p.get("ropes", 13.0)
	for i in 3:
		var turn := PI / 6.0 + TAU / 3.0 * i
		var ring := foot + Vector3(cos(turn), 0.0, sin(turn)) * out
		ring.y = m._drawn_ground(Vector3(ring.x, m.rock.ground(ring.x, ring.z, foot.y + 6.0), ring.z))
		kit.houses.append(ring)
		kit.box(kit.at(ring + Vector3.DOWN * 0.6, turn), Vector3(1.1, 1.0, 1.1), kit.vary(stone, 0.07), 0.9)
		kit.rod(ring + Vector3.UP * 0.3, foot + Vector3.UP * (joint + 1.2), 0.06, 0.06, rope, 4)
		kit.rod(ring + Vector3.UP * 0.3, foot + Vector3.UP * (high - 2.6), 0.06, 0.06, rope, 4)
	var head := foot + Vector3.UP * high
	kit.box(kit.at(head + Vector3.DOWN * 1.9), Vector3(3.0, 0.22, 3.0), wood.darkened(0.12)) # the keeper's boards
	kit.box(kit.at(head + Vector3.DOWN * 1.7), Vector3(1.5, 0.35, 1.5), iron)
	m._only("closed", func() -> void: m._kit.box(m._kit.at(head + Vector3.DOWN * 1.35), Vector3(1.3, 2.4, 1.3), SkyKit.GLASS))
	m._only("alive", func() -> void: m._kit.box(m._kit.at(head + Vector3.DOWN * 1.35), Vector3(1.3, 2.4, 1.3), SkyKit.LAMP))
	for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		kit.beam(head + Vector3(q.x * 0.72, -1.4, q.y * 0.72), head + Vector3(q.x * 0.72, 1.1, q.y * 0.72), 0.14, iron)
	kit.box(kit.at(head + Vector3.UP * 1.05), Vector3(2.3, 1.0, 2.3), Color(0.42, 0.38, 0.42), 0.12)
	m.out.solids.append([kit.at(foot + Vector3.UP * high * 0.5), Vector3(1.2, high, 1.2)])
	m.out.solids.append([kit.at(head + Vector3.DOWN * 0.1), Vector3(3.0, 4.0, 3.0)])
