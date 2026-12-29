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
func clock(h: float) -> void:
	for n in get_tree().root.find_children("*", "", true, false):
		if n.has_method(&"set_hour"): n.call(&"set_hour", h)
func fdir(turn: float) -> Vector3: return Vector3(sin(deg_to_rad(turn)), 0, cos(deg_to_rad(turn)))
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
	hands.spread = 0.0
	await ticks(60)
	var p: Vector3 = me.global_position
	print("SEE landed ", me.model.landed, p)
	gate = make_gate(); Game.world.add_child(gate)
	var f := Vector3.LEFT; var r := f.cross(Vector3.UP)
	for v: Array in [["ctitle", 130.0, 270.0, 6.6, 2.7, 8.3, 4.1, 0.15, 15.6, 50.0, 1.75], ["ctitle2", 130.0, 262.0, 7.6, 3.0, 9.0, 4.4, 0.13, 9.2, 48.0, 1.6], ["ctitle3", 180.0, 228.0, 7.6, 2.9, 9.4, 4.0, 0.18, 12.0, 47.0, 1.1]]:
		Game.world.put(me, {"position": [2.0, p.y + 0.05, -0.5], "yaw": v[1], "speed": 3.0})
		hands.spread = 1.0
		await ticks(150)
		hands.spread = 0.0
		await ticks(45)
		p = me.global_position
		print("SEE ", v[0], " landed ", me.model.landed, " at ", p)
		f = fdir(v[2]); r = f.cross(Vector3.UP)
		var from: Vector3 = p - f * v[3] - r * v[4]; from.y = 151.7
		var base: Vector3 = from + f * v[5] - r * v[6]; base.y = 150.0
		gate.global_transform = Transform3D(Basis(Vector3.UP, atan2(-f.x, -f.z) + v[7]), base)
		clock(v[8])
		gate.visible = true
		await look(v[0], from, from + f * 10 + Vector3.UP * v[10], v[9])
		gate.visible = false
		if v[0] != "ctitle2": await look(v[0].replace("ctitle", "harbour"), from, from + f * 10 + Vector3.UP * v[10], v[9])
	clock(8.0)
	# the title of A and B: Tam comes home
	hands.steer = Vector2.ZERO
	var cam := Vector3(112, 214, 189); var at := Vector3(-134, 188, 46); var g := (at - cam).normalized(); var gr := g.cross(Vector3.UP).normalized()
	for v: Array in [["title", 24.0, 5.5, 2.2, 14.0], ["title2", 19.0, 1.5, 3.0, 26.0]]:
		var q: Vector3 = cam + g * v[1] + gr * v[2] + Vector3.UP * v[3]
		Game.world.put(me, {"position": [q.x, q.y, q.z], "yaw": rad_to_deg(atan2(g.x, -g.z)) + v[4], "speed": 34.0})
		hands.steer = Vector2(-0.35, 0.1)
		await ticks(3)
		var c2 := Game.world.camera
		c2.set_process(false); c2.set_physics_process(false)
		me.set_physics_process(true)
		await look(v[0], cam, at, 45)
	await fight()
	await calm()
	await notice(p, f, r, me, hands)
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
	for w: Array in [["fight", [150, 240, 330], -25.0, [146, 249, 296], -40.0, 0.8], ["fight2", [40, 232, 1500], 0.0, [50, 243, 1466], 30.0, 0.7]]:
		mine.steer = Vector2.ZERO; his.steer = Vector2.ZERO
		Game.world.put(me, {"position": w[1], "yaw": w[2], "speed": 36.0})
		Game.world.put(him, {"position": w[3], "yaw": w[4], "speed": 35.0})
		var c := Game.world.camera
		c.set_process(true); c.set_physics_process(true); c.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
		await ticks(20)
		his.steer = Vector2(w[5], 0.2); mine.steer = Vector2(w[5] * 0.35, 0.0)
		await ticks(24)
		var v := c.get_viewport().get_visible_rect().size
		await snap(w[0]); print("SEE ", w[0], " him at ", c.unproject_position(him.global_position) / v, " away ", me.global_position.distance_to(him.global_position))
	Game.world.put(me, {"position": [260, 240, 480], "yaw": 0.0, "speed": 34.0})
	Game.world.put(him, {"position": [262, 243, 500], "yaw": 6.0, "speed": 34.0})
	his.steer = Vector2(0.4, 0.1); mine.steer = Vector2.ZERO
	await ticks(12)
	me.visible = false
	await look("mirror", him.global_position + Vector3(-1.5, -1.2, -9), him.global_position + Vector3(0, 0.3, 0), 50)
	him.visible = false
	await look("shrug", Vector3(-250, 300, 1560), Vector3(-90, 150, 1130), 50)
	await look("shrug2", Vector3(170, 290, 1640), Vector3(-60, 140, 1130), 48)
