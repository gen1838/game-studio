extends Node
var out := ""
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--show="): out = a.trim_prefix("--show=")
	Game.pause_without_focus = false; Game.load_progress("")
	run.call_deferred()
func ticks(n: int) -> void:
	RenderingServer.render_loop_enabled = false
	for i in n: await get_tree().physics_frame
	RenderingServer.render_loop_enabled = true
func snap(n: String) -> void:
	for i in 3: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n]); print("SNAP ", n)
func look(n: String, from: Vector3, at: Vector3, fov := 50.0) -> void:
	var c := Game.world.camera
	c.set_process(false); c.set_physics_process(false); c.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	c.fov = fov
	c.look_at_from_position(from, at)
	await snap(n)
func run() -> void:
	for i in 5: await get_tree().process_frame
	var ui := get_tree().root.find_child("Ui", true, false) as CanvasLayer
	ui.visible = false
	Preparing.on = false
	Game.start_flight("the_letter")
	Game.world.runner.set_physics_process(false)
	var me := Game.world.player
	var hands := Hands.new(); me.pilot = hands
	Game.world.put(me, {"position": [2, 153.5, -26], "yaw": 180, "pitch": -10.0, "speed": 21.0})
	await ticks(300)
	print("SEE landed ", me.model.landed, " at ", me.global_position)
	hands.spread = 0.0
	await ticks(60)
	var p: Vector3 = me.global_position
	await look("t1", p + Vector3(9, 1.6, -9), p + Vector3(-22, 14, 60), 52)
	await look("t2", p + Vector3(6, 0.4, -7), p + Vector3(-8, 3.5, 10), 55)
	await look("t3", p + Vector3(5, 1.2, 9), p + Vector3(-12, 5.0, -8), 50)
	await look("t4", p + Vector3(11, 1.0, 10), p + Vector3(-30, 16.0, -14), 55)
	await look("t5", p + Vector3(110, 60, 190), Vector3(-90, 185, 0), 45)
	await look("t6", p + Vector3(70, 40, -150), Vector3(-90, 190, 40), 50)
	await look("t7", Vector3(-150, 330, -260), Vector3(30, 80, 1130), 45)
	await look("t8", Vector3(-60, 172, -40), Vector3(10, 150, 60), 60)
	await look("t9", p + Vector3(3.2, 1.2, 4.6), p + Vector3(-1.2, 0.9, 0), 45)
	await stage(p, me)
	await fight()
	get_tree().quit()
func fight() -> void:
	Game.start_flight("first_whistle")
	Game.world.runner.set_physics_process(false)
	var me := Game.world.player
	var him: Node3D = null
	for k in Game.world.kites():
		if k != me: him = k
	var mine := Hands.new(); mine.spread = 0.0; me.pilot = mine
	var his := Hands.new(); his.spread = 0.0; him.pilot = his
	var places := [
		["f1", [40, 232, 1500], 0.0, [52, 246, 1445], 40.0, 0.7],
		["f2", [-190, 262, 1420], 25.0, [-160, 280, 1375], 60.0, -0.8],
		["f3", [150, 240, 330], -25.0, [128, 252, 285], -40.0, 0.8],
		["f4", [420, 250, 1080], 285.0, [372, 262, 1064], 250.0, -0.7]]
	for w in places:
		mine.steer = Vector2.ZERO; mine.fire = false; his.steer = Vector2.ZERO
		Game.world.put(me, {"position": w[1], "yaw": w[2], "speed": 36.0})
		Game.world.put(him, {"position": w[3], "yaw": w[4], "speed": 34.0})
		var c := Game.world.camera
		c.set_process(true); c.set_physics_process(true); c.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
		if c.has_method(&"cut"): c.call(&"cut")
		await ticks(20)
		his.steer = Vector2(w[5], 0.25); mine.steer = Vector2(w[5] * 0.35, 0.0)
		await ticks(16)
		mine.fire = true
		for i in 6: await get_tree().process_frame
		await snap(w[0] + "a")
		await ticks(14)
		await snap(w[0] + "b")
	# what the mirror sees: a rival close behind
	Game.world.put(me, {"position": [40, 250, 1500], "yaw": 0.0, "speed": 34.0})
	Game.world.put(him, {"position": [44, 256, 1545], "yaw": 4.0, "speed": 34.0})
	his.steer = Vector2(0.3, 0.1); mine.fire = false; mine.steer = Vector2.ZERO
	await ticks(12)
	me.visible = false
	await look("mirror", him.global_position + Vector3(-3, -1.5, -15), him.global_position + Vector3(0, 0.5, 0), 40)
