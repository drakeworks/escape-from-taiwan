extends "res://tools/qa/test_case.gd"
## WP-252 (D-319): what the second look round put right.
## - The view climbs with a shot and comes back to where he aimed; what he pulls down himself is not taken twice.
## - The gamepad's stick: nothing in the dead zone, fine near the middle, full at the rim, the same in every direction; slower while he
##   aims and while an infected is under the crosshair.
## - Who crouches is seen from less far by those who have noticed nobody, and not by those who have.
## - A blow on somebody who knows of nobody counts double or three times: a heavy one from behind kills a walker even with a knife; the same blow on one who
##   has noticed him does not.
## - Beehive Blast: whoever is on him already is thrown out before the rack, unhurt, and its rockets find him there.
## - Driving is taught: a car or scooter at hand and a long way to go; in the seat, the handbrake and the way out.
## - A travel sign does not stumble over a vehicle that is gone.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.0, 1.2, 142.0)

var p : EFTPlayer
var rig : FPWeaponRig
var pop : PopulationManager


func _head() -> Node3D:
	return p.get_node("Neck/Head") as Node3D


func _stand() -> void:
	place_player(p, SPOT, SPOT + Vector3(0, 0, -20))
	p.velocity = Vector3.ZERO
	_head().rotation.x = 0.0
	var st := p.get_attribute("stamina")
	st.set_attribute(st.value_max, st.value_max)
	await frames(10)


func _wield(id: StringName) -> Node:
	for i in p.inventory_data.inventory_slots.size():
		p.inventory_data.inventory_slots[i] = null
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
	for i in p.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			p.inventory_data.use_slot_data(i)
			break
	await frames(60)
	for c in p.get_node("Neck/Head/Wieldables").get_children():
		if c.visible and c.get("item"):
			return c
	return null


## One walker [param far] m before him, its back to him or its face, its senses on.
func _walker(far: float, away: bool) -> Infected:
	pop.kill_all()
	for c in get_tree().get_nodes_in_group(&"infected"):
		if c is Node3D:
			(c as Node3D).global_position.y -= 300.0
	var inf := pop.spawn_at(SPOT + Vector3(0, -1.0, -far))
	await frames(3)
	inf.state_machine.transition_to(&"Idle")
	inf.stop()
	inf.global_position = SPOT + Vector3(0, -1.0, -far)
	(inf.facing_node if inf.facing_node else inf).global_rotation.y = 0.0 if away else PI
	inf.perception.reset()
	inf.perception.light_override = 1.0
	return inf


func _blow(w: Node, heavy: bool) -> void:
	press("action_primary")
	await frames(int(w.def.heavy_hold * 60.0) + 2 if heavy else 2)
	release("action_primary")
	await wait_until(func(): return w.state == 0, 3.0)


func _stick(x: float, y: float) -> void:
	for a in [[JOY_AXIS_RIGHT_X, x], [JOY_AXIS_RIGHT_Y, y]]:
		var e := InputEventJoypadMotion.new()
		e.axis = a[0]
		e.axis_value = a[1]
		send(e)


