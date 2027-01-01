extends "res://tools/qa/test_case.gd"
## WP-111: throwables. Using a throwable from the inventory selects it; G shows the arc and throws; it
## lands where the arc showed and is used up; a bottle makes one impact noise; firecrackers pop for 5 s
## and pull a calm infected to the spot; a Kaoliang cocktail starts a fire that hurts what stands in it
## and burns out; a thrown butane canister explodes when shot (damage inside its radius only, loud) and
## when fire reaches it.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const START := Vector3(-40.0, 1.05, 142.0)   # Lane A, looking north along the lane

var p : EFTPlayer
var th : Throwing
var map : RID
var noises := []


func _give(id: StringName, n := 1) -> void:
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, n))


func _count(id: StringName) -> int:
	var n := 0
	for s in p.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			n += s.quantity
	return n


func _aim_north() -> void:
	place_player(p, START, START + Vector3(0, 0, -20))
	await frames(2)


## Throws the current throwable and waits for it to land; returns [predicted, landed].
func _throw() -> Array:
	var pred := th.predicted_landing()
	var where := []
	var cb := func(_id, pos): where.append(pos)
	th.landed.connect(cb)
	th.release()
	await wait_until(func(): return where.size() > 0, 6.0)
	th.landed.disconnect(cb)
	return [pred, where[0] if where.size() else Vector3.INF]


