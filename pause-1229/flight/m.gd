extends SceneTree
const T := 1.0/60
var air := Air.new()
func ask(x: float, y: float, sp := 0.0) -> KiteInput:
	var a := KiteInput.new(); a.steer = Vector2(x,y); a.spread = sp; return a
func _init() -> void:
	process_frame.connect(go, CONNECT_ONE_SHOT)
func go() -> void:
	for w: StringName in [&"", &"light", &"heavy"]:
		print("== ", w if w else &"none")
		var m := FlightModel.new(); m.weight = w
		for i in 60*90: m.step(ask(0,0), air, T)
		var level := m.speed
		print("level %.1f" % level)
		m = FlightModel.new(Vector3.ZERO,0,0,level); m.weight = w
		var y5 := 0.0
		for i in 60*60:
			m.step(ask(0,1), air, T)
			if i == 299: y5 = m.position.y
		print("up held from level: %.0f m in 5 s, then %.2f m/s up at %.1f m/s" % [y5, m.velocity.y, m.speed])
		for v: float in [level, 20.0, 30.0]:
			m = FlightModel.new(Vector3.ZERO,0,0,v); m.weight=w
			print("  radius at %.0f: %.1f m" % [v, v / m.turn_rate(v)])
		m = FlightModel.new(Vector3.ZERO,0,0,level); m.weight = w
		var s := 0.0
		while m.speed > 21.0 and s < 30.0: m.step(ask(0,0,1), air, T); s += T
		print("wings open, level to 21 m/s: %.1f s, %.0f m, height %.1f" % [s, m.position.length(), m.position.y])
		for hold: float in [0.0, 1.0]:
			for x: float in [0.1, 0.2, 0.25, 0.3, 0.4, 0.5, 0.6, 0.75, 1.0]:
				m = FlightModel.new(Vector3.ZERO,0,0,level); m.weight = w
				var stick := Vector2(x, hold).limit_length(1.0) if false else Vector2(x, hold)
				var top := 0.0; var sinks := -1.0; var under := -1.0
				for i in 60*120:
					m.step(ask(stick.x, stick.y), air, T)
					if m.position.y > top: top = m.position.y; sinks = i*T
					if under < 0 and m.position.y < -0.5: under = i*T
				print("  up %.0f turn %.2f: end %.1f m/s, %+.2f m/s up, top %.0f m at %.0f s, below start at %.0f s, radius %.0f, height after 120 s %.0f stalled %s" % [hold, x, m.speed, m.velocity.y, top, sinks, under, m.speed/absf(m.yaw_rate)*cos(m.pitch), m.position.y, m.stalled])
		for to: float in [0.75, 0.5, 0.35, 0.25, 0.0]:
			m = FlightModel.new(Vector3.ZERO,0,0,30.0); m.weight = w
			for i in 60*45: m.step(ask(1,1), air, T)
			var from := m.position.y; var lost := 0.0; var up := -1.0
			for i in 60*40:
				m.step(ask(to,1), air, T); lost = minf(lost, m.position.y-from)
				if up < 0 and m.velocity.y > 0.0: up = i*T
			print("  after 45 s of full turn with up, ease to %.2f: rises after %.1f s, %.1f m lost, at 40 s %+.1f m, %+.2f m/s" % [to, up, -lost, m.position.y-from, m.velocity.y])
	quit()
