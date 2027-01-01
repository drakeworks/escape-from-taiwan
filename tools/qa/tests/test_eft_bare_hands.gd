extends "res://tools/qa/test_case.gd"
## QA_ARGS: --fixed-fps 60
## WP-245 (D-312, KI-117): the shove (V) and his bare fists (the look: tools/qa/visual/action_films.gd, set "hands").
## - V drives a walker about 1.5 m back with empty hands and with a weapon in hand, which stays there; it does no harm and costs breath.
## - It is a way out and no way to fight: soon after it a walker keeps its footing; a brute always does; out of breath it is a weak one; nobody behind him or behind a wall is pushed.
## - Between two walkers in a passage 1.4 m wide, with empty hands: he gets out.
## - The attack button without a weapon strikes with his fists, left and right, held a wide one; weaker than any weapon. Not while he carries or pushes something, or a screen is open.
## - A power, a throw and a weapon have his hands before his fists do; a shove breaks off reloading.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 1.2, 140.0)

var p : EFTPlayer
var bare : BareHands
var hits := []


func _walker(off: Vector3, kind := "") -> Infected:
	var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	if kind != "":
		inf.settings = load("res://game/characters/infected/variants/%s.tres" % kind)
	get_tree().current_scene.add_child(inf)
	inf.global_position = SPOT + Vector3(0, -0.9, 0) + off
	await seconds(0.3)
	inf.perception.set_active(false)
	inf.state_machine.transition_to(&"Idle")
	inf.global_position = SPOT + Vector3(0, -0.9, 0) + off
	return inf


func _stand() -> void:
	place_player(p, SPOT, Vector3(SPOT.x, SPOT.y, SPOT.z - 5.0))
	p.velocity = Vector3.ZERO
	p.get_attribute("stamina").set_attribute(30.0, 30.0)
	await seconds(0.7)
	p.get_attribute("stamina").set_attribute(30.0, 30.0)


func _pressed(action: String) -> void:
	press(action); await frames(3); release(action)


func _far(inf: Infected) -> float:
	return Vector2(inf.global_position.x - p.global_position.x, inf.global_position.z - p.global_position.z).length()


func _wield(id: StringName) -> Node:
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
	for i in p.inventory_data.inventory_slots.size():
		if p.inventory_data.inventory_slots[i]:
			p.inventory_data.use_slot_data(i)
			break
	await seconds(1.0)
	return p.player_interaction_component.equipped_wieldable_node


