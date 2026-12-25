class_name Shots
# One function for each picture: hour, cloud height, camera, islands, kites, clouds.
const CREAM := Color(0.97, 0.9, 0.74)
const RED := Color(0.86, 0.27, 0.16)
func pose(p: Vector3, dir: Vector3, bank: float) -> Transform3D:
	return Transform3D(Basis.looking_at(dir.normalized(), Vector3.UP) * Basis(Vector3.BACK, bank), p)

func doorstep(m: Node3D) -> void:
	m.sky.set_hour(7.5); m.sky.set_cloud(-120.0)
	m.look(Vector3(58, 30, 206), Vector3(-14, 14, 0), 48.0)
	m.island("doorstep", Vector3.ZERO)
	var q := Kit.new(); q.kite(pose(Vector3(35.5, 21.0, 180), Vector3(0.22, -0.06, -1), -0.42), CREAM, RED, true); m.put(q)
	m.cloud(1, 240, 70, Vector3(-300, -90, -260), 0.4); m.cloud(2, 300, 80, Vector3(260, -100, -380), -0.3)
	m.cloud(1, 240, 70, Vector3(-760, -70, -1100), 0.1, Vector3.ONE * 2.2); m.cloud(2, 300, 80, Vector3(520, -80, -1500), 0.2, Vector3.ONE * 2.4)

# What the player sees most: Tam's kite from behind, the next islands ahead.
func flight(m: Node3D) -> void:
	m.sky.set_hour(9.5); m.sky.set_cloud(-120.0)
	var tam := Vector3(0, 80, 0)
	m.look(tam + Vector3(-1.5, 5.4, 14.0), tam + Vector3(4.5, -3.0, -40), 62.0, 0.04)
	var q := Kit.new(); q.kite(pose(tam + Vector3(-2.4, -0.4, 0), Vector3(0.1, -0.06, -1), -0.3), CREAM, RED, true)
	var foe := pose(Vector3(-13, 100, -88), Vector3(0.8, -0.4, 0.55), -0.4); q.kite(foe, Color(0.36, 0.33, 0.38), Color(0.24, 0.22, 0.28), false, Color(0.95, 0.1, 0.08), Color(0.2, 0.18, 0.2))
	m.put(q)
	m.add_child(KwAir.warm(Vector3(-105, -60, -330), 36.0)); m.add_child(KwAir.sink(Vector3(262, 50, -320), Vector3(70, 150, 90)))
	# The route: near and high on the right, then rocks step down to the low town on the left, then the far needle.
	m.island("doorstep", Vector3(196, 14, -330), -0.6)
	m.island("waymark", Vector3(62, 26, -480), 0.4); m.island("waymark", Vector3(-70, -4, -640), 1.4); 
	m.island("halfloaf", Vector3(-430, -72, -880), 0.42)
	m.island("long_breath", Vector3(70, 40, -1900), 0.2)
	m.island("shrug", Vector3(980, -40, -2300), -0.3, {"detail": 2})
	m.cloud(5, 90, 26, Vector3(-100, 190, -335), 0.3)
	m.cloud(1, 240, 70, Vector3(-60, -120, -900), 0.4); m.cloud(2, 300, 80, Vector3(560, -90, -1000), -0.3)
	m.cloud(1, 240, 70, Vector3(-900, -70, -1900), 0.1, Vector3.ONE * 2.2); m.cloud(2, 300, 80, Vector3(560, -80, -2700), 0.2, Vector3.ONE * 2.6)

# A closed lane, late in the day: two horns, an empty bell frame, one lit window.
func mind_the_goat(m: Node3D) -> void:
	m.sky.set_hour(17.3); m.sky.set_cloud(-120.0)
	m.look(Vector3(-64, -8, 196), Vector3(9, 26, 0), 50.0)
	m.island("mind_the_goat", Vector3.ZERO, 0.0, {"state": "closed"})
	var q := Kit.new(); q.kite(pose(Vector3(43, 4, 140), Vector3(-0.45, 0.08, -1), 0.42), Color(0.93, 0.94, 0.96), Color(0.42, 0.52, 0.68)); m.put(q)
	m.cloud(1, 240, 70, Vector3(-330, -90, -420), 0.4); m.cloud(2, 300, 80, Vector3(330, -80, -520), -0.3)
	m.cloud(2, 300, 80, Vector3(-700, -80, -1500), 0.2, Vector3.ONE * 2.4); m.cloud(1, 240, 70, Vector3(620, -60, -1400), 0.1, Vector3.ONE * 2.2)

