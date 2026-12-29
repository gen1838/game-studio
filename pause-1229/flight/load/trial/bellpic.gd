extends Node3D
## Quick pictures: what the player sees of Barnaby and the bell. The bell is a plain stand-in of its true size.
func paint(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = 0.6
	return m
func rope(a: Vector3, b: Vector3) -> void:
	var n := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.06; c.bottom_radius = 0.06; c.height = a.distance_to(b)
	n.mesh = c; n.material_override = paint(Color(0.3, 0.2, 0.12)); hold.add_child(n)
	n.position = (a + b) / 2; n.basis = Basis(Quaternion(Vector3.UP, (b - a).normalized()))
var hold: Node3D
func _ready() -> void:
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-45, 40, 0); add_child(sun)
	var cam := Camera3D.new(); add_child(cam); cam.make_current()
	# name, side, ahead, bell below, camera back, aside, up, view down in degrees
	for v: Array in [["a-now-side25", 25.0, 0.0, 12.0, 7.5, 0.0, 1.7, 0.0], ["b-now-side14", 14.0, 0.0, 12.0, 7.5, 0.0, 1.7, 0.0],
			["c-back-side14", 14.0, 0.0, 7.0, 16.0, 0.0, 3.0, 8.0], ["d-back-aside-side14", 14.0, 0.0, 7.0, 14.0, 4.0, 4.0, 12.0], ["e-aside-side12-ahead", 12.0, 3.0, 6.0, 12.0, 3.5, 3.5, 12.0]]:
		if hold: hold.queue_free()
		hold = Node3D.new(); add_child(hold)
		var other := Vector3(v[1], 0, -v[2])
		for who: Array in [["tam", Vector3.ZERO], ["barnaby", other]]:
			var k := KiteModel.new(); hold.add_child(k); k.setup(who[0]); k.position = who[1]
			for i in 60: k.pose(27.0, 0.0, 1.0, false, 0.0, 1.0 / 60)
		var top: Vector3 = other / 2 + Vector3.DOWN * v[3]
		rope(Vector3(0, -0.4, 0), top); rope(other + Vector3(0, -0.4, 0), top)
		var b := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 1.5; c.bottom_radius = 2.7; c.height = 5.0
		b.mesh = c; b.material_override = paint(Color(0.75, 0.52, 0.2)); b.position = top + Vector3.DOWN * 2.6; hold.add_child(b)
		cam.fov = 61.0; cam.position = Vector3(v[5], v[6], v[4]); cam.rotation_degrees = Vector3(-v[7], 0, 0)
		for i in 5: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/claude-0/s/599889995537/scratchpad/flight/load/pic-%s.png" % v[0])
		print("PIC ", v[0], " stand-in barnaby: ", (hold.get_child(1) as KiteModel).stand_in)
	get_tree().quit()
