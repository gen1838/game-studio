extends Node
## Quick trial, not for the game: two heavy kites under one bell.
const T := 1.0 / 60
const Pilots := preload("res://tests/flight_pilots.gd")

class Body extends Node3D:
	var model: FlightModel

## Legs of the way: heading change in degrees at a time, wanted height at a time.
const TURNS := [[15.0, 35.0], [40.0, -50.0], [70.0, 60.0], [100.0, -45.0]]
const CLIMBS := [[25.0, 15.0], [55.0, 0.0], [85.0, 20.0]]
## Gusts that throw one kite: at, who (0 player, 1 Barnaby), m/s up for 1.5 s.
const GUSTS := [[33.0, 0, 5.0], [62.0, 1, -5.0], [92.0, 0, -5.0]]
var tall := 4.0
var clear := 0.0
const LONG := 125.0

class Way:
	static func yaw(t: float) -> float:
		var y := 0.0
		for e: Array in TURNS:
			if t >= e[0]: y += deg_to_rad(e[1])
		return y
	static func high(t: float) -> float:
		var h := 0.0
		for e: Array in CLIMBS:
			if t >= e[0]: h = e[1]
		return h

class Hands extends Pilots.Beginner:
	var other: FlightModel
	var looks := true
	var side := 25.0
	var clock := 0.0
	func plan(m: FlightModel) -> Vector3:
		var turn := -angle_difference(m.yaw, Way.yaw(clock)) / deg_to_rad(40.0)
		var h := Way.high(clock) - m.position.y
		var spread := 0.0
		if looks:
			h = h * 0.3 + (other.position.y - m.position.y) * 0.7
			var ahead := -(other.position - m.position).dot(m.heading())
			if ahead > 4.0: spread = 1.0
			elif ahead < -4.0: h -= 5.0
		return Vector3(clampf(turn, -0.6, 0.6), clampf(h * 1.2, -12.0, 7.0), spread)

func barnaby(b: FlightModel, p: FlightModel, side: float, share: float) -> KiteInput:
	var ask := KiteInput.new()
	var right := Vector3(cos(p.yaw), 0, -sin(p.yaw))
	var fwd := Vector3(-sin(p.yaw), 0, -cos(p.yaw))
	var off := p.position + right * side - b.position
	var along := off.dot(fwd)
	var gone := b.position - p.position
	var room := Vector2(gone.x, gone.z).length()
	if clear > 0.0 and room < clear:
		off += Vector3(gone.x, 0, gone.z).normalized() * (clear - room) * 4.0 + Vector3.UP * (3.0 if gone.y >= 0 else -3.0)
	# Steers beside you, turns as you turn.
	var want := p.yaw - clampf(off.dot(right) * 0.03 * share, -0.35, 0.35)
	ask.steer.x = clampf(-angle_difference(b.yaw, want) * 2.5, -1, 1)
	var nose := deg_to_rad(clampf((off.y * 1.5 + (p.velocity.y - b.velocity.y) * 1.0) * share, -14, 8))
	if along > 4.0: nose -= deg_to_rad(4.0 * share)
	ask.steer.y = clampf((nose - b.pitch) * 5.0, -1, 1)
	ask.spread = clampf((-along - 2.0) / 6.0, 0, 1) * share
	return ask

