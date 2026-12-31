class_name InfectedBreakDoorState
extends InfectedState
## Smashes a closed survival door between it and its target (WP-010): faces the door and hits it every
## attack_cooldown (after the wind-up) with its swipe damage until the door is broken or opened, then
## chases again. Gives up (Search) if it loses the alert. Entered from Infected._on_path_blocked.

var door : SurvivalDoor
var _next := 0.0
var hits := 0


func enter(_previous: StringName, data: Dictionary) -> void:
	door = data.get("door") as SurvivalDoor
	var inf := infected()
	inf.stop()
	inf.velocity.x = 0.0
	inf.velocity.z = 0.0
	inf.current_speed = 0.0
	_next = settings().attack_windup
	hits = 0


func physics_update(delta: float) -> void:
	if !is_instance_valid(door) or door.is_broken or door.is_open:
		transition_to(&"Chase")
		return
	if perception().state != Perception.Alert.ALERTED:
		transition_to(&"Search")
		return
	var c := door.global_position + door.global_transform.basis.z * 0.5
	face(c, delta)
	_next -= delta
	if _next > 0.0:
		return
	_next = settings().attack_cooldown
	var inf := infected()
	if inf.humanoid:
		inf.humanoid.play_action(&"attack_1")
	var info := DamageInfo.new(settings().attack_damage, DamageInfo.Type.BLUNT, inf)
	door.damageable.apply_damage(info)
	hits += 1
