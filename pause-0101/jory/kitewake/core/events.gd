extends Node
## Autoload `Events`. Signals only, no state. Named for what has happened, each with the values it needs.
## Sound, looks and display listen; they never change the game. The test driver logs every signal here.
## `kite` is always the Kite scene's root node; its `name` is its id ("player", "rival").

# Game
signal phase_changed(from: StringName, to: StringName)
signal flight_started(flight: String, seed_value: int)
signal flight_ended(flight: String, won: bool)
signal game_saved()
signal save_failed(reason: String)

# Flying
signal kite_added(kite: Node3D)
signal kite_removed(kite: Node3D)
signal kite_stalled(kite: Node3D)
signal kite_recovered(kite: Node3D)
signal cloud_entered(kite: Node3D)
signal cloud_left(kite: Node3D)
signal landed(kite: Node3D, speed: float)
signal took_off(kite: Node3D)

# Fighting
signal kite_slipped(kite: Node3D, direction: Vector2)
signal bolt_fired(kite: Node3D, position: Vector3, velocity: Vector3)
signal bolt_hit(kite: Node3D, by: Node3D, damage: float, position: Vector3)
signal shots_empty(kite: Node3D)
signal attack_warned(kite: Node3D, target: Node3D)
## The danger is over: `kite` is the attacker. Once for each attack_warned, however the attack ends, and
## before attack_dodged or kite_opened. Show the warning until then and count no seconds of your own.
signal attack_ended(kite: Node3D)
signal attack_dodged(kite: Node3D, by: Node3D)
signal kite_opened(kite: Node3D, seconds: float)
signal kite_closed(kite: Node3D)
signal hull_changed(kite: Node3D, hull: float)
signal kite_fell(kite: Node3D, reason: String)

# Bell and line
signal bell_rung(kite: Node3D, position: Vector3)
signal bell_answered(kite: Node3D, position: Vector3, false_bell: bool)
signal line_thrown(kite: Node3D)
signal line_caught(kite: Node3D, what: String)

# Flights
signal goal_changed(text_key: String)
signal gate_passed(kite: Node3D, index: int)
signal line_spoken(speaker: String, text: String)