# Inside cloud at dusk: one lit frame is the only direction there is.
func bell_in_cloud(m: Node3D) -> void:
	m.sky.set_hour(19.2, 100.0); m.sky.set_cloud(-30.0); m.sky.set_murk(1.0)
	m.look(Vector3(-6, 14, 60), Vector3(5, 13, 0), 52.0, -0.03)
	m.island("waymark", Vector3(14, 0, -6), 0.35)
	var q := Kit.new(); q.kite(pose(Vector3(-8.5, 9.6, 41), Vector3(0.42, 0.1, -1), -0.25), CREAM, RED, true); m.put(q)
	var l := Vector3(16.5, 17.5, -6); m.glow(l + Vector3(0, 0, -7), 74.0, Color(1.0, 0.5, 0.2), 0.42); m.glow(l + Vector3(0, 0, -6), 20.0, Color(1.0, 0.68, 0.36), 0.8); m.glow(l + Vector3(0, 0, 1), 5.0, Color(1.0, 0.8, 0.5), 0.9)
	m.glow(Vector3(-46, 27, -110), 36.0, Color(1.0, 0.45, 0.2), 0.3); m.glow(Vector3(-46, 27, -109), 6.0, Color(1.0, 0.7, 0.4), 0.5) # the next bell, much fainter
	var o := OmniLight3D.new(); o.position = l + Vector3(-1, 1, 4); o.light_color = Color(1.0, 0.6, 0.28); o.omni_range = 60.0; o.light_energy = 5.0; o.omni_attenuation = 1.0; m.add_child(o)
	m.cloud(1, 240, 70, Vector3(-60, -30, -90), 0.4, Vector3.ONE * 0.6); m.cloud(2, 300, 80, Vector3(80, -34, -60), 1.0, Vector3.ONE * 0.5); m.cloud(1, 240, 70, Vector3(-46, -26, 14), 2.0, Vector3.ONE * 0.25)

# The same place with the sight the design asks for.
func bell_25(m: Node3D) -> void: bell_in_cloud(m); m.sky.set_murk(1.0, 25.0, 24.0)

# The big harbour, just before midday.
func halfloaf(m: Node3D) -> void:
	m.sky.set_hour(10.5, 34.0); m.sky.set_cloud(-120.0)
	m.look(Vector3(-92, 58, 318), Vector3(6, 22, 0), 52.0)
	m.island("halfloaf", Vector3.ZERO)
	var q := Kit.new(); q.kite(pose(Vector3(-66, 45, 258), Vector3(0.5, -0.1, -1), -0.3), CREAM, RED, true); q.kite(pose(Vector3(118, 30, 170), Vector3(-1, -0.1, -0.3), 0.3), Color(0.4, 0.6, 0.45), CREAM); q.kite(pose(Vector3(60, 66, 130), Vector3(1, 0.05, 0.3), 0.2), Color(0.93, 0.7, 0.3), Color(0.5, 0.3, 0.4)); m.put(q)
	m.cloud(1, 240, 70, Vector3(-430, -80, -400), 0.4); m.cloud(2, 300, 80, Vector3(420, -80, -380), -0.3)

# All seven in one row. With "black" as well: is every outline different?
func _row(m: Node3D, names: Array, y: float) -> void:
	var x := 0.0; var at := {"doorstep": [0, 0, 190], "shrug": [0, 0, 270], "sunday": [0, 0, 280], "ladle": [0, 0, 280], "halfloaf": [0, 0, 350], "long_breath": [0, 0, 150], "mind_the_goat": [0, 0, 240]}
	var total := 0.0
	for n: String in names: total += at[n][2]
	x = -total / 2.0
	for n: String in names:
		var i: KwIsland = m.island(n, Vector3(x + at[n][2] / 2.0, y, 0), 0.0, {"state": "closed" if n == "sunday" else "alive"}); x += at[n][2]
		if m.arg.has("black"):
			var b := StandardMaterial3D.new(); b.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; b.albedo_color = Color(0.03, 0.05, 0.12)
			for c in i.get_children(): if c is MeshInstance3D: c.material_override = b
