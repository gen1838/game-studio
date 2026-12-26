extends Node3D
# Takes one concept picture. Usage after "--": shot=doorstep [rebuild] [grey]
var arg := {"shot": "doorstep"}
var cam := Camera3D.new()
var sky: KwSky

func look(from: Vector3, to: Vector3, fov: float, roll := 0.0) -> void:
	cam.position = from; cam.look_at(to); cam.fov = fov; cam.rotate_object_local(Vector3.FORWARD, roll); sky.follow(from)
func island(n: String, at: Vector3, yaw := 0.0, o := {}) -> KwIsland:
	if arg.has("rebuild"): o["rebuild"] = true
	var t := Time.get_ticks_msec(); var i := KwIsland.make(n, o); i.position = at; i.rotation.y = yaw; add_child(i); print("%s ready in %d ms" % [n, Time.get_ticks_msec() - t]); return i
func put(q: Kit, x := Transform3D.IDENTITY) -> void:
	for p in [[q.s, "paint"], [q.c, "cloth"]]:
		if p[0].v.size(): var i := MeshInstance3D.new(); i.mesh = p[0].mesh(); i.material_override = KwIsland.mat(p[1]); i.transform = x; add_child(i)
func cloud(sd: int, w: float, hh: float, at: Vector3, yaw := 0.0, sc := Vector3.ONE, lumps := 13) -> void: KwCloud.put(self, sd, w, hh, at, yaw, sc, lumps)
func glow(p: Vector3, s: float, k: Color, pw := 1.0) -> void:
	var i := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE; i.mesh = q; var m := ShaderMaterial.new(); m.shader = load("res://glow.gdshader"); m.set_shader_parameter("tint", k); m.set_shader_parameter("power", pw)
	i.material_override = m; i.transform = Transform3D(Basis.from_scale(Vector3.ONE * s), p); add_child(i)

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var p := a.split("="); arg[p[0]] = p[1] if p.size() > 1 else "1"
	cam.near = 0.3; cam.far = 14000; add_child(cam); cam.current = true
	sky = KwSky.new(); add_child(sky)
	if arg.has("grey"): sky.env.adjustment_saturation = 0.0
	if arg.has("pieces"): KwPieces.load_list(arg.pieces)
	Shots.new().call(arg.shot, self)
	for i in 3: await RenderingServer.frame_post_draw
	var vp := get_viewport().get_viewport_rid(); var RS := RenderingServer; var info := []
	for t in [RS.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RS.VIEWPORT_RENDER_INFO_TYPE_SHADOW]:
		info.append([RS.viewport_get_render_info(vp, t, RS.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME), RS.viewport_get_render_info(vp, t, RS.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)])
	print("COUNT %s: picture %d draws %d triangles; shadows %d draws %d triangles" % [arg.shot, info[0][0], info[0][1], info[1][0], info[1][1]])
	get_viewport().get_texture().get_image().save_png("user://%s.png" % arg.shot); get_tree().quit()
