extends "res://tools/qa/test_case.gd"
## WP-010: survival doors. District doors are SurvivalDoors (the safehouse flat door is unbreakable and
## cannot be forced); keys still unlock; a crowbar forces a locked door open (loud); planks barricade a
## closed door (no opening from either side; pulled off again, the plank comes back); damage takes the
## planks first and breaks the door at zero (open for good, no collision); closed breakable doors are on
## the chase-only navigation layer; a chasing infected stuck at a closed door breaks it; state is saved.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_doors_%d" % OS.get_process_id()   # parallel stress runs must not share a slot

var p : EFTPlayer
var pic
var xs : XinyiSouth
var map : RID
var noises := []


func _count(id: StringName) -> int:
	var n := 0
	for s in p.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			n += s.quantity
	return n


func _doors() -> Array:
	return get_tree().get_nodes_in_group(&"survival_door")


func _door_named(n: String) -> SurvivalDoor:
	for d in _doors():
		if d.name == n:
			return d
	return null


func _link_of(d: Node) -> DoorNavLink:
	for l in d.get_parent().get_children():
		if l is DoorNavLink and (l as DoorNavLink).door == d:
			return l
	return null


func _door_noises(d: Node) -> Array:
	return noises.filter(func(e): return e.source == d)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	pic = p.player_interaction_component
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	xs = get_tree().current_scene.find_children("*", "XinyiSouth", true, false)[0] as XinyiSouth
	map = get_tree().current_scene.get_world_3d().navigation_map
	NoiseSystem.noise_emitted.connect(func(e: NoiseEvent): noises.append(e))
	var flat := xs.safehouse.doors["flat"] as SurvivalDoor
	var street := xs.safehouse.doors["street"] as SurvivalDoor
	var all := _doors()
	check(all.size() >= 15 and flat != null and street != null and !flat.breakable and !flat.forceable and street.breakable
		and all.all(func(d): return d.find_children("*", "DoorActionInteraction", false, false).size() == 1),
		"%d district doors are survival doors with a second interaction (E); the safehouse flat door is unbreakable and cannot be forced" % all.size())

	# Keys still unlock (COGITO behaviour): an apartment door locked with a key item.
	var keyed : SurvivalDoor
	for d in all:
		if d.is_locked and d.key != null and d.forceable:
			keyed = d
			break
	var slot := InventorySlotPD.new()
	slot.inventory_item = keyed.key
	slot.quantity = 1
	p.inventory_data.pick_up_slot_data(slot)
	keyed.interact(pic)
	check(keyed != null and !keyed.is_locked, "a locked apartment door opens with its key (%s)" % (keyed.name if keyed else "none"))

	# Forcing: no crowbar -> refused; crowbar -> forced open, damaged, loud.
	keyed.close_door(pic)
	keyed.is_locked = true
	keyed.set_state()
	await frames(2)
	var alt_locked := keyed.alt_text
	keyed.interact_alt(pic)
	var refused := keyed.is_locked
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"crowbar", 1))
	noises.clear()
	keyed.interact_alt(pic)
	var loud := _door_noises(keyed).filter(func(e): return e.radius >= 16.0)
	check(alt_locked == "Force open" and refused and !keyed.is_locked and keyed.is_open and keyed.total_health() < keyed.max_door_health and loud.size() >= 1 and _count(&"crowbar") == 1,
		"E on a locked door: refused without a crowbar; with one it is forced open (health %.0f/%.0f, a 16 m noise), the crowbar is kept" % [keyed.total_health(), keyed.max_door_health])

	# Barricade: planks across a closed door; it cannot be opened; F pulls a plank off and returns it.
	var d := street
	if d.is_open:
		d.close_door(pic)
	await frames(2)
	d.interact_alt(pic)
	var no_planks := d.barricade_level == 0
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"wood_planks", 2))
	noises.clear()
	d.interact_alt(pic)
	d.interact_alt(pic)
	check(no_planks and d.barricade_level == 2 and _count(&"wood_planks") == 0 and is_equal_approx(d.total_health(), 240.0) and d.interaction_text == "Remove plank"
		and _door_noises(d).size() == 2 and d.get_node("Planks").get_child_count() == 2,
		"E with planks nails two planks across the closed door (health 240, two hammering noises, two planks shown); without planks nothing")
	d.open_door(pic)
	await frames(2)
	var stayed_shut := !d.is_open
	d.interact(pic)
	check(stayed_shut and d.barricade_level == 1 and _count(&"wood_planks") == 1 and is_equal_approx(d.total_health(), 180.0),
		"a barricaded door does not open; F pulls one plank off and the player gets it back (level 1, health 180)")

	# Damage: the plank goes first, then the door; at zero it is broken.
	d.damageable.apply_damage(DamageInfo.new(70.0, DamageInfo.Type.BLUNT, null))
	var after70 := [d.barricade_level, d.total_health()]
	await seconds(0.1)
	d.damageable.apply_damage(DamageInfo.new(200.0, DamageInfo.Type.BLUNT, null))
	await frames(2)
	var link := _link_of(d)
	var col_off := d.find_children("*", "CollisionShape3D", false, false).all(func(c): return c.disabled)
	check(after70[0] == 0 and is_equal_approx(after70[1], 110.0) and d.is_broken and d.is_open and col_off and link and link.enabled and link.navigation_layers == 1
		and d.find_children("*", "InteractionComponent", false, false).all(func(c): return c.is_disabled),
		"70 damage breaks the plank (door left at %.0f); more breaks the door: open for good, no collision, no interactions, path open" % after70[1])
	d.close_door(pic)
	check(d.is_open, "a broken door cannot be closed")

	# The flat door takes no damage.
	var fh := flat.total_health()
	flat.damageable.apply_damage(DamageInfo.new(500.0, DamageInfo.Type.BLUNT, null))
	check(flat.total_health() == fh and !flat.is_broken, "the safehouse flat door takes no damage")

	# Save / load (before the infected part breaks more doors).
	var gate := keyed   # forced open earlier, damaged
	var gate_hp := gate.total_health()
	gate.close_door(pic)
	gate.add_plank()
	await frames(2)
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	gate.remove_plank()
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func():
		var g := _door_named(gate.name) if is_instance_valid(gate) else null
		return g != null and g.barricade_level == 1, 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(3)
	p = find_player() as EFTPlayer
	pic = p.player_interaction_component
	xs = get_tree().current_scene.find_children("*", "XinyiSouth", true, false)[0] as XinyiSouth
	map = get_tree().current_scene.get_world_3d().navigation_map
	var g2 := _door_named(gate.name)
	var s2 := xs.safehouse.doors["street"] as SurvivalDoor
	check(g2 != null and g2.barricade_level == 1 and absf(g2.total_health() - (gate_hp + 60.0)) < 0.5 and !g2.is_open and s2.is_broken and s2.is_open
		and s2.find_children("*", "CollisionShape3D", false, false).all(func(c): return c.disabled),
		"barricade, damaged health and a broken door are restored on load (planks 1, health %.0f; street door broken)" % (g2.total_health() if g2 else -1.0))

	# Navigation: a closed breakable door is on the chase-only layer. Use the clinic alley door.
	var alley : SurvivalDoor
	for x in _doors():
		if x.breakable and !x.is_open and !x.is_locked and !x.is_broken and x != g2 and _link_of(x):
			alley = x
			break
	var l2 := _link_of(alley)
	var a := l2.to_global(l2.start_position)
	var b := l2.to_global(l2.end_position)
	var reach := func(layers: int) -> bool:
		var path := NavigationServer3D.map_get_path(map, NavigationServer3D.map_get_closest_point(map, a), NavigationServer3D.map_get_closest_point(map, b), true, layers)
		return !path.is_empty() and path[path.size() - 1].distance_to(NavigationServer3D.map_get_closest_point(map, b)) < 0.5
	await frames(3)
	check(l2.enabled and l2.navigation_layers == DoorNavLink.BREAK_LAYER and !reach.call(1) and reach.call(1 | DoorNavLink.BREAK_LAYER),
		"a closed breakable door (%s): no path for wandering agents (layer 1), a path for chasers (layer 1 + %d)" % [alley.name, DoorNavLink.BREAK_LAYER])

	# A chasing infected stuck at a closed door breaks it. Weaken the door so the test is short.
	var start := NavigationServer3D.map_get_closest_point(map, a + (a - b).normalized() * 3.0)
	var goal := NavigationServer3D.map_get_closest_point(map, b + (b - a).normalized() * 2.0)
	alley.damageable.apply_damage(DamageInfo.new(alley.max_door_health - 25.0, DamageInfo.Type.BLUNT, null))
	place_player(p, goal + Vector3(0, 0.9, 0), goal + Vector3(0, 0.9, 0) + (b - a))
	var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	get_tree().current_scene.add_child(inf)
	inf.global_position = start
	await seconds(0.8)
	inf.perception.set_active(false)
	inf.perception.awareness = 1.0
	inf.perception.state = Perception.Alert.ALERTED
	inf.perception.last_known_position = goal
	inf.perception.has_last_known = true
	var states := []
	inf.state_machine.state_changed.connect(func(_from, to): states.append(to))
	inf.state_machine.transition_to(&"Chase")
	await wait_until(func(): return alley.is_broken, 25.0)
	check(alley.is_broken and states.has(&"BreakDoor") and (inf.state_machine.get_node("BreakDoor") as InfectedBreakDoorState).hits >= 1,
		"a chasing infected walks to the closed door, gets stuck and smashes it (%d hits)" % (inf.state_machine.get_node("BreakDoor") as InfectedBreakDoorState).hits)
	var mid := (a + b) * 0.5
	var across := (b - a).normalized()
	var past := func() -> float: return (inf.global_position - mid).dot(across)
	await wait_until(func(): return past.call() > 0.6, 10.0)
	check(past.call() > 0.6, "then it goes through the doorway to the player's side (%.1f m past the door)" % past.call())
	inf.queue_free()
	Damageable.god_mode = false
	CogitoSceneManager.delete_save_slot(SLOT)