const PARTS := "/tmp/claude-0/s/599889995537/scratchpad/ui/design/parts/"
func paint(kind: int, tint: Color, pic := "") -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://look/anime.gdshader")
	m.set_shader_parameter(&"kind", kind); m.set_shader_parameter(&"tint", tint)
	if pic != "":
		var i := Image.load_from_file(PARTS + pic); i.generate_mipmaps(); m.set_shader_parameter(&"picture", ImageTexture.create_from_image(i)); m.set_shader_parameter(&"tint", Color.WHITE)
	return m
## A board: the outline drawn forwards, with a soft edge. Its picture lies over the whole front.
func board(points: PackedVector2Array, size: Vector2, deep: float, what: Material, soft := 0.018) -> MeshInstance3D:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := points.size(); var inner := PackedVector2Array()
	for i in n:
		var a := points[(i + n - 1) % n]; var b := points[i]; var c := points[(i + 1) % n]
		var u := (b - a).normalized(); var v := (c - b).normalized()
		var w := (Vector2(-u.y, u.x) + Vector2(-v.y, v.x)).normalized()
		inner.append(b + w * soft / maxf(0.35, w.dot(Vector2(-u.y, u.x))))
	var put := func(q: Vector2, z: float, nn: Vector3) -> void:
		st.set_normal(nn); st.set_color(Color.WHITE); st.set_uv(Vector2(clampf(q.x / size.x + 0.5, 0.004, 0.996), clampf(0.5 - q.y / size.y, 0.01, 0.99))); st.add_vertex(Vector3(q.x, q.y, z))
	var z1 := deep / 2.0
	var tri := Geometry2D.triangulate_polygon(inner)
	for i in range(0, tri.size(), 3):
		for k: int in [0, 1, 2]:
			put.call(inner[tri[i + k]], z1, Vector3.BACK)
	for i in n:
		var j := (i + 1) % n
		var e := (points[j] - points[i]).normalized(); var o := Vector3(e.y, -e.x, 0)
		var mid := (o + Vector3.BACK).normalized()
		for q: Array in [[inner[i], z1, Vector3.BACK], [points[i], z1 - soft, o], [points[j], z1 - soft, o], [inner[i], z1, Vector3.BACK], [points[j], z1 - soft, o], [inner[j], z1, Vector3.BACK]]: put.call(q[0], q[1], mid)
		for q: Array in [[points[i], z1 - soft], [points[i], -z1], [points[j], -z1], [points[i], z1 - soft], [points[j], -z1], [points[j], z1 - soft]]: put.call(q[0], q[1], o)
	var m := MeshInstance3D.new(); m.mesh = st.commit(); m.material_override = what
	return m
func rect(w: float, h: float, seed_ := 1, arrow := 0.0) -> PackedVector2Array:
	var r := RandomNumberGenerator.new(); r.seed = seed_
	var j := func() -> float: return r.randf_range(-0.012, 0.012)
	var o := PackedVector2Array()
	# anticlockwise seen from the front
	for i in 5: o.append(Vector2(lerpf(-w / 2, w / 2 - arrow, i / 4.0), -h / 2 + j.call()))
	if arrow > 0.0: o.append(Vector2(w / 2, 0.02))
	for i in 5: o.append(Vector2(lerpf(w / 2 - arrow, -w / 2, i / 4.0), h / 2 + j.call()))
	return o