## Degrees a second the view turns with the stick at [param x].
func _turn(x: float) -> float:
	var y0 := p.global_rotation.y
	var sum := 0.0
	_stick(x, 0.0)
	for i in 20:
		await get_tree().physics_frame
		sum += absf(wrapf(p.global_rotation.y - y0, -PI, PI))
		y0 = p.global_rotation.y
	_stick(0.0, 0.0)
	await frames(4)
	return rad_to_deg(sum) * 3.0


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	PopulationManager.default_auto_spawn = false
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	rig = p.get_node("Neck/Head/FPRig") as FPWeaponRig
	pop = PopulationManager.find(get_tree())
	StreetDirector.auto_run = false

	# 1. The view comes back after the shots.
	await _stand()
	var gun := await _wield(&"police_pistol")
	gun.item.charge_current = 12
	var top := 0.0
	for i in 5:
		gun.fire()
		top = maxf(top, rad_to_deg(_head().rotation.x))
		while gun._cooldown > 0.0:
			await get_tree().physics_frame
	await seconds(1.0)
	var rest := rad_to_deg(_head().rotation.x)
	# He pulls it down himself, as fast as it came: it must not sink below where he aimed.
	gun.fire()
	_head().rotation.x -= deg_to_rad(3.0)
	await seconds(1.0)
	var own := rad_to_deg(_head().rotation.x) - rest
	check(top > 3.0 and absf(rest) < 0.3 and own > -0.3 and own < 0.8,
		"five shots lift the view %.1f degrees; a second later it is %.1f from where he aimed; pulled down by hand it ends %.1f off" % [top, rest, own])

	# 2. The stick.
	var dead := await _turn(0.12)
	var fine := await _turn(0.35)
	var half := await _turn(0.6)
	var full := await _turn(1.0)
	var back := await _turn(-1.0)
	var round_ := p.stick_look(Vector2(0.5, 0.0)).length()
	var slant := p.stick_look(Vector2(0.5, 0.0).rotated(0.8)).length()
	check(dead < 0.1 and fine > 5.0 and fine < 35.0 and half > fine * 2.0 and half < 110.0 and full > 200.0 and absf(full - back) < 8.0 and absf(round_ - slant) < 0.001,
		"the stick turns him %.0f, %.0f, %.0f and %.0f degrees a second at 0.12, 0.35, 0.6 and 1.0 (%.0f the other way), the same in every direction" % [dead, fine, half, full, back])
	_head().rotation.x = 0.0
	var inf := await _walker(8.0, true)
	p.look_at(Vector3(inf.global_position.x, p.global_position.y, inf.global_position.z))
	_head().rotation.x = -0.05
	await frames(5)
	var on := p.joy_look_factor()
	p.rotate_y(0.5)
	await frames(3)
	var off := p.joy_look_factor()
	Input.action_press("action_secondary")
	await frames(25)
	var aimed := p.joy_look_factor()
	Input.action_release("action_secondary")
	await frames(10)
	check(is_equal_approx(off, 1.0) and on < 0.7 and aimed < 0.6, "slower with an infected under the crosshair (x%.2f) and while he aims (x%.2f), else x%.2f" % [on, aimed, off])

	# 3. Crouching.
	await _stand()
	inf = await _walker(14.0, false)
	var per := inf.perception
	p.is_crouching = false
	var stood := per.visibility_of(p)
	p.is_crouching = true
	var low := per.visibility_of(p)
	per._set_state(Perception.Alert.ALERTED)
	var chased := per.visibility_of(p)
	p.is_crouching = false
	check(stood > 0.0 and low == 0.0 and chased > 0.0, "14 m off in daylight it sees him standing (%.2f), not crouching (%.2f); one that is after him does (%.2f)" % [stood, low, chased])

	# 4. A blow out of nowhere.
	var lost := {}
	for c in [["knife, behind", &"kitchen_knife", true, true], ["knife, noticed", &"kitchen_knife", true, false], ["bat light, behind", &"baseball_bat", false, true], ["bat light, noticed", &"baseball_bat", false, false]]:
		await _stand()
		var w := await _wield(c[1])
		inf = await _walker(1.15, true)
		inf.perception.settings = inf.perception.settings.duplicate()
		inf.perception.settings.sight_proximity = 0.0      # (so near it would feel him while the blow is drawn back)
		if !c[3]:
			inf.perception._set_state(Perception.Alert.ALERTED)
			inf.perception.awareness = 1.0
			inf.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
		var gave := [0.0]
		var see := func(_who, info): gave[0] = info.amount      # (before the part of the body it met)
		w.swing_hit.connect(see)
		await _blow(w, c[2])
		w.swing_hit.disconnect(see)
		lost[c[0]] = [gave[0], inf.is_dead]
	check(lost["knife, behind"][1] and !lost["knife, noticed"][1] and lost["bat light, noticed"][0] > 5.0 and absf(lost["bat light, behind"][0] / lost["bat light, noticed"][0] - MeleeWieldable.UNAWARE[0]) < 0.25,
		"a heavy blow with a knife from behind kills (%s), not one who has noticed him; a light one with the bat takes %.0f instead of %.0f" % [lost["knife, behind"], lost["bat light, behind"][0], lost["bat light, noticed"][0]])

	# 5. Beehive Blast with three of them on him.
	await _stand()
	await _walker(30.0, true)
	var three : Array[Infected] = []
	for x in [-1.2, 0.0, 1.3]:
		var i := pop.spawn_at(SPOT + Vector3(x, -1.0, -1.6))
		three.append(i)
	await frames(3)
	for i in three:
		i.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
	var caster := p.get_node("PowerCaster") as PowerCaster
	caster.unlock(&"beehive_blast")
	p.get_attribute("serum").set_attribute(100.0, 100.0)
	caster.cast()
	await seconds(1.1)
	var out := three.map(func(i): return Vector2(i.global_position.x - p.global_position.x, i.global_position.z - p.global_position.z).length())
	var whole := three.all(func(i): return i.health.value_current > 99.0)
	await seconds(3.0)
	var harm := 0.0
	for i in three:
		harm += i.health.value_max - maxf(i.health.value_current, 0.0)
	check(out.min() > 4.0 and whole and harm > 150.0, "three of them 1.6 m before him: thrown to %s m unhurt (%s), then the rockets take %.0f health of 300" % [out.map(func(x): return snappedf(x, 0.1)), whole, harm])

	# 6. Driving is taught.
	var l := Lessons.of(p)
	var mm := get_node("/root/MissionManager")
	var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	pop.kill_all()
	l.done().clear()
	place_player(p, XinyiSouth.CAR_POS + Vector3(-3.0, 0.3, 0), XinyiSouth.CAR_POS)
	await seconds(0.5)
	var early := l.fits(&"drive")
	for f in ["a1_fever_done", "a1_done"]:
		mm.set_flag(f, true)
	mm.start(&"a2_market")
	mm.update_objective(&"a2_market", &"camp")      # (the nurse: her marker stands without the story's directors)
	await frames(5)
	var offered := l.fits(&"drive")
	place_player(p, XinyiSouth.CAR_POS + Vector3(-3.0, 0.3, -60.0), XinyiSouth.CAR_POS)
	var no_car := l.fits(&"drive")
	var was := Lessons.enabled
	Lessons.enabled = true
	place_player(p, XinyiSouth.CAR_POS + Vector3(-3.0, 0.3, 0), XinyiSouth.CAR_POS)
	xs.car.interact(p.player_interaction_component)
	await seconds(0.4)
	var seated := l.fits(&"wheel") and !l.fits(&"walk") and l.knows(&"drive") and !l.knows(&"wheel")
	press("jump")
	await seconds(0.5)
	release("jump")
	check(!early and offered and !no_car and seated and l.knows(&"wheel"), "\"%s\" by the car with the market %s m away (not before Act 2, not without a car near); in the seat \"%s\" (%s)" % [l.text(&"drive"), 680, l.text(&"wheel"), [early, offered, no_car, seated]])
	_head().rotation.x = -0.35      # (the dashboard: the car itself)
	await frames(10)
	var hud := p.get_node(p.player_hud)
	var words : Array = hud.prompt_area.get_children().filter(func(x): return !x.is_queued_for_deletion()).map(func(x): return x.interaction_text.text)
	check(!words.has(""), "in the seat no key stands beside the crosshair without a word (%s)" % [words])
	xs.car.interact(p.player_interaction_component)
	await frames(10)
	Lessons.enabled = was

	# 7. The travel sign and a car that is gone.
	var x := get_tree().current_scene.find_children("*", "TravelExit", true, false)[0] as TravelExit
	var gone := Node3D.new()
	p.set_meta(&"in_vehicle", gone)
	gone.free()
	p.global_position = x.global_position
	var who := x.occupant()
	p.remove_meta(&"in_vehicle")
	check(who == p, "a travel sign still finds him when the vehicle he sat in is gone")
