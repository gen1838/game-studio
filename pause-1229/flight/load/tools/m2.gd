extends Node
const T := 1.0/60
var air := Air.new()
func ask(v: Vector2) -> KiteInput:
	var a := KiteInput.new(); a.steer = v; return a
func fly(w: StringName, v: Vector2, secs: float, speed: float, paying: bool) -> FlightModel:
	var m := FlightModel.new(Vector3(0,235,0),0,0,speed); m.weight = w
	for i in int(secs*60): m.step(ask(v), air, T)
	return m
func _ready() -> void:
	for w: StringName in [&"", &"light", &"heavy"]:
		var start: float = {&"": 34.0, &"light": 30.8, &"heavy": 27.1}[w]
		var row := "%-6s climb by turn with up held:" % w
		for x: float in [0.0, 0.25, 0.5, 0.6, 0.71, 0.75, 1.0]:
			var m := fly(w, Vector2(x,1), 90, start, true)
			row += "  %.2f: %+.2f (r %.0f)" % [x, m.velocity.y, m.speed/maxf(absf(m.yaw_rate),0.001)*cos(m.pitch)]
		print(row)
		var d := fly(w, Vector2(0.7071,0.7071), 90, start, true)
		print("   keys, up and side together: %+.2f m/s at %.1f" % [d.velocity.y, d.speed])
		var lo := 0.0; var hi := 1.0
		for k in 20:
			var mid := (lo+hi)/2
			if fly(w, Vector2(mid,1), 90, start, true).velocity.y > 0: lo = mid
			else: hi = mid
		print("   most turn that still climbs: %.2f" % lo)
		for x: float in [0.7071, 1.0]:
			var m := FlightModel.new(Vector3(0,235,0),0,0,start); m.weight=w
			var top := 235.0; var at := 0.0; var below := -1.0; var cloud := -1.0
			for i in 60*400:
				m.step(ask(Vector2(x,1.0 if x==1.0 else 0.7071)), air, T)
				if m.position.y > top: top = m.position.y; at = i*T
				if below < 0 and m.position.y < 235: below = i*T
				if m.position.y < 80: cloud = i*T; break
			print("   turn %.2f held with up: highest +%.0f m after %.1f s, below the start after %.0f s, 155 m down after %.0f s" % [x, top-235, at, below, cloud])
		for to: float in [0.5, 0.25, 0.0]:
			var m := FlightModel.new(Vector3.ZERO,0,0,start); m.weight = w
			for i in 60*45: m.step(ask(Vector2(1,1)), air, T)
			var from := m.position.y; var lost := 0.0; var up := -1.0
			for i in 60*20:
				m.step(ask(Vector2(to,1)), air, T); lost = minf(lost, m.position.y-from)
				if up < 0 and m.velocity.y > 0.0: up = i*T
			print("   out of a long full turn, eased to %.2f: rises after %.1f s, %.1f m lost, %+.1f m after 20 s" % [to, up, -lost, m.position.y-from])
	get_tree().quit()
