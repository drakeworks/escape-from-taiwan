extends "res://tools/qa/test_case.gd"
## WP-008 (D-183): vaulting and climbing (EFTVault), on an obstacle course built above Taipei.
## - A 0.9 m wall, 0.3 m thick: the jump key vaults it; the player lands on the far side, on the floor, standing
##   clear of everything.
## - A 1.0 m crate 2 m deep: too deep to vault, the player climbs onto it. A 1.5 m ledge: climbs onto it.
## - Nothing for a 0.3 m kerb (an ordinary jump), a 2.2 m wall, a 1.5 m wall 0.1 m thick (no room on top: never
##   ends inside it or through it), a 1.0 m wall with another wall right behind it (no room to land, no room on top),
##   a ledge under a low roof (no headroom), or stairs (another step just behind the top).
## - Not while crouched, carrying or short of stamina.
## - The move: scripted, about half a second for a vault, the camera dipping and rolling and coming back level; the
##   player's own physics is off meanwhile and back on after; a jump press does it through the input action.
## - Something moving into the way stops it: the player goes back to where it started.

const BASE := Vector3(-300.0, 300.0, -300.0)

var p : EFTPlayer
var v : EFTVault
var course : Node3D
var lane := 0


func _box(at: Vector3, size: Vector3) -> StaticBody3D:
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	b.add_child(cs)
	course.add_child(b)
	b.global_position = at
	return b


## A new lane of the course, x offset; returns the lane's origin (the floor's surface).
func _lane() -> Vector3:
	lane += 1
	return BASE + Vector3(lane * 8.0, 0, 0)


## Stands the player at [param o] + (0, 0, 1), facing -z (towards the obstacle at z 0), on the floor.
func _stand(o: Vector3) -> void:
	place_player(p, o + Vector3(0, 0.82, 1.0), o + Vector3(0, 0.82, -5.0))
	p.velocity = Vector3.ZERO
	await physics_frames(4)


func physics_frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


