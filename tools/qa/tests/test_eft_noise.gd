extends "res://tools/qa/test_case.gd"
## WP-017: the noise system. Delivery inside/outside the radius, wall occlusion (half radius), hearing
## multiplier, ray cap per event, player footsteps (crouch quieter than sprint), jump and landing, door
## noise, debug overlay; no per-frame work.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SKY := Vector3(300, 400, 300)   # open air far from any geometry


func _listener(parent: Node, pos: Vector3, hearing := 1.0) -> NoiseListener:
	var l := NoiseListener.new()
	l.hearing = hearing
	parent.add_child(l)
	l.global_position = pos
	return l


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var p := find_player() as EFTPlayer
	var scene := get_tree().current_scene
	var all_events := []
	NoiseSystem.noise_emitted.connect(func(e): all_events.append(e))
	check(NoiseSystem != null and !NoiseSystem.is_processing() and !NoiseSystem.is_physics_processing() and p.get_node_or_null("Noise") is PlayerNoise,
		"NoiseSystem autoload (no per-frame processing); the EFT player has a PlayerNoise")

	# Radius, hearing.
	var near := _listener(scene, SKY + Vector3(6, 0, 0))
	var far := _listener(scene, SKY + Vector3(12, 0, 0))
	var keen := _listener(scene, SKY + Vector3(0, 0, 15), 2.0)
	var n := NoiseSystem.emit_noise(SKY, 10.0, 0.6, NoiseEvent.Type.GUNSHOT)
	check(n == 2 and near.heard_count == 1 and far.heard_count == 0 and keen.heard_count == 1
		and is_equal_approx(near.last_event.distance, 6.0) and !near.last_event.occluded and near.last_event.type == NoiseEvent.Type.GUNSHOT,
		"10 m noise: heard at 6 m, not at 12 m; a listener with hearing 2 hears it at 15 m")
	for l in [near, far, keen]:
		l.queue_free()
	await frames(2)

	# A wall halves the radius.
	var wall := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.3, 8, 40)
	cs.shape = bs
	wall.add_child(cs)
	scene.add_child(wall)
	wall.global_position = SKY + Vector3(2, 0, 0)
	await frames(3)
	var behind6 := _listener(scene, SKY + Vector3(6, 0, 0))
	var behind4 := _listener(scene, SKY + Vector3(4, 0, 0))
	var open6 := _listener(scene, SKY + Vector3(-6, 0, 0))
	NoiseSystem.emit_noise(SKY, 10.0, 0.6, NoiseEvent.Type.IMPACT)
	check(behind6.heard_count == 0 and behind4.heard_count == 1 and behind4.last_event.occluded and is_equal_approx(behind4.last_event.effective_radius, 5.0)
		and open6.heard_count == 1 and !open6.last_event.occluded,
		"behind a wall the 10 m noise reaches 5 m (heard at 4 m, not at 6 m); in the open it is heard at 6 m")
	for l in [behind6, behind4, open6]:
		l.queue_free()
	await frames(2)

	# Ray cap: 12 listeners behind the wall, only the nearest 8 get an occlusion ray.
	var crowd := []
	for i in 12:
		crowd.append(_listener(scene, SKY + Vector3(3.1 + i * 0.4, 0, 0)))
	var rays0 := NoiseSystem.rays_cast
	NoiseSystem.emit_noise(SKY, 10.0, 0.6, NoiseEvent.Type.IMPACT)
	var occluded := crowd.filter(func(l): return l.heard_count == 1 and l.last_event.occluded).size()
	check(NoiseSystem.rays_cast - rays0 == NoiseSystem.MAX_OCCLUSION_RAYS and occluded == 5,
		"at most %d occlusion rays per event (%d cast); the nearest listeners get them" % [NoiseSystem.MAX_OCCLUSION_RAYS, NoiseSystem.rays_cast - rays0])
	for l in crowd:
		l.queue_free()
	wall.queue_free()
	await frames(2)

	# Player footsteps: crouching is quieter than sprinting.
	place_player(p, TaipeiPOIs.LANE_A_POS, Vector3(-40, 1.15, 60))
	await wait_until(func(): return p.is_on_floor(), 3.0)
	await seconds(0.5)
	all_events.clear()
	press("crouch")
	await seconds(0.4)
	press("forward")
	await seconds(2.0)
	release("forward")
	release("crouch")
	await seconds(0.6)
	var crouch_steps := all_events.filter(func(e): return e.type == NoiseEvent.Type.FOOTSTEP and e.source == p)
	all_events.clear()
	press("sprint")
	press("forward")
	await seconds(2.0)
	release("forward")
	release("sprint")
	var sprint_steps := all_events.filter(func(e): return e.type == NoiseEvent.Type.FOOTSTEP and e.source == p)
	var cr : float = crouch_steps.map(func(e): return e.radius).max() if crouch_steps.size() else -1.0
	var sr : float = sprint_steps.map(func(e): return e.radius).min() if sprint_steps.size() else -1.0
	check(crouch_steps.size() > 0 and sprint_steps.size() > 0 and cr > 0.0 and sr > cr * 3.0,
		"footsteps: %d crouching (radius %.1f m), %d sprinting (radius %.1f m)" % [crouch_steps.size(), cr, sprint_steps.size(), sr])

	# Jump and landing.
	await seconds(0.5)
	var st := p.get_attribute("stamina")
	if st:
		st.set_attribute(st.value_max, st.value_max)  # sprinting used it up; a jump needs stamina
	all_events.clear()
	await tap("jump")
	await wait_until(func(): return !p.is_on_floor(), 1.0)
	await wait_until(func(): return p.is_on_floor(), 3.0)
	await frames(5)  # landed is emitted a frame after the floor is touched
	var jumps := all_events.filter(func(e): return e.type == NoiseEvent.Type.JUMP)
	all_events.clear()
	var here := p.global_position
	place_player(p, here + Vector3(0, 9, 0), here + Vector3(0, 9, -5))
	await wait_until(func(): return !p.is_on_floor(), 1.0)
	await wait_until(func(): return p.is_on_floor(), 4.0)
	await frames(3)
	var lands := all_events.filter(func(e): return e.type == NoiseEvent.Type.LANDING)
	check(jumps.size() == 1 and lands.size() == 1 and lands[0].radius > p.get_node("Noise").footstep_radius_for(&"walk"),
		"a jump makes noise (%d); a 9 m drop lands (%d) with a %.1f m noise (louder than walking)" % [jumps.size(), lands.size(), lands[0].radius if lands.size() else 0.0])

	# Doors are heard.
	var xs := scene.find_child("XinyiSouth", true, false) as XinyiSouth
	var door = xs.safehouse.doors["street"]
	var ear := _listener(scene, door.global_position + Vector3(-3, 1, 0))
	door.interact(p.player_interaction_component)
	await seconds(0.3)
	check(ear.heard_count == 1 and ear.last_event.type == NoiseEvent.Type.DOOR and ear.last_event.radius == 8.0,
		"opening a door makes an 8 m door noise")

	# Overlay.
	check(InputMap.has_action("dev_noise_overlay") and EFTControls.DEV.has(&"dev_noise_overlay"), "noise overlay has a dev key (dev_noise_overlay, F11)")
	NoiseSystem.set_overlay(true)
	NoiseSystem.emit_noise(SKY, 6.0, 0.5)
	await frames(2)
	# (its own only: a step or a groan somewhere in the streets draws one too, WP-243)
	var mine := func() -> int: return get_tree().get_nodes_in_group(&"noise_overlay").filter(func(n): return n.global_position.distance_to(SKY) < 1.0).size()
	var shown : int = mine.call()
	await seconds(NoiseSystem.OVERLAY_SECONDS + 0.3)
	var left : int = mine.call()
	NoiseSystem.set_overlay(false)
	check(shown == 1 and left == 0, "overlay shows a sphere per noise and removes it after %.1f s" % NoiseSystem.OVERLAY_SECONDS)