func calm() -> void: pass
func notice(p: Vector3, f: Vector3, r: Vector3, _me: Node3D, _hands: RefCounted) -> void:
	Game.start_flight("the_letter")
	Game.world.runner.set_physics_process(false)
	var me := Game.world.player
	var hands := Hands.new(); me.pilot = hands
	Game.world.put(me, {"position": [2, 153.5, -26], "yaw": 180, "pitch": -10.0, "speed": 21.0})
	await ticks(300)
	hands.spread = 0.0
	await ticks(60)
	Game.world.put(me, {"position": [2.0, 151.55, -0.5], "yaw": 130.0, "speed": 3.0}); hands.spread = 1.0
	await ticks(150)
	hands.spread = 0.0
	await ticks(45)
	f = Vector3.LEFT; r = f.cross(Vector3.UP); p = me.global_position
	clock(15.6)
	var from: Vector3 = p - f * 7.4 - r * 2.7; from.y = 151.75
	for which in ["charbour", "cchoose"]:
		var g := make_board(which); Game.world.add_child(g)
		var base: Vector3 = from + f * (4.7 if which == "charbour" else 4.3) - r * (1.15 if which == "charbour" else 0.35); base.y = 150.0
		g.global_transform = Transform3D(Basis(Vector3.UP, atan2(-f.x, -f.z) + (0.14 if which == "charbour" else 0.05)), base)
		await look(which, from, from + f * 10 + Vector3.UP * 0.35, 45)
		g.free()
func pic(g: Node3D, name_: String, w: float, h: float, x: float, y: float, z: float, tilt: float, kind := 0, deep := 0.012) -> void:
	var m := paint(kind, Color.WHITE, "c_%s.png" % name_); m.set_shader_parameter(&"glow", GLOW)
	var b := board(rect(w, h, name_.hash()), Vector2(w, h), deep, m, minf(0.006, deep / 2.0)); b.position = Vector3(x, y, z); b.rotation.z = tilt; g.add_child(b)
	if kind == 0:
		var pin := MeshInstance3D.new(); var ball := SphereMesh.new(); ball.radius = 0.022; ball.height = 0.044; pin.mesh = ball; pin.material_override = paint(9, Color("d9a552")); pin.position = Vector3(x, y + h / 2.0 - 0.05, z + 0.02); g.add_child(pin)