## Clear of everything (the player's own box, a touch smaller).
func _clear() -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(0.66, 1.56, 0.66)
	q.shape = b
	q.transform = Transform3D(Basis(), p.global_position)
	q.collision_mask = p.collision_mask
	q.exclude = [p.get_rid()]
	return p.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func _try(o: Vector3) -> Array:
	await _stand(o)
	var start := p.global_position
	var k := v.try_vault()
	if k != &"":
		await wait_until(func(): return !v.active, 3.0)
		await physics_frames(3)
	return [k, start, p.global_position, v.last_reason]


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.start_new_game("res://game/world/regions/taipei/taipei_region.tscn")
	var region := await wait_for_scene("TaipeiRegion", 90.0)
	await frames(20)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue"]:
		p.get_node(n).enabled = false
	v = p.get_node_or_null("Vault") as EFTVault
	course = Node3D.new()
	region.add_child(course)
	_box(BASE + Vector3(60, -0.25, 0), Vector3(140, 0.5, 30))   # the floor

	# Vault a 0.9 m wall.
	var o := _lane()
	_box(o + Vector3(0, 0.45, 0), Vector3(3, 0.9, 0.3))
	var events := []
	v.vaulted.connect(func(k, a, b): events.append(k))
	await _stand(o)
	var start := p.global_position
	var k := v.try_vault()
	var physics_off := !p.is_physics_processing()
	var dips := []
	var rolls := []
	while v.active:
		dips.append(p.eyes.position.y)
		rolls.append(absf(p.eyes.rotation.z))
		await get_tree().physics_frame
	await physics_frames(5)
	var end := p.global_position
	check(v != null and k == &"vault" and physics_off and end.z < o.z - 0.4 and p.is_on_floor() and absf(end.y - start.y) < 0.15 and _clear()
		and events == [&"vault"],
		"a 0.9 m wall is vaulted: from z %.2f to %.2f, on the floor beyond it, clear of everything" % [start.z - o.z, end.z - o.z])
	check(dips.size() >= 20 and dips.size() <= 40 and dips.min() < -0.08 and rolls.max() > 0.04 and p.eyes.position.y == 0.0 and p.eyes.rotation.z == 0.0
		and p.is_physics_processing(),
		"the move takes %d frames, the camera dips (%.2f) and rolls (%.2f) and comes back level; the player's physics back on" % [dips.size(), dips.min(), rolls.max()])

	# Climb onto a deep crate and a 1.5 m ledge.
	o = _lane()
	_box(o + Vector3(0, 0.5, -1.0), Vector3(3, 1.0, 2.0))
	var crate := await _try(o)
	o = _lane()
	_box(o + Vector3(0, 0.75, -2.0), Vector3(3, 1.5, 4.0))
	var ledge := await _try(o)
	check(crate[0] == &"climb" and absf(crate[2].y - (BASE.y + 1.0 + 0.8)) < 0.1 and ledge[0] == &"climb" and absf(ledge[2].y - (BASE.y + 1.5 + 0.8)) < 0.1 and _clear(),
		"a 1 m crate 2 m deep is climbed onto (y %.2f), and a 1.5 m ledge (y %.2f)" % [crate[2].y - BASE.y, ledge[2].y - BASE.y])

	# Nothing to vault or climb.
	var refusals := {}
	for spec in [["kerb", Vector3(0, 0.15, 0), Vector3(3, 0.3, 0.3)], ["high wall", Vector3(0, 1.1, 0), Vector3(3, 2.2, 0.3)],
			["thin 1.5 m wall", Vector3(0, 0.75, 0), Vector3(3, 1.5, 0.1)]]:
		o = _lane()
		_box(o + spec[1], spec[2])
		var r := await _try(o)
		refusals[spec[0]] = [r[0], r[3], (r[2] as Vector3).distance_to(r[1]) < 0.05]
	o = _lane()
	_box(o + Vector3(0, 0.5, 0), Vector3(3, 1.0, 0.3))
	_box(o + Vector3(0, 1.25, -0.6), Vector3(3, 2.5, 0.3))   # a wall right behind it
	var r2 := await _try(o)
	refusals["no room behind"] = [r2[0], r2[3], (r2[2] as Vector3).distance_to(r2[1]) < 0.05]
	o = _lane()
	_box(o + Vector3(0, 0.6, -2.0), Vector3(3, 1.2, 4.0))
	_box(o + Vector3(0, 2.2, 0.0), Vector3(3, 0.2, 6.0))   # a low roof over the player and the ledge
	var r3 := await _try(o)
	refusals["low roof"] = [r3[0], r3[3], (r3[2] as Vector3).distance_to(r3[1]) < 0.05]
	o = _lane()
	for step in 6:   # a staircase: 0.2 m steps, 0.3 m deep, the first face 0.7 m high (a landing's edge)
		_box(o + Vector3(0, (0.7 + step * 0.2) * 0.5, -0.15 - step * 0.3), Vector3(3, 0.7 + step * 0.2, 0.3))
	var r4 := await _try(o)
	refusals["stairs"] = [r4[0], r4[3], (r4[2] as Vector3).distance_to(r4[1]) < 0.05]
	var none := refusals.values().all(func(x): return x[0] == &"" and x[2])
	check(none, "nothing for a kerb, a high wall, a thin 1.5 m wall, a wall with no room behind it, a ledge under a low roof, stairs: %s" % [refusals])

	# Not while crouched, carrying or short of stamina.
	o = _lane()
	_box(o + Vector3(0, 0.45, 0), Vector3(3, 0.9, 0.3))
	await _stand(o)
	p.is_crouching = true
	var crouched := v.blocked_reason()
	p.is_crouching = false
	var pic = p.player_interaction_component
	pic.is_carrying = true
	var carrying := v.blocked_reason()
	pic.is_carrying = false
	var st = p.stamina_attribute
	var had : float = st.value_current if st else 0.0
	if st:
		st.value_current = 0.0
	var tired := v.blocked_reason()
	if st:
		st.value_current = had
	check(crouched == "busy" and carrying == "carrying" and (st == null or tired == "stamina") and v.try_vault() == &"vault",
		"not while crouched (%s), carrying (%s) or out of stamina (%s); then it goes" % [crouched, carrying, tired])
	await wait_until(func(): return !v.active, 3.0)

	# Through the jump action.
	o = _lane()
	_box(o + Vector3(0, 0.45, 0), Vector3(3, 0.9, 0.3))
	await _stand(o)
	events.clear()
	Input.action_press(&"jump")
	await physics_frames(2)
	Input.action_release(&"jump")
	await wait_until(func(): return !v.active, 3.0)
	await physics_frames(4)
	check(events == [&"vault"] and p.global_position.z < o.z - 0.4, "a press of the jump key vaults the wall")

	# Something moves into the way.
	o = _lane()
	_box(o + Vector3(0, 0.45, 0), Vector3(3, 0.9, 0.3))
	await _stand(o)
	start = p.global_position
	var aborts := []
	v.aborted.connect(func(reason): aborts.append(reason))
	v.try_vault()
	await physics_frames(5)
	_box(o + Vector3(0, 1.9, -0.9), Vector3(3, 1.6, 0.8))   # it drops in where the player is going
	await wait_until(func(): return !v.active, 3.0)
	await physics_frames(3)
	check(aborts == ["blocked"] and p.global_position.distance_to(start) < 0.1 and _clear() and p.is_physics_processing(),
		"something moving into the way stops the vault: back where it started (%.2f m off)" % p.global_position.distance_to(start))
	course.queue_free()
