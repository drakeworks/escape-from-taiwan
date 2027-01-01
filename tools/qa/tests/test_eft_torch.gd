extends "res://tools/qa/test_case.gd"
## WP-246 (D-313, KI-118): the torch. None at first; the one on the flat's wall goes to the bag's Light place; T, and Y with nothing to carry in front,
## switch it; off while driving, when taken off, and as it was after a load. In the dark the infected see its light from further off, furthest those who look
## into it, and one it falls on from behind turns round; by day it changes nothing. His hands stay out of the beam.
## QA_TIMEOUT: 240
## QA_ARGS: --fixed-fps 60

var p : EFTPlayer
var torch : Torch
var inf : Infected
var per : Perception


func _floor() -> void:
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(200, 1, 200)
	cs.shape = bs
	b.position.y = -0.5
	b.add_child(cs)
	add_child(b)


func _pad_y(down: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = JOY_BUTTON_Y
	e.pressed = down
	send(e)


func _press_y() -> void:
	_pad_y(true)
	await frames(2)
	_pad_y(false)
	await frames(2)


## Seconds until the infected at [param from] m before him is alerted; 99 when never in [param limit]. [param his_way]: where Zhen looks (his yaw: 0 away from it, PI at it).
func _until_alerted(metres: float, lit: bool, at_it: bool, limit := 8.0) -> float:
	torch.switch(lit)
	inf.global_position = Vector3(0, 0.05, metres)
	inf.facing_node.rotation.y = 0.0      # looks to him (-Z)
	place_player(p, Vector3(0, 0.9, 0), Vector3(0, 1.3, metres if at_it else -metres))
	await frames(4)
	per.reset()
	var t := 0.0
	while t < limit:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		if per.state == Perception.Alert.ALERTED:
			return t
	return 99.0


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	_floor()
	p = (load("res://game/player/eft_player.tscn") as PackedScene).instantiate() as EFTPlayer
	p.position = Vector3(0, 0.9, 0)
	add_child(p)
	await seconds(0.6)
	torch = Torch.of(p)
	var hints : Array[String] = []
	p.player_interaction_component.hint_prompt.connect(func(_i, t): hints.append(t))

	# None
	await tap("flashlight")
	check(torch != null and !torch.on and !torch.beam.visible and hints.has("You have no torch."), "without a torch the key says so and lights nothing (%s)" % [hints])

	# The one on the wall
	var mm := get_node(^"/root/MissionManager")
	mm.set_flag("torch_test", false)
	var hook := TorchHook.put(self, "test", Vector3(0, 1.5, -2.0), 0.0)
	await seconds(1.0)
	place_player(p, Vector3(0, 0.9, -0.6), hook.global_position)
	await frames(10)
	check(hints.has("There is a torch on the wall."), "who comes by without one is told that it hangs there")
	check(p.player_interaction_component.interactable == hook and hook.interaction_text == "Take the torch", "it can be looked at and asks to be taken (%s)" % [p.player_interaction_component.interactable])
	hints.clear()
	await tap("interact")
	var worn := Torch.worn(p)
	check(worn != null and EFTItemData.of(worn).id == &"torch" and !hook.look.visible and hook.collision_layer == 0 and mm.get_flag("torch_test", false), "taken, it is worn in the Light place and gone from the wall")
	check(hints.size() == 1 and hints[0].contains(InputLabels.label(&"flashlight")), "and he is told the key (%s)" % [hints])
	check(p.equipment.data.get_item(&"light") == worn and EquipmentPD.slot_for_item(worn) == &"light" and !Torch.give(p), "the bag shows it under Light; a second one is not given")
	mm.set_flag("torch_test", false)
	var n := 0
	for s in p.inventory_data.inventory_slots:
		n += int(s != null and s.inventory_item == worn)
	hook.interact(null)
	check(n == 0 and !mm.get_flag("torch_test", false), "who has one leaves the next on its wall")
	hook.queue_free()
	await frames(2)

	# The key
	place_player(p, Vector3(0, 0.9, 0), Vector3(0, 1.6, -10))
	await tap("flashlight")
	var lit := torch.on and torch.beam.visible and torch.near.visible
	var cam := get_viewport().get_camera_3d()
	await seconds(0.5)
	var off := rad_to_deg((-torch.global_transform.basis.z).angle_to(-cam.global_transform.basis.z))
	check(lit and off < 1.0 and torch.global_position.distance_to(cam.global_position) < 0.4, "T switches it on, and it points where he looks (%.2f degrees off)" % off)
	p.rotate_y(PI * 0.5)
	await get_tree().process_frame
	await get_tree().process_frame
	var behind := rad_to_deg((-torch.global_transform.basis.z).angle_to(-cam.global_transform.basis.z))
	await seconds(0.5)
	off = rad_to_deg((-torch.global_transform.basis.z).angle_to(-cam.global_transform.basis.z))
	check(behind > 5.0 and behind < 89.0 and off < 1.0, "turned quickly it follows a breath behind (%.0f degrees, then %.2f)" % [behind, off])
	await tap("flashlight")
	check(!torch.on and !torch.beam.visible, "and off")

	# The gamepad's Y
	await _press_y()
	check(torch.on, "Y switches it when nothing in front wants that button")
	var door := StaticBody3D.new()
	door.set_script(load("res://game/world/regions/taipei/t101_prop.gd"))
	var dcs := CollisionShape3D.new()
	dcs.shape = BoxShape3D.new()
	door.add_child(dcs)
	var act := (load("res://framework/interaction/components/BasicInteraction.tscn") as PackedScene).instantiate()
	act.input_map_action = "interact2"
	door.add_child(act)
	add_child(door)
	var pushed := [0]
	door.set("action", func(_pic): pushed[0] += 1)
	place_player(p, Vector3(0, 0.9, 0), Vector3(0, 1.3, -1.6))
	door.global_position = Vector3(0, 1.3, -1.8)
	await frames(10)
	await _press_y()
	check(torch.on and pushed[0] == 1, "in front of something that takes Y, that is used and the torch stays as it is (used %d)" % pushed[0])
	await tap("flashlight")
	check(!torch.on and pushed[0] == 1, "while T always means the torch")
	door.queue_free()
	await frames(2)

	# When it does not burn
	torch.switch(true)
	p.set_meta(&"in_vehicle", true)
	await frames(2)
	var driving := torch.burning() or torch.beam.visible
	await tap("flashlight")
	p.remove_meta(&"in_vehicle")
	await frames(2)
	check(!driving and torch.on and torch.beam.visible, "it does not burn while he drives and does again when he gets out")
	var saved : Variant = p.equipment.get_save_data()
	torch.switch(false)
	p.equipment.apply_save_data(saved)
	await frames(2)
	check(torch.on and torch.beam.visible and saved["torch_on"], "a load brings it back as it was: on")
	torch.switch(false)
	saved = p.equipment.get_save_data()
	torch.switch(true)
	p.equipment.apply_save_data(saved)
	check(!torch.on, "or off")
	torch.switch(true)
	p.equipment.unequip(&"light")
	await frames(2)
	check(!torch.on and !torch.beam.visible and Torch.worn(p) == null and Torch.has(p), "put in the bag it goes out")
	await tap("flashlight")
	check(torch.on and Torch.worn(p) != null, "and the key clips it on again")

	var old := {"data": EquipmentPD.new(), "charges": {}}      # as saves were before
	var was = mm.get_flag("a1_fever_done", false)
	mm.set_flag("a1_fever_done", false)
	p.equipment.apply_save_data(old)
	await frames(2)
	var early := Torch.has(p)
	mm.set_flag("a1_fever_done", true)
	p.equipment.apply_save_data(old)
	await frames(2)
	check(!early and Torch.worn(p) != null and mm.get_flag("torch_flat", false), "a game saved before there was one: he has it if he is past the first morning, else it hangs on the wall")
	mm.set_flag("a1_fever_done", was)
	mm.set_flag("torch_flat", false)
	torch.switch(true)

	# His hands
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"baseball_bat", 1))
	for i in p.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item).id == &"baseball_bat":
			p.inventory_data.use_slot_data(i)
			break
	await seconds(1.5)
	var burnt := []
	var all := 0
	for g : GeometryInstance3D in p.get_node(^"Neck").find_children("*", "GeometryInstance3D", true, false):
		all += 1
		if g.layers & torch.beam.light_cull_mask & 0xFFF != 0:
			burnt.append(g.name)
	check(all > 10 and burnt.is_empty(), "his arms and what they hold are out of the beam, one drawn after it was lit too (%d parts; in it: %s)" % [all, burnt])

	# Who sees it
	inf = (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	inf.settings = (load("res://game/characters/infected/walker.tres") as InfectedSettings).duplicate()
	add_child(inf)
	await seconds(0.5)
	inf.get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED
	inf.stop()
	per = inf.perception
	per.light_override = 0.0
	var table := {}
	for d in [5.0, 10.0, 15.0, 22.0, 27.0, 33.0]:
		table[d] = [await _until_alerted(d, false, false), await _until_alerted(d, true, false), await _until_alerted(d, true, true)]
		print("TORCH %4.0f m, at night: seen after %.1f s without, %.1f s with it, %.1f s looking into it" % [d, table[d][0], table[d][1], table[d][2]])
	check(table[5.0][0] < 8.0 and table[10.0][0] > 1.8 * table[10.0][1] and table[15.0][0] > 2.0 * table[15.0][1], "in the dark its light gives him away at least twice as fast (10 m: %.1f and %.1f s)" % [table[10.0][0], table[10.0][1]])
	check(table[22.0][0] == 99.0 and table[22.0][1] < 8.0 and table[27.0][1] < 8.0, "and from where nobody would see him without (22 m: %.1f s, 27 m: %.1f s)" % [table[22.0][1], table[27.0][1]])
	check(table[33.0][1] == 99.0 and table[33.0][2] < 8.0, "who looks into the beam sees it from furthest (33 m: %.1f s)" % table[33.0][2])
	per.light_override = -1.0
	T101Lighting.underground = 1.0
	var below := per.light_level()
	T101Lighting.underground = 0.0
	check(below == 0.0 and per.light_level() == 1.0, "deep below the street it is night at any hour")
	per.light_override = 1.0
	var day := [await _until_alerted(15.0, false, false), await _until_alerted(15.0, true, false), await _until_alerted(22.0, true, true, 3.0)]
	check(absf(day[0] - day[1]) < 0.25 and day[2] == 99.0, "by day it changes nothing (15 m: %.1f and %.1f s; 22 m not seen)" % [day[0], day[1]])

	# From behind
	per.light_override = 0.0
	var turned := {}
	for c in [["off", false, 8.0], ["on", true, 8.0], ["far", true, 16.0]]:
		torch.switch(c[1])
		inf.global_position = Vector3(0, 0.05, -float(c[2]))
		inf.facing_node.rotation.y = 0.0      # its back to him
		place_player(p, Vector3(0, 0.9, 0), Vector3(0, 1.3, -float(c[2])))
		await frames(4)
		per.reset()
		await seconds(4.0)
		turned[c[0]] = [per.state, per.has_investigate, per.investigate_target.distance_to(p.global_position) if per.has_investigate else -1.0]
	check(turned["off"][0] == Perception.Alert.CALM and turned["far"][0] == Perception.Alert.CALM, "a back in the dark notices nothing, nor one 16 m off (%s)" % [turned])
	check(turned["on"][0] == Perception.Alert.SUSPICIOUS and turned["on"][1] and turned["on"][2] < 1.0, "the beam on its back from 8 m: it knows that somebody is there and where, no more")
