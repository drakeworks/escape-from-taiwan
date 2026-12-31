extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## WP-212 stage 3: the night in the terminal's infirmary (NightDuty, mission a4_papers; D-285).
## - Before Ho has sent him nobody wants anything; then Maya says what she needs, once. Without the kits and the petrol
##   nothing is taken; with them both are, and the lamps stand still.
## - Back at Maya: bed nine. If the bands were let aboard, she says whose fault that is. Sitting down: Mei-hui's stops, the choice
##   (Escape only asks again), the morning, Colonel Ho, the papers; the player, the camera and the screen are his own again.
## - Both answers. A load before the night: everything stands where it did. After it: the bed is made, nothing begins again.
## - What is said comes from her bed, and she does not turn round in it.

const SCENE := "res://game/world/regions/keelung/keelung_region.tscn"
const DONE := ["a1_done", "a2_done", "a2_maya_joined", "a3_blue_band", "a3_road_seen", "a3_road_harbour", "a3_road_done", "a3_keelung_reached",
	"a3_ho_met", "a3_ho_pass", "a3_wu_met", "a3_wu_told", "a3_berth_seen", "a3_authority_done", "a3_fei_met", "a3_kuan_told", "a3_victor_met", "a3_victor_escaped", "a3_crew_done",
	"a3_ho_announce", "a3_line_decided", "a3_line_done", "a3_fei_price", "a3_done"]

var mm : Node


func _load(flags: Array) -> Act3Keelung:
	CogitoSceneManager.start_new_game(SCENE)
	var before := _scene_id()
	await wait_until(func(): return _scene_id() != before, 90.0)
	await wait_for_scene("KeelungRegion", 90.0)
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	for fl in flags:
		mm.set_flag(fl, true)
	var d := get_tree().get_first_node_in_group(&"act3_keelung") as Act3Keelung
	d.evaluate()
	await wait_until(func(): return d.stage != "", 15.0)
	await seconds(1.0)
	return d


func _by(n: Node3D) -> void:
	place_player(StoryKit.player(get_tree()), n.global_position + Vector3(1.4, 0.3, -1.2), n.global_position + Vector3(0, 1.4, 0))
	await seconds(0.8)


## The night, from the stool to the papers; [param pick] is the answer to Maya. Returns true once it is over.
func _night(d: Act3Keelung, pick: int) -> bool:
	d.night.sit()
	var asked := [0]
	return await wait_until(func():
		if d.line.box and is_instance_valid(d.line.box):
			asked[0] += 1
			if asked[0] == 1:
				d.line.box.dialogue.end()   # Escape: asked again
			else:
				d.line.box.dialogue.choose(pick)
		return mm.get_flag("a4_night_done", false), 40.0)