func one(kind: String, hands: StringName, looks: bool, side: float, slack: float, seed_value: int) -> Dictionary:
	var p := FlightModel.new(Vector3.ZERO, 0, 0, 27.0); p.weight = &"heavy"
	var b := FlightModel.new(Vector3(side, 0, 0), 0, 0, 27.0); b.weight = &"heavy"
	var h := Hands.new(hands, seed_value); h.other = b; h.looks = looks; h.side = side
	var body := Body.new(); body.model = p
	var line := kind != "A"
	var out := 0.0; var strain := 0.0; var longest := 0.0; var fails := 0; var first := -1.0
	var why := {"high": 0.0, "along": 0.0, "apart": 0.0}; var near := INF
	var seen := {7.5: 0.0, 12.0: 0.0, 16.0: 0.0}
	var ap := Air.new(); var ab := Air.new()
	for i in int(LONG * 60):
		var t := i * T; h.clock = t
		ap.lift = 0; ab.lift = 0
		for g: Array in GUSTS:
			if t >= g[0] and t < g[0] + 1.5: (ap if g[1] == 0 else ab).lift += g[2]
		var off := b.position - p.position
		if line:
			# The sling is one rope over the bell's ring: it pulls the one behind on and holds the one in front.
			var pull := clampf(off.dot(p.heading()) * 0.12, -1.5, 1.5)
			p.speed += pull * T; b.speed -= pull * T
			var up := clampf(off.y * 0.2, -1.5, 1.5)
			ap.lift += up; ab.lift -= up
		var ask := h.think(body, T)
		p.step(ask, ap, T)
		b.step(barnaby(b, p, side, 1.0 if line else 0.5), ab, T)
		off = b.position - p.position
		var fwd := Vector3(-sin(p.yaw), 0, -cos(p.yaw)); var right := Vector3(cos(p.yaw), 0, -sin(p.yaw))
		var flat := Vector2(off.x, off.z).length()
		near = minf(near, off.length())
		var bad := false
		if absf(off.y) > (tall if kind == "D" else slack): why.high += T; bad = true
		if kind != "C" and kind != "D":
			if absf(off.dot(fwd)) > slack: why.along += T; bad = true
		if flat > side + slack or (kind != "C" and kind != "D" and flat < side - slack): why.apart += T; bad = true
		out += T if bad else 0.0
		strain = strain + T if bad else maxf(strain - 2 * T, 0)
		longest = maxf(longest, strain)
		if strain > 4.0:
			fails += 1; strain = 0
			if first < 0: first = t
			b.position = p.position + right * side; b.yaw = p.yaw; b.pitch = p.pitch; b.speed = p.speed
		for d: float in seen:
			var deep := off.dot(fwd) + d
			if deep > 0 and absf(off.dot(right)) / deep < tan(deg_to_rad(31.0)) * 16 / 9: seen[d] += T
	h.done(); body.free()
	return {"out": out / LONG, "longest": longest, "fails": fails, "first": first, "why": why, "near": near, "seen": seen}

func _ready() -> void:
	for set_up: Array in [["D", 14.0, 8.0, 4.0, 0.0], ["D", 14.0, 8.0, 3.0, 9.0], ["D", 14.0, 6.0, 4.0, 9.0], ["D", 16.0, 5.0, 3.0, 10.0]]:
		tall = set_up[3]; clear = set_up[4]
		for looks: bool in [false, true]:
			for hands: StringName in [&"keys", &"mouse", &"stick"]:
				var out := 0.0; var fell := 0; var fails := 0; var worst := 0.0; var near := INF
				var why := {"high": 0.0, "along": 0.0, "apart": 0.0}; var seen := {7.5: 0.0, 12.0: 0.0, 16.0: 0.0}
				for s in 6:
					var r := one(set_up[0], hands, looks, set_up[1], set_up[2], 100 + s)
					out += r.out/6.0; fails += r.fails; fell += 1 if r.fails > 0 else 0; worst = maxf(worst, r.longest); near = minf(near, r.near)
					for k: String in why: why[k] += r.why[k] / LONG/6.0
					for d: float in seen: seen[d] += r.seen[d] / LONG/6.0
				print("tall %.0f clear %2.0f %s side %2.0f slack %.0f %-9s %-5s outside %3.0f%% (height %2.0f along %2.0f apart %2.0f), bell lost in %d of 6 flights, %3d times, nearest %4.1f m, in picture at 7.5/12/16 m: %3.0f/%3.0f/%3.0f%%" % [tall, clear, set_up[0], set_up[1], set_up[2], "looks" if looks else "unaware", hands, out * 100, why.high * 100, why.along * 100, why.apart * 100, fell, fails, near, seen[7.5] * 100, seen[12.0] * 100, seen[16.0] * 100])
	get_tree().quit()
