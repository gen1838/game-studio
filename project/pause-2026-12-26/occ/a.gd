extends SceneTree
func _initialize() -> void:
	print("classes ", ClassDB.class_exists("OccluderInstance3D"), " ", ClassDB.class_exists("ArrayOccluder3D"), " ", ClassDB.class_exists("RaycastOcclusionCull"), " ", ClassDB.class_exists("StaticRaycaster"))
	var c := Camera3D.new(); root.add_child(c)
	var m := MeshInstance3D.new(); m.mesh = BoxMesh.new(); m.position.z = -20; root.add_child(m)
	var o := OccluderInstance3D.new(); var q := QuadOccluder3D.new(); q.size = Vector2(10, 10); o.occluder = q; o.position.z = -8; root.add_child(o)
	for on in [false, true]:
		root.use_occlusion_culling = on
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		print(on, " draws ", root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
	quit()
