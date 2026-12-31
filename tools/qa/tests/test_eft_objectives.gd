extends "res://tools/qa/test_case.gd"
## WP-039: objective types and mission HUD. Each type completes from its game event: carrying items
## (inventory signal), entering an ObjectiveArea, interacting with an ObjectiveTarget (real interaction
## dispatch), the player's infected kills inside an area, entering the safehouse (also at once when a
## sequential mission reaches it inside). The HUD lists the tracked mission with progress and shows a
## toggleable marker. Watchers come back after loading a save.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const FIXTURES := "res://tools/qa/fixtures/missions"
const AREA_POS := Vector3(-40.5, 1.5, 128.0)
const KILL_POS := Vector3(-40.0, 1.0, 112.0)
var SLOT := "qa_eft_objectives_%d" % OS.get_process_id()   # parallel stress runs must not share a slot

var p : EFTPlayer
var mm : Node
var tracker : MissionTracker


func _put(pos: Vector3, look: Vector3) -> void:
	place_player(p, pos, look)
	await frames(4)


func _area(id: StringName, pos: Vector3, size: Vector3) -> ObjectiveArea:
	var a := ObjectiveArea.new()
	a.area_id = id
	a.size = size
	get_tree().current_scene.add_child(a)
	a.global_position = pos
	return a


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	p = find_player() as EFTPlayer
	mm = get_node("/root/MissionManager")
	tracker = p.get_node("MissionTracker") as MissionTracker
	p.get_node("SurvivalNeeds").enabled = false
	mm._scan(FIXTURES)
	var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) as XinyiSouth
	var sh := xs.safehouse
	var outside := Vector3(-40.5, 1.2, 140.0)
	await _put(outside, outside + Vector3(0, 0, -10))
	check(tracker != null and !tracker._panel.visible, "the player has a mission tracker, hidden while no mission is active")

	# Collect: follows the inventory.
	mm.start(&"qa_obj_collect")
	var inv := p.inventory_data
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"bottled_water", 1))
	await frames(2)
	var lines := tracker.objective_lines()
	var p1 : int = mm.progress(&"qa_obj_collect", &"water")
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"bottled_water", 1))
	await frames(2)
	check(p1 == 1 and lines.size() == 1 and lines[0].ends_with("1/2") and tracker._title.text == "QA Collect" and mm.is_completed(&"qa_obj_collect"),
		"collect: picking up water counts (1/2 on the HUD %s), the second bottle completes it" % [lines])

	# Reach an area; HUD marker and its toggle.
	var area := _area(&"qa_area", AREA_POS, Vector3(4, 3, 4))
	mm.start(&"qa_obj_reach")
	await frames(3)
	var marker_on := tracker.marker_visible() and tracker._marker_target == area
	var ev := InputEventKey.new()   # the K key, through the viewport like a real key press
	ev.physical_keycode = KEY_K
	ev.keycode = KEY_K
	ev.pressed = true
	send(ev)
	await frames(3)
	var marker_off := !tracker.marker_visible()
	send(ev)
	await frames(3)
	check(marker_on and marker_off and tracker.marker_visible(), "the HUD marks the area of the current objective; K hides and shows the marker")
	await _put(AREA_POS + Vector3(0, -0.3, 0), AREA_POS + Vector3(0, 0, -10))
	await wait_until(func(): return mm.is_completed(&"qa_obj_reach"), 3.0)
	check(mm.is_completed(&"qa_obj_reach"), "reach: walking into the ObjectiveArea completes it")

	# Interact through the real interaction dispatch.
	var target := ObjectiveTarget.new()
	target.target_id = &"qa_bolt"
	sh.lock.add_child(target)
	mm.start(&"qa_obj_interact")
	var lock_pos := sh.lock.global_position
	var inside := sh.safe_zone.global_position - lock_pos
	inside.y = 0.0
	var stand := lock_pos + inside.normalized() * 0.9
	stand.y = sh.START.y
	await _put(stand, lock_pos)
	await seconds(0.5)
	# WP-136 put the shoe cabinet by the front door: the capsule may be pushed off the stand spot, so turn
	# to the bolt again from wherever it settled.
	var settled := p.global_position
	await _put(settled, Vector3(lock_pos.x, settled.y, lock_pos.z))
	var head := p.get_node("Neck/Head") as Node3D
	var eyes := (p.get_node("Neck/Head/Eyes/Camera") as Node3D).global_position
	head.rotation.x = -atan2(eyes.y - lock_pos.y, Vector2(eyes.x - lock_pos.x, eyes.z - lock_pos.z).length())
	await frames(4)
	var pic := p.player_interaction_component
	var aimed : bool = pic.interaction_raycast.is_colliding() and pic.interaction_raycast.get_collider() == sh.lock
	pic._dispatch_interaction("interact")
	await frames(2)
	var hit = pic.interaction_raycast.get_collider() if pic.interaction_raycast.is_colliding() else null
	check(aimed and mm.is_completed(&"qa_obj_interact") and sh.doors["flat"].is_locked, "interact: using the bolt (aimed at it, real dispatch) completes it (aimed at %s, stand %s)" % [hit.name if hit else "nothing", stand])
	pic._dispatch_interaction("interact")   # unbolt again
	head.rotation.x = 0.0

	# Kill infected inside an area; other kills do not count.
	var pop := PopulationManager.find(get_tree())
	var map : RID = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	await _put(outside, outside + Vector3(0, 0, -10))
	_area(&"qa_kill_area", KILL_POS, Vector3(12, 4, 12))
	mm.start(&"qa_obj_kill")
	var in1 := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, KILL_POS + Vector3(0, -0.7, 0)))
	var in2 := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, KILL_POS + Vector3(-1.5, -0.7, 2)))
	var in3 := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, KILL_POS + Vector3(1.5, -0.7, -2)))
	var out1 := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, Vector3(-40.0, 0.3, 92.0)))
	await frames(5)
	in3.damageable.apply_damage(DamageInfo.new(10000.0, DamageInfo.Type.ENVIRONMENTAL))       # not the player
	out1.damageable.apply_damage(DamageInfo.new(10000.0, DamageInfo.Type.BLUNT, p))          # outside the area
	await frames(2)
	var not_counted : int = mm.progress(&"qa_obj_kill", &"kill")
	in1.damageable.apply_damage(DamageInfo.new(10000.0, DamageInfo.Type.BLUNT, p))
	await frames(2)
	var hud_kill := tracker.objective_lines()
	in2.damageable.apply_damage(DamageInfo.new(10000.0, DamageInfo.Type.SHARP, p))
	await frames(2)
	check(not_counted == 0 and hud_kill.size() == 1 and hud_kill[0].ends_with("1/2") and mm.is_completed(&"qa_obj_kill"),
		"kill: only the player's kills inside the area count (other kills 0, then 1/2, then done)")
	pop.kill_all()

	# Sequential: reach, then return to the safehouse (the HUD shows one step at a time).
	mm.start(&"qa_obj_trip")
	await frames(2)
	var step1 := tracker.objective_lines()
	await _put(AREA_POS + Vector3(0, -0.3, 0), AREA_POS + Vector3(0, 0, -10))
	await wait_until(func(): return mm.is_objective_done(&"qa_obj_trip", &"go"), 3.0)
	await frames(2)
	var step2 := tracker.objective_lines()
	var back_open : bool = mm.is_active(&"qa_obj_trip") and tracker._marker_target == sh.safe_zone
	await _put(sh.START, sh.START + Vector3(1, 0, 0))
	await wait_until(func(): return mm.is_completed(&"qa_obj_trip"), 3.0)
	check(step1.size() == 1 and step2.size() == 2 and back_open and mm.is_completed(&"qa_obj_trip"),
		"return: after the area step the safehouse is marked, entering it completes the mission %s" % [step2])

	# A sequential mission that reaches "be in the safehouse" while the player is inside completes at once.
	mm.start(&"qa_obj_home")
	mm.update_objective(&"qa_obj_home", &"note", 1)
	check(mm.is_completed(&"qa_obj_home") and !tracker._panel.visible, "return: already inside when the step opens counts at once; the tracker hides with no mission left")

	# Watchers survive save/load.
	await _put(outside, outside + Vector3(0, 0, -10))
	mm.state.erase(&"qa_obj_collect")
	for s in inv.inventory_slots.size():
		var sl : InventorySlotPD = inv.inventory_slots[s]
		if sl and EFTItemData.of(sl.inventory_item) and EFTItemData.of(sl.inventory_item).id == &"bottled_water":
			inv.inventory_slots[s] = null
	inv.inventory_updated.emit(inv)
	mm.start(&"qa_obj_collect")
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func(): return mm.is_active(&"qa_obj_collect") and mm._watchers.has(&"qa_obj_collect"), 30.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(10)
	p = find_player() as EFTPlayer
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"bottled_water", 2))
	await frames(2)
	check(mm.is_completed(&"qa_obj_collect"), "after loading, the collect objective still listens and completes")
	CogitoSceneManager.delete_save_slot(SLOT)
	Damageable.god_mode = false