func rod(a: Vector3, b: Vector3, r: float, what: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = a.distance_to(b); c.radial_segments = 10
	m.mesh = c; m.material_override = what
	var y := (b - a).normalized(); var x := y.cross(Vector3(0.31, 0.2, 0.9)).normalized()
	m.transform = Transform3D(Basis(x, y, x.cross(y)), (a + b) / 2.0)
	return m
var gate: Node3D = null
func make_gate() -> Node3D:
	var g := Node3D.new()
	var dark := paint(4, Color("7f644b")); var rope := paint(0, Color("c9a97a")); var iron := paint(9, Color("5a5148"))
	for x: float in [-2.45, 2.45]:
		var post := board(rect(0.24, 4.3, 3 + int(x)), Vector2(0.24, 4.3), 0.24, dark, 0.03); post.position = Vector3(x, 2.15, 0); g.add_child(post)
		var cap := board(rect(0.36, 0.09, 5), Vector2(0.36, 0.09), 0.36, dark, 0.02); cap.position = Vector3(x, 4.33, 0); g.add_child(cap)
		g.add_child(rod(Vector3(x, 0.05, -0.02), Vector3(x, 0.4, -0.02), 0.19, rope))
	var beam := board(rect(5.1, 1.1, 9), Vector2(5.1, 1.1), 0.14, paint(4, Color.WHITE, "c_name.png"), 0.03); beam.position = Vector3(0, 3.55, 0.2); beam.rotation.z = 0.012; g.add_child(beam)
	var y := 2.55
	var rows := [["fly", 2.9, 0.70], ["practise", 2.15, 0.43], ["choose", 2.2, 0.43], ["settings", 1.75, 0.43], ["leave", 2.1, 0.43]]
	var i := 0
	for row: Array in rows:
		var w: float = row[1]; var h: float = row[2]
		var b := board(rect(w, h, 20 + i, 0.24 if i == 0 else 0.0), Vector2(w, h), 0.07, paint(4, Color.WHITE, "c_%s.png" % row[0]), 0.016)
		y -= h / 2.0
		b.position = Vector3(-2.35 + w / 2.0 - (0.22 if i == 0 else 0.0), y, 0.2 if i > 0 else 0.24); b.rotation.z = [0.02, -0.012, 0.01, -0.008, 0.014][i]
		g.add_child(b)
		if i == 0:
			for x: float in [-2.2, -0.2]: g.add_child(rod(Vector3(x, 3.05, 0.2), Vector3(x, 2.5, 0.22), 0.014, iron))
		else:
			for x: float in [-2.2, -2.2 + w - 0.45]: g.add_child(rod(Vector3(x, y + h / 2.0 + 0.1, 0.2), Vector3(x, y + h / 2.0 - 0.03, 0.2), 0.011, iron))
		y -= h / 2.0 + 0.075
		i += 1
	return g
func stage(p: Vector3, _me: Node3D) -> void:
	gate = make_gate(); Game.world.add_child(gate)
	var space := Game.world.get_world_3d().direct_space_state
	var n := 0
	for turn: float in [245.0, 225.0, 200.0, 285.0, 60.0]:
		n += 1
		var f := Vector3(sin(deg_to_rad(turn)), 0, cos(deg_to_rad(turn))); var r := f.cross(Vector3.UP)
		var from := p - f * 10.5 - r * 3.1; from.y = p.y + 0.35
		var base := from + f * 7.2 - r * 2.45
		var q := PhysicsRayQueryParameters3D.create(base + Vector3.UP * 8, base + Vector3.DOWN * 8); var hit := space.intersect_ray(q)
		base.y = hit["position"].y if hit.has("position") else p.y - 1.4
		gate.global_transform = Transform3D(Basis(Vector3.UP, atan2(-f.x, -f.z) + 0.22), base)
		print("SEE stage ", n, " base ", base, " hit ", hit.size())
		from.y = base.y + 1.75
		await look("c%d" % n, from, from + f * 10 + Vector3.UP * 0.75, 45)
	gate.visible = false
class Hands:
	extends RefCounted
	var spread := 1.0
	var steer := Vector2.ZERO
	var fire := false
	func think(_k: Node3D, _d: float) -> KiteInput:
		var i := KiteInput.new(); i.spread = spread; i.steer = steer; i.fire = fire; return i