func seven(m: Node3D) -> void:
	m.sky.set_hour(8.0, 14.0); m.sky.set_cloud(-390.0)
	m.look(Vector3(0, 90, 3000), Vector3(0, 40, 0), 21.0)
	RenderingServer.global_shader_parameter_set("haze_k", Vector4(2900, 0.0002, 70, 0.5))
	_row(m, ["doorstep", "shrug", "sunday", "ladle"], 200.0); _row(m, ["halfloaf", "long_breath", "mind_the_goat"], -170.0)

# Checks the importer: writes one house as glTF, points house_small and house_tall at the file, builds the island with it.
func import_test(m: Node3D) -> void:
	var k := Kit.new(); k.r.seed = 5; k.house(Transform3D.IDENTITY, 7.0, 6.6, 6.0, Kit.LIME, Color(0.55, 0.2, 0.55), Color(0.1, 0.5, 0.3)); k.beam(Vector3(0, 0, 3), Vector3(0, 1, 9), 0.5, Color.RED) # red pole marks the front
	var i := MeshInstance3D.new(); i.mesh = k.s.mesh(); var s := StandardMaterial3D.new(); s.vertex_color_use_as_albedo = true; i.mesh.surface_set_material(0, s)
	var root := Node3D.new(); root.add_child(i); i.owner = root; i.position.y = 1.0
	var d := GLTFDocument.new(); var st := GLTFState.new(); d.append_from_scene(root, st); print("write glb: ", d.write_to_filesystem(st, "user://test_house.glb"))
	KwPieces.load_list(); for n: String in ["house_small", "house_tall"]: KwPieces.list[n].file = "user://test_house.glb"
	m.sky.set_hour(7.5); m.sky.set_cloud(-120.0); m.look(Vector3(40, 20, 120), Vector3(0, 22, 0), 48.0)
	var isle: KwIsland = m.island("doorstep", Vector3.ZERO, 0.0, {"body": true})
	for c in isle.get_children(): print(c.name, " ", c.get_class(), " ", c.multimesh.instance_count if c is MultiMeshInstance3D else c.get_child_count())

# Sky, rock and plants alone, no buildings: the same place at five hours and in two sorts of weather.
func _place(m: Node3D) -> void:
	m.sky.set_cloud(-95.0); m.look(Vector3(-120, 34, 560), Vector3(20, 62, 0), 46.0)
	m.island("long_breath", Vector3(110, 0, 0), 0.3, {"bare": true}); m.island("shrug", Vector3(-190, 6, -120), 0.45, {"bare": true}); m.island("ladle", Vector3(470, 30, -420), 0.15, {"bare": true})
	KwCloud.bank(m, 3, Vector3(-60, -70, -1100), Vector3(1100, 240, 500)); m.cloud(1, 240, 70, Vector3(-60, -92, -60), 0.4); m.cloud(2, 300, 80, Vector3(300, -96, -230), -0.3)
func h06(m: Node3D) -> void: m.sky.set_hour(6.2); _place(m)
func h08(m: Node3D) -> void: m.sky.set_hour(8.0); _place(m)
func h13(m: Node3D) -> void: m.sky.set_hour(13.0); _place(m)
func h17(m: Node3D) -> void: m.sky.set_hour(17.6); _place(m)
func h20(m: Node3D) -> void: m.sky.set_hour(19.3); _place(m)
func snow(m: Node3D) -> void: m.sky.set_hour(9.0); m.sky.set_weather(0.75, "snow"); m.sky.set_time(3.0); _place(m)
func rain(m: Node3D) -> void: m.sky.set_hour(16.0); m.sky.set_weather(1.0, "rain"); m.sky.set_time(3.0); _place(m)
