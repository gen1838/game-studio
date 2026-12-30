extends Control
func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("9cc4d8"))
	var all := []
	for i: int in 6:
		var s := UiStroke.make(["red_1", "red_1", "low_1", "red_1", "slip", "red_1"][i], ["red", "blue", "red", "red", "cream", "red"][i])
		s.show_behind_parent = false
		add_child(s); all.append(s)
		s.position = [Vector2(20, 90), Vector2(20, 250), Vector2(20, 400), Vector2(-34, 560), Vector2(650, 90), Vector2(1190, 600)][i]
		s.rotation = [0.0, 0.0, 0.0, -0.22, 0.0, PI + 0.4][i]
		s.box = Rect2(0, -75, 540, 150)
	for k: int in 40:
		for s in all: s.want(true, 1.0 / 60.0, 0.12)
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://red_test.png")
	for s in all: print(s.picture, " ", s.is_on(), " ", s.visible, " ", UiStroke.texture(s.picture).get_size(), " ", s._look.get_shader_parameter(&"shown"), " ", s._look.get_shader_parameter(&"gone"))
	get_tree().quit()