func _empty() -> void:
	if p.player_interaction_component.is_wielding:
		p.player_interaction_component.change_wieldable_to(null)
		await seconds(0.8)
	for i in p.inventory_data.inventory_slots.size():
		p.inventory_data.inventory_slots[i] = null


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	bare = p.get_node("Neck/Head/Wieldables/BareHands") as BareHands
	for n in ["SurvivalNeeds", "Infection", "Fatigue"]:
		p.get_node(n).enabled = false
	bare.swing_hit.connect(func(_t, i): hits.append([bare.move_name, i.applied]))
	await _stand()
	await _empty()
	var breath = p.get_attribute("stamina")
	var hands := bare.hands()

	# The shove with empty hands.
	var inf := await _walker(Vector3(0, 0, -1.15))
	var behind := await _walker(Vector3(0, 0, 1.15))
	await _stand()
	var was := _far(inf)
	var was_b := _far(behind)
	var hp : float = inf.health.value_current
	await _pressed("melee")
	await seconds(0.3)
	check(hands.is_up() and hands.move == &"push", "V: both his palms go out")
	await seconds(0.2)
	var gone := _far(inf) - was
	check(gone > 1.1 and gone < 1.9 and inf.health.value_current == hp and inf.current_state() == &"Stunned", "a walker gives %.1f m of ground, loses its footing (%s) and no health" % [gone, inf.current_state()])
	check(breath.value_current < 27.0 and breath.value_current > 20.0, "it costs him breath (%.1f left of 30)" % breath.value_current)
	check(absf(_far(behind) - was_b) < 0.1 and behind.current_state() != &"Stunned", "who is behind him is not pushed")
	behind.queue_free()

	# Again soon after: it has braced itself.
	await seconds(1.0)
	inf.global_position = SPOT + Vector3(0, -0.9, -1.15)
	inf.state_machine.transition_to(&"Idle")
	await _stand()
	await _pressed("melee")
	await seconds(0.45)
	var again := _far(inf) - was
	check(again > 0.2 and again < 0.9 and inf.current_state() != &"Stunned", "pushed again soon after, it gives %.1f m and keeps its footing" % again)
	await seconds(4.5)
	inf.global_position = SPOT + Vector3(0, -0.9, -1.15)
	inf.state_machine.transition_to(&"Idle")
	await _stand()
	breath.set_attribute(1.0, 30.0)
	bare.shove()
	await seconds(0.45)
	var weak := _far(inf) - was
	check(weak > 0.2 and weak < 0.9 and inf.current_state() != &"Stunned", "out of breath it is a weak one (%.1f m)" % weak)

	# A wall between them.
	var wall := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	cs.shape = BoxShape3D.new()
	(cs.shape as BoxShape3D).size = Vector3(3, 3, 0.1)
	wall.add_child(cs)
	get_tree().current_scene.add_child(wall)
	wall.global_position = SPOT + Vector3(0, 0, -0.62)
	inf.global_position = SPOT + Vector3(0, -0.9, -1.15)
	await _stand()
	bare.shove()
	await seconds(0.4)
	check(absf(_far(inf) - was) < 0.15, "nobody is pushed through a wall")
	wall.queue_free()
	inf.queue_free()

	# A brute.
	var brute := await _walker(Vector3(0, 0, -1.3), "brute")
	await _stand()
	var b0 := _far(brute)
	await _pressed("melee")
	await seconds(0.45)
	check(_far(brute) - b0 > 0.15 and _far(brute) - b0 < 0.8 and brute.current_state() != &"Stunned", "a brute only gives %.1f m and keeps its footing" % (_far(brute) - b0))
	brute.queue_free()

	# With a weapon in his hand: the left hand pushes, the weapon stays.
	var rig := p.get_node("Neck/Head/FPRig") as FPWeaponRig
	var bat := await _wield(&"baseball_bat") as MeleeWieldable
	inf = await _walker(Vector3(0, 0, -1.15))
	await _stand()
	await _pressed("melee")
	await frames(6)
	var left := !(rig.arms_model().arms[-1].root as Node3D).visible
	var stays := rig.put_down < 0.01 and hands.move == &"push_off"
	await seconds(0.35)
	check(stays and left and _far(inf) - was > 1.1 and p.player_interaction_component.equipped_wieldable_node == bat, "with a bat in his hand his left pushes (%.1f m), and the bat stays" % (_far(inf) - was))
	# The click right after it is a blow with the bat, not with his fist.
	hits.clear()
	var n := [0]
	bat.swing_started.connect(func(_h): n[0] += 1)
	await _pressed("action_primary")
	await seconds(0.8)
	check(n[0] == 1 and hits.is_empty() and bare.state == MeleeWieldable.Mode.IDLE and (rig.arms_model().arms[-1].root as Node3D).visible, "and a click after it is a blow with the bat")
	# In the middle of a blow: right after it.
	var pushes := [0]
	bare.shove_started.connect(func(_w): pushes[0] += 1)
	await _stand()
	bat.start_swing(false)
	await frames(6)
	await _pressed("melee")
	var during : int = pushes[0]
	await seconds(0.6)
	check(during == 0 and pushes[0] == 1, "V in the middle of a blow follows it")
	await _empty()

	# Reloading is broken off.
	var gun := await _wield(&"police_pistol") as RangedWieldable
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"ammo_9mm", 20))
	gun.item.charge_current = 1.0
	await _stand()
	gun.start_reload()
	await frames(10)
	var loading := gun.reload_progress() >= 0.0
	bare.shove()
	await seconds(0.3)
	check(loading and gun.reload_progress() < 0.0 and gun.item.rounds() == 1, "a shove breaks off reloading, and nothing is loaded")
	await _empty()

	# His fists.
	inf.health.set_attribute(1000.0, 1000.0)
	inf.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
	hits.clear()
	await _stand()
	for i in 4:
		inf.global_position = SPOT + Vector3(0, -0.9, -1.1)
		await _pressed("action_primary")
		await seconds(0.45)
	check(hits.size() == 4 and hits.map(func(h): return h[0]) == [&"jab", &"cross", &"jab", &"cross"] and hits.all(func(h): return h[1] > 2.0 and h[1] < 11.0), "without a weapon he strikes with his fists, left and right (%s)" % [hits])
	check(hands.is_up() and String(hands.move).begins_with("fist_"), "and keeps them up for a moment")
	await seconds(1.8)
	check(!hands.is_up(), "then they come down")
	hits.clear()
	inf.global_position = SPOT + Vector3(0, -0.9, -1.1)
	press("action_primary"); await seconds(0.5); release("action_primary")
	await seconds(0.6)
	check(hits.size() == 1 and hits[0][0] == &"haymaker" and hits[0][1] > 11.0, "held, it is a wide one from the shoulder (%s)" % [hits])
	var worst := INF
	for id in ItemDatabase.all_ids() if ItemDatabase.has_method("all_ids") else [&"golf_umbrella", &"kitchen_knife", &"mrt_hammer", &"wok"]:
		var it := ItemDatabase.get_item(id) as MeleeWeaponItemPD
		if it and it.weapon: worst = minf(worst, it.weapon.light_damage / it.weapon.light_time)
	check(bare.def.light_damage / bare.def.light_time < worst, "weaker than any weapon (%.0f against %.0f a second)" % [bare.def.light_damage / bare.def.light_time, worst])

	# What has his hands first.
	await seconds(1.5)
	hits.clear()
	var load_ := Node.new()      # a trolley, a box: anything in the group
	load_.set_script(_gd("extends Node\nvar down := 0\nfunc set_down():\n\tdown += 1\n\tremove_from_group(&\"hands_full\")\n"))
	get_tree().current_scene.add_child(load_)
	load_.add_to_group(&"hands_full")
	await _pressed("action_primary")
	await seconds(0.3)
	var full := !hands.is_up()
	await _pressed("melee")
	await seconds(0.6)
	check(full and hits.is_empty() and load_.down == 1, "with his hands full he does not strike, and a shove sets it down first")
	load_.queue_free()
	p.toggle_inventory_interface.emit()
	await frames(6)
	var showing : bool = p.is_showing_ui
	await _pressed("action_primary")
	await _pressed("melee")
	await frames(6)
	check(showing and !hands.is_up(), "not while a screen is open")
	p.toggle_inventory_interface.emit()
	await seconds(0.5)
	await _pressed("action_primary")
	await frames(4)
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"brick", 1))
	p.get_node("Throwing").begin_aim()
	await frames(4)
	var thrown := hands.move == &"throw_raise"
	await _pressed("action_primary")
	await frames(4)
	check(thrown and hands.move == &"throw_raise", "a throw takes his hands from his fists, and keeps them (%s)" % hands.move)
	p.get_node("Throwing").cancel()
	await seconds(0.6)
	inf.queue_free()
	await _empty()

	# Between two walkers, a passage 1.4 m wide.
	var walls := []
	for x in [-0.85, 0.85]:
		var w := StaticBody3D.new()
		var c := CollisionShape3D.new()
		c.shape = BoxShape3D.new()
		(c.shape as BoxShape3D).size = Vector3(0.3, 3.0, 16.0)
		w.add_child(c)
		get_tree().current_scene.add_child(w)
		w.global_position = SPOT + Vector3(x, 0.6, 0)
		walls.append(w)
	p.get_attribute("health").set_attribute(100.0, 100.0)
	await _stand()
	var two := [await _walker(Vector3(0, 0, -1.6)), await _walker(Vector3(0, 0, 1.6))]
	for i in two:
		i.perception.set_active(true)
		i.perception.notice_hit(p.global_position)
	await seconds(0.5)
	await _pressed("melee")
	press("forward"); press("sprint")
	var t := 0
	while t < 240 and p.global_position.z > SPOT.z - 5.0:
		await get_tree().physics_frame
		t += 1
		if t == 50: await _pressed("melee")
	release("forward"); release("sprint")
	check(t < 240 and p.get_attribute("health").value_current >= 50.0, "between two walkers in a narrow passage, with empty hands: out in %.1f s, %.0f health left" % [t / 60.0, p.get_attribute("health").value_current])
	for i in two: i.perception.set_active(false); i.state_machine.transition_to(&"Idle")
	await seconds(1.5)
	check(two.all(func(i): return !(i in p.get_collision_exceptions())), "and whoever he pushed stands in his way again")
	p.get_attribute("health").set_attribute(100.0, 100.0)


func _gd(code: String) -> GDScript:
	var g := GDScript.new()
	g.source_code = code
	g.reload()
	return g