func _infected(pos: Vector3, yaw := 0.0) -> Infected:
	var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	get_tree().current_scene.add_child(inf)
	inf.global_position = NavigationServer3D.map_get_closest_point(map, pos)
	inf.facing_node.rotation.y = yaw
	return inf


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	th = p.get_node_or_null("Throwing") as Throwing
	map = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	NoiseSystem.noise_emitted.connect(func(e: NoiseEvent): noises.append(e))
	var kinds := {}
	for id in [&"glass_bottle", &"brick", &"mahjong_tiles", &"firecracker_string", &"kaoliang_cocktail", &"butane_canister"]:
		var it := ItemDatabase.get_item(id)
		kinds[id] = (it as ThrowableItemPD).kind if it is ThrowableItemPD else -1
	check(th != null and kinds[&"glass_bottle"] == ThrowableItemPD.Kind.IMPACT and kinds[&"firecracker_string"] == ThrowableItemPD.Kind.FIRECRACKER
		and kinds[&"butane_canister"] == ThrowableItemPD.Kind.BLAST and kinds[&"kaoliang_cocktail"] == ThrowableItemPD.Kind.FIRE and kinds[&"mahjong_tiles"] == ThrowableItemPD.Kind.IMPACT,
		"the player can throw; bottles, bricks and mahjong tiles make noise, firecrackers lure, the butane canister blasts, the Kaoliang cocktail burns")

	# Selection from the inventory; the arc preview.
	_give(&"glass_bottle", 2)
	_give(&"firecracker_string", 1)
	var slot := -1
	for i in p.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == &"firecracker_string":
			slot = i
	p.inventory_data.use_slot_data(slot)
	var selected := th.current()
	th.select(&"glass_bottle")
	await _aim_north()
	var aimed := th.begin_aim()
	await frames(2)
	var dots := th._dots.visible
	# WP-240: the arc was drawn 20 m from where he aimed, and nothing was in his hand.
	var last := th._dots.global_transform * th.dots_at[-1]
	var hands : PowerHands = p.get_node("PowerCaster").hands
	check(last.distance_to(th.predicted_landing()) < 0.3 and hands.is_up() and hands.held != null,
		"the arc ends where the bottle will land (%.2f m off), and his hand holds it up" % last.distance_to(th.predicted_landing()))
	th.cancel()
	await seconds(0.6)
	check(!hands.is_up() and !p.has_meta(&"hands_busy"), "the hand goes down again, free for a weapon")
	check(selected == &"firecracker_string" and _count(&"firecracker_string") == 1 and aimed and dots and !th._dots.visible,
		"using a throwable selects it (not used up); holding G shows the dotted arc; letting go of the aim hides it")

	# Bottle: lands where previewed, used up, one impact noise there.
	noises.clear()
	var r : Array = await _throw()
	var bottle_noise := noises.filter(func(e): return e.type == NoiseEvent.Type.IMPACT and e.position.distance_to(r[1]) < 0.5 and is_equal_approx(e.radius, 14.0))
	check(r[0].distance_to(r[1]) < 0.3 and r[0].distance_to(START) > 8.0 and _count(&"glass_bottle") == 1 and bottle_noise.size() == 1,
		"the bottle lands where the arc showed (%.2f m off, %.0f m away), is used up and makes a 14 m impact noise there" % [r[0].distance_to(r[1]), r[0].distance_to(START)])

	# Firecrackers lure a calm infected that cannot see the player.
	th.select(&"firecracker_string")
	var pred := th.predicted_landing()
	var lure := _infected(pred + Vector3(0, 0, -12), 0.0)   # 12 m beyond the landing spot, facing away
	await seconds(0.8)
	lure.perception.reset()
	lure.state_machine.transition_to(&"Idle")
	noises.clear()
	r = await _throw()
	await seconds(1.5)
	var fs := get_tree().current_scene.find_children("*", "FirecrackerString", true, false)
	var pops_mid : int = fs[0].pops if fs.size() else 0
	var invest := lure.perception.has_investigate and lure.perception.investigate_target.distance_to(r[1]) < 3.0
	await seconds(4.5)
	var gone := get_tree().current_scene.find_children("*", "FirecrackerString", true, false).is_empty()
	var walked := lure.global_position.distance_to(r[1])
	check(pops_mid >= 4 and invest and gone and (lure.current_state() == &"Investigate" or walked < 9.0),
		"firecrackers pop (%d pops in 1.5 s) for 5 s; a calm infected 12 m away goes to investigate the spot (%s, %.1f m from it)" % [pops_mid, lure.current_state(), walked])
	lure.queue_free()

	# Kaoliang cocktail: a fire that hurts what stands in it, then burns out.
	_give(&"kaoliang_cocktail", 1)
	th.select(&"kaoliang_cocktail")
	await _aim_north()
	r = await _throw()
	var fires := get_tree().current_scene.find_children("*", "FireArea", true, false)
	var is_fire := fires.size() == 1 and fires[0] is FireArea
	# How it looks (WP-239): flames, sparks, smoke and a scorched patch that does not blacken them; a light that wavers but does not jump.
	var fa := fires[0] as FireArea
	await seconds(0.6)
	var steps := []
	for k in 30:
		var e0 := fa._light.light_energy
		await get_tree().process_frame
		steps.append(absf(fa._light.light_energy - e0) / maxf(e0, 0.01))
	check(fa._flames.multimesh.instance_count >= 6 and fa._sparks.emitting and fa._smoke.emitting and (fa._flames.layers & fa._burnt.cull_mask) == 0 and steps.max() < 0.12,
		"the fire has flames (%d sheets), sparks, smoke and a scorched patch; its light changes by at most %.0f %% a frame" % [fa._flames.multimesh.instance_count, steps.max() * 100.0])
	var burner := _infected(r[1], 0.0)
	await frames(3)
	burner.stop()
	burner.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
	burner.global_position = r[1]
	var h0 := burner.health.value_current
	await seconds(2.2)
	var burned := h0 - burner.health.value_current
	var player_hp := p.get_attribute("health").value_current
	await seconds(6.5)
	check(is_fire and burned >= 12.0 and p.get_attribute("health").value_current == player_hp
		and get_tree().current_scene.find_children("*", "FireArea", true, false).is_empty(),
		"the cocktail starts a fire where it breaks: an infected standing in it loses %.0f health in 2 s, the player outside none; it burns out" % burned)
	check(get_tree().current_scene.find_children("Scorched*", "Decal", true, false).size() == 1, "the scorched patch stays behind")
	burner.queue_free()

	# Butane canister: lies there; a shot sets it off; damage inside the radius only; loud.
	_give(&"butane_canister", 1)
	th.select(&"butane_canister")
	await _aim_north()
	r = await _throw()
	await frames(3)
	var props := get_tree().current_scene.find_children("*", "ButaneProp", true, false)
	var near := _infected(r[1] + Vector3(1.5, 0, 0), 0.0)
	var far := _infected(r[1] + Vector3(0, 0, -8.0), 0.0)
	await seconds(0.8)
	for inf in [near, far]:
		inf.stop()
		inf.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
	near.global_position = NavigationServer3D.map_get_closest_point(map, r[1] + Vector3(1.5, 0, 0))
	await frames(3)
	var nh := near.health.value_current
	var fh := far.health.value_current
	noises.clear()
	var shot := DamageInfo.new(10.0, DamageInfo.Type.BULLET, p)
	Damageable.deal(props[0], shot)
	await frames(4)
	var loud := noises.any(func(e): return e.radius >= 35.0)
	check(props.size() == 1 and !is_instance_valid(props[0]) and near.health.value_current < nh - 30.0 and far.health.value_current == fh and loud,
		"a thrown butane canister lies where it lands; shot, it explodes: the infected 1.5 m away loses %.0f, the one 8 m away nothing; a 35 m noise" % (nh - near.health.value_current))
	near.queue_free()
	far.queue_free()

	# Fire sets off a canister.
	var b := ThrowEffects.butane(get_tree(), r[1] + Vector3(0, 0, 2), 4.0, 70.0)
	await frames(2)
	ThrowEffects.fire(get_tree(), b.global_position, 2.0, 1.0, 1.0)
	await seconds(0.8)
	check(!is_instance_valid(b) or b.exploded, "fire reaching a butane canister sets it off")

	# The G key: press shows the arc, release throws.
	_give(&"mahjong_tiles", 2)
	th.select(&"mahjong_tiles")
	await _aim_north()
	Input.action_press(&"throw")
	await frames(3)
	var aiming := th.aiming
	Input.action_release(&"throw")
	await frames(3)
	check(aiming and !th.aiming and _count(&"mahjong_tiles") == 1, "pressing G aims, releasing it throws one (aimed %s, %d left)" % [aiming, _count(&"mahjong_tiles")])
	Damageable.god_mode = false
