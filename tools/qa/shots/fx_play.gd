extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 560
## WP-206 as the player sees it: a shotgun fired at an infected in Lane A, what stays, a wound's veil, near death (run with --fixed-fps 60).
## FX_HOUR. Pictures to /tmp/look/fxp_N.jpg.
var n := 1

func _shot(what: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("/tmp/look/fxp_%d.jpg" % n, 0.92)
	print("picture %d %s" % [n, what])
	n += 1

func run() -> void:
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	await open_scene("res://game/world/regions/taipei/taipei_region.tscn")
	await frames(40)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	if OS.get_environment("FX_HOUR") != "":
		var clock := get_node_or_null(^"/root/GameClock")
		if clock and clock.has_method("set_hour"):
			clock.set_hour(float(OS.get_environment("FX_HOUR")))
		get_tree().get_first_node_in_group(&"t101_lighting").call("set_time_of_day", float(OS.get_environment("FX_HOUR")))
	var p := find_player() as EFTPlayer
	p.global_position = Vector3(-39.4, 1.2, 140.0)
	p.look_at(Vector3(-46.5, 1.2, 135.5))
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"police_shotgun", 1))
	for i in p.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item).id == &"police_shotgun":
			s.inventory_item.charge_current = 5.0
			p.inventory_data.use_slot_data(i)
	var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	get_tree().current_scene.add_child(inf)
	inf.global_position = Vector3(-40.6, 0.4, 137.0)
	p.look_at(Vector3(inf.global_position.x, p.global_position.y, inf.global_position.z))
	await frames(40)
	inf.process_mode = Node.PROCESS_MODE_DISABLED
	var w := p.get_node("Neck/Head/Wieldables") as Node
	var gun : Node = null
	for c in w.get_children():
		if c is RangedWieldable and c.visible and c.get("item"):
			gun = c
	print("gun ", gun, " fires ", gun.fire() if gun else false)
	await frames(1)
	await _shot("the shot")
	inf.process_mode = Node.PROCESS_MODE_INHERIT
	await frames(9)
	await _shot("a moment later")
	Engine.time_scale = 6.0
	await frames(60)
	Engine.time_scale = 1.0
	p.get_node("Neck").rotation.x = -0.35
	await frames(2)
	await _shot("after")
	var hud := (p.find_children("*", "CombatFeedbackHUD", true, false) + p.find_children("*", "CanvasLayer", true, false)).filter(func(c): return c is CombatFeedbackHUD)[0] as CombatFeedbackHUD
	hud.show_wound(25.0)
	await frames(2)
	await _shot("a wound")
	hud._wound = 0.0
	hud.get_parent().set_process(false)
	hud.health = 0.07
	await frames(10)
	await _shot("near death")
	check(n > 1, "%d pictures" % (n - 1))