func make_board(which: String) -> Node3D:
	var g := Node3D.new()
	var dark := paint(4, Color("7f644b")); var mid := paint(4, Color("9c7a56"))
	var w := 4.2 if which == "charbour" else 5.3
	for x: float in [-w / 2, w / 2]:
		var post := board(rect(0.18, 3.5, 3), Vector2(0.18, 3.5), 0.18, dark, 0.03); post.position = Vector3(x, 1.75, 0); g.add_child(post)
	for i in 7:
		var pl := board(rect(w + 0.1, 0.355, 30 + i), Vector2(w, 0.355), 0.05, mid if i % 2 == 0 else paint(4, Color("a58360")), 0.012); pl.position = Vector3(0, 0.72 + i * 0.365, 0.06); g.add_child(pl)
	var roof := board(rect(w + 0.7, 0.75, 8), Vector2(w + 0.7, 0.75), 0.14, paint(7, Color("cdb06d")), 0.05); roof.position = Vector3(0, 3.42, 0.22); roof.rotation.x = -0.75; g.add_child(roof)
	if which == "charbour":
		pic(g, "note", 1.35, 1.5, -1.25, 2.15, 0.11, 0.02)
		pic(g, "flyon", 1.42, 0.394, -1.22, 1.16, 0.15, -0.015, 4, 0.05)
		pic(g, "book", 0.70, 0.90, 0.10, 2.38, 0.16, -0.03, 0, 0.09)
		pic(g, "map", 1.25, 0.875, 1.28, 2.40, 0.11, 0.025)
		pic(g, "n_practise", 1.35, 0.285, 1.20, 1.66, 0.13, 0.01, 4, 0.05)
		pic(g, "n_settings", 1.35, 0.285, 1.23, 1.31, 0.13, -0.012, 4, 0.05)
		pic(g, "n_title", 1.35, 0.285, 1.20, 0.96, 0.13, 0.008, 4, 0.05)
	else:
		pic(g, "n_choose", 1.75, 0.292, -1.65, 3.02, 0.14, 0.0, 4, 0.05)
		for i in 7:
			var row := i / 4; var col := i % 4
			var big := i == 2
			pic(g, "card%d" % i, 1.02 * (1.22 if big else 1.0), 0.85 * (1.22 if big else 1.0), -1.98 + col * 1.24 + row * 0.1, 2.34 - row * 1.0, 0.32 if big else 0.11, [0.02, -0.025, 0.0, 0.03, -0.02, 0.015, -0.01][i])
		pic(g, "flyon", 1.05, 0.292, 1.95, 1.62, 0.14, 0.01, 4, 0.05)
		pic(g, "n_back", 0.82, 0.278, 1.85, 1.20, 0.14, -0.01, 4, 0.05)
	return g
const GLOW := 0.30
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
func lit(n: String) -> ShaderMaterial:
	var m := paint(4, Color.WHITE, n); m.set_shader_parameter(&"glow", 0.30); return m
func make_gate() -> Node3D:
	var g := Node3D.new()
	var dark := paint(4, Color("7f644b")); var rope := paint(0, Color("c9a97a")); var iron := paint(9, Color("5a5148"))
	for x: float in [-2.45, 2.45]:
		var post := board(rect(0.24, 4.3, 3 + int(x)), Vector2(0.24, 4.3), 0.24, dark, 0.03); post.position = Vector3(x, 2.15, 0); g.add_child(post)
		var cap := board(rect(0.36, 0.09, 5), Vector2(0.36, 0.09), 0.36, dark, 0.02); cap.position = Vector3(x, 4.33, 0); g.add_child(cap)
		g.add_child(rod(Vector3(x, 0.05, -0.02), Vector3(x, 0.4, -0.02), 0.19, rope))
	var beam := board(rect(5.1, 1.1, 9), Vector2(5.1, 1.1), 0.14, lit("c_name.png"), 0.03); beam.position = Vector3(0, 3.55, 0.2); beam.rotation.z = 0.012; g.add_child(beam)
	var y := 2.55
	var rows := [["fly", 2.9, 0.70], ["practise", 2.15, 0.43], ["choose", 2.2, 0.43], ["settings", 1.75, 0.43], ["leave", 2.1, 0.43]]
	var i := 0
	for row: Array in rows:
		var w: float = row[1]; var h: float = row[2]
		var b := board(rect(w, h, 20 + i, 0.24 if i == 0 else 0.0), Vector2(w, h), 0.07, lit("c_%s.png" % row[0]), 0.016)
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
class Hands:
	extends RefCounted
	var spread := 1.0
	var steer := Vector2.ZERO
	var fire := false
	func think(_k: Node3D, _d: float) -> KiteInput:
		var i := KiteInput.new(); i.spread = spread; i.steer = steer; i.fire = fire; return i