func run() -> void:
	LastNight.auto = false
	mm = get_node("/root/MissionManager")
	var f := get_node("/root/Factions")
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	var d := await _load(DONE + ["a3_line_ho"])
	var nd := d.night
	var p := StoryKit.player(get_tree())
	check(nd != null and nd.stage == "waiting" and nd.maya.display_name == "Maya" and nd.mei != null and String(nd.bed.interaction_text) == "Bed nine", "the infirmary: Maya, nine beds, somebody in the ninth")
	StoryKit.give(get_tree(), &"first_aid_kit", 2)
	StoryKit.give(get_tree(), &"fuel_can", 1)
	await _by(nd.maya)
	nd.give_kits()
	nd.give_fuel()
	nd.sit()
	await seconds(0.5)
	check(!mm.get_flag("a4_maya_met", false) and !mm.get_flag("a4_ho_medicine", false) and !mm.get_flag("a4_ho_fuel", false) and nd.stage == "waiting", "before Ho has sent him: nothing is asked and nothing taken")
	d.check()
	await wait_until(func(): return mm.get_flag("a4_ho_asked", false), 10.0)
	await wait_until(func(): return mm.get_flag("a4_maya_met", false), 10.0)
	check(nd.spoken.count("a4_night.maya_1") == 1 and nd.spoken.has("a4_night.maya_2") and String(nd.cart.interaction_text).begins_with("Give Maya"), "Maya says what she needs")
	StoryKit.take(get_tree(), &"first_aid_kit", 1)
	StoryKit.take(get_tree(), &"fuel_can", 1)
	nd.give_kits()
	nd.give_fuel()
	var none : bool = !mm.get_flag("a4_ho_medicine", false) and !mm.get_flag("a4_ho_fuel", false) and StoryKit.count(get_tree(), &"first_aid_kit") == 1
	StoryKit.give(get_tree(), &"first_aid_kit", 1)
	nd.give_kits()
	StoryKit.give(get_tree(), &"fuel_can", 1)
	var dim := nd.lamps[0].light_energy < float(nd.lamps[0].get_meta(&"full")) * 0.95
	nd.give_fuel()
	await frames(3)
	check(none and dim and mm.get_flag("a4_ho_medicine", false) and mm.get_flag("a4_ho_fuel", false) and StoryKit.count(get_tree(), &"first_aid_kit") == 0
			and StoryKit.count(get_tree(), &"fuel_can") == 0 and is_equal_approx(nd.lamps[0].light_energy, float(nd.lamps[0].get_meta(&"full"))),
		"one kit is not two; then both are taken, the petrol too, and the lamps stop trembling")
	await wait_until(func(): return mm.get_flag("a4_night_ready", false), 12.0)
	check(nd.spoken.has("a4_night.maya_5") and nd.spoken.has("a4_night.maya_6") and !nd.spoken.has("a4_night.maya_nobody") and String(nd.bed.interaction_text).begins_with("Sit down"), "bed nine: she wants somebody to sit")
	var lies := nd.mei.global_transform
	var a0 : int = f.standing(&"port_authority")
	var over := await _night(d, 0)
	await seconds(0.6)
	var all := true
	for id in ["mei_1", "mei_2", "mei_3", "mei_4", "mei_5", "mei_6", "zhen_4", "maya_7", "zhen_5", "maya_8", "ho_3", "zhen_7", "ho_4", "ho_5"]:
		all = all and nd.spoken.has("a4_night." + id)
	check(over and all and mm.get_flag("a4_night_stayed", false) and !mm.get_flag("a4_night_out", false), "the night: every stop but the last, the answer (asked again after Escape), the morning")
	check(mm.get_flag("a4_ship_papers", false) and mm.is_completed(Act3Keelung.PAPERS_MISSION) and f.standing(&"port_authority") == a0 + 15 and nd.mei == null, "Colonel Ho writes the papers; the mission is done, +15")
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	var hud := p.get_node_or_null(p.player_hud) as CanvasItem
	check(!p.is_movement_paused and p.visible and (hud == null or hud.visible) and nd.cam == null and get_viewport().get_camera_3d() != null and p.is_ancestor_of(get_viewport().get_camera_3d())
			and get_tree().get_nodes_in_group(&"quiet_scene").is_empty() and env.time_of_day > 6.0 and env.time_of_day < 8.0, "it is morning, and his feet, his eyes and his screen are his own")
	check(absf(lies.basis.y.y) < 0.1 and lies.basis.y.z < -0.9, "she lay on her back, her head on the pillow")
	nd.sit()
	await frames(5)
	check(nd.stage == "done", "the made bed is only looked at")

	# A load before the night, when nobody had said anything about the bands; he goes out.
	d = await _load(DONE + ["a3_line_nobody", "a4_ho_asked", "a4_maya_met", "a4_ho_medicine"])
	nd = d.night
	check(String(nd.cart.interaction_text) == "The nurse's trolley" and String(nd.genset.interaction_text).begins_with("Fill"), "a load: the kits are there, the petrol is not")
	StoryKit.give(get_tree(), &"fuel_can", 1)
	nd.give_fuel()
	await _by(nd.maya)
	await wait_until(func(): return mm.get_flag("a4_night_ready", false), 12.0)
	var blamed := nd.spoken.has("a4_night.maya_nobody")
	over = await _night(d, 1)
	check(blamed and over and mm.get_flag("a4_night_out", false) and !mm.get_flag("a4_night_stayed", false) and nd.spoken.has("a4_night.zhen_6"), "nobody was told: she says so; and he may go out")

	d = await _load(DONE + ["a3_line_ho", "a4_ho_asked", "a4_maya_met", "a4_ho_medicine", "a4_ho_fuel", "a4_night_ready", "a4_night_done", "a4_night_stayed", "a4_ship_papers", "a4_papers_done"])
	check(d.night == null and !mm.is_active(Act3Keelung.PAPERS_MISSION), "a load after it: nothing begins again")
	StorySequence.fast = false
	Damageable.god_mode = false
	LastNight.auto = true
