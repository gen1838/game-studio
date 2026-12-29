extends Node
func _ready() -> void:
	var r := RandomNumberGenerator.new(); r.seed = 5; var worst := 0; var ticks := 0
	var Old: GDScript = load("res://old_model.gd"); var air := Air.new()
	for go in 60:
		var at := Vector3(r.randf(), 300, 4); var y := r.randf()*6; var p := r.randf_range(-1,1); var v := r.randf_range(10,70)
		var a: Object = Old.new(at,y,p,v); var b := FlightModel.new(at,y,p,v); var q := KiteInput.new()
		for i in 60*60:
			if i % 25 == 0: q.steer = Vector2(r.randf_range(-1,1), r.randf_range(-1,1)); q.spread = 1.0 if r.randf() < 0.2 else 0.0; air.lift = r.randf_range(-3,5)
			q.slip = Vector2.from_angle(r.randf()*6) if i % 97 == 0 else Vector2.ZERO
			a.step(q, air, 1.0/60); b.step(q, air, 1.0/60); ticks += 1
			if a.position != b.position or a.speed != b.speed or a.basis != b.basis or a.happened != b.happened: worst += 1
	print("SAME: %d of %d ticks differ from the old model" % [worst, ticks]); get_tree().quit()
