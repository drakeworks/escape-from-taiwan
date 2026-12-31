extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## WP-215: Fed Until Friday (side_cat). Ah-Hui; the door, locked until then; the note, the General on the table, the bowl; the chair in the dark and Uncle
## Kao with a saucer at half past ten; what Zhen writes on the door; the General in a basket: both hands full, set down when a weapon is taken out, heard as
## far as a shout; Lulu's studio, where he takes the transmitter and her cat is under the desk; the radio by the chair; the General loaded where he was left.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const BEFORE := ["a1_prologue_done", "a1_home", "a1_rules_heard", "a1_fever_done", "a1_morning_done", "a1_kao", "a1_hui_met", "a1_hui_home", "a1_kao_word", "a1_kao_pills_done", "a1_rage_done", "a1_cup_seen", "a1_oil_seen",
	"a1_sleeve_seen", "a1_tower_done", "a1_radio_done", "a1_done", "a1_stool_seen", "a1_stool_new", "a2_daan_done", "a2_studio_met"]

var mm : Node
var region : TaipeiRegion
var s : SmallScenes
var p : Node3D


func _to(at: Vector3) -> void:
	p.global_position = at + Vector3(0, 1.0, 0)
	if p is CharacterBody3D:
		(p as CharacterBody3D).velocity = Vector3.ZERO


func _until(ok: Callable, seconds_ := 30.0) -> bool:
	var t0 := Time.get_ticks_msec()
	while !ok.call() and Time.get_ticks_msec() - t0 < seconds_ * 1000.0:
		s.tick(1.0)
		await frames(3)
	return ok.call()


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	StorySequence.fast = true
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	region = await wait_for_scene("TaipeiRegion", 90.0) as TaipeiRegion
	check(region != null and region.small != null, "Taipei loads")
	if region == null:
		return
	await frames(20)
	mm = get_node("/root/MissionManager")
	p = StoryKit.player(get_tree())
	s = region.small
	var c := s.stories.story(&"side_cat") as SideCat
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	for f in BEFORE:
		mm.set_flag(f, true)
	mm.complete(XinyiSouth.FIRST_MISSION, true) if mm.is_active(XinyiSouth.FIRST_MISSION) else null
	var a1 := get_tree().get_first_node_in_group(&"act1_director") as Act1Director
	a1._find_world()
	a1._place_kao()
	a1._place_people()
	a1._update_kao()
	var a2 := get_tree().get_first_node_in_group(&"act2_director") as Act2Director
	var h := s.house() as SafehouseInterior
	region.get_node("Lighting").call("set_time_of_day", 12.0)
	await frames(10)
	var door = h.doors["chou"]
	check(door.is_locked, "nobody answers at Mrs. Chou's before Ah-Hui has said a word")
	s.tick(1.0)
	check(!mm.is_active(&"side_cat"), "not before the studio")
	mm.set_flag("a2_studio_done", true)
	var since := Time.get_ticks_msec()
	while !mm.is_active(&"side_cat") and Time.get_ticks_msec() - since < 30000:      # (a new story waits while somebody else is speaking)
		s.tick(1.0)
		await frames(3)
	check(mm.is_active(&"side_cat"), "Fed Until Friday is in the journal")
	_to(h.flat_point(1.6, 3.6))
	var ok := await _until(func(): return mm.get_flag("side_cat_asked", false))
	check(ok and s.spoken.has("side_cat.01"), "that cat sang all night (%s)" % [s.spoken])
	await frames(4)
	check(!door.is_locked and c.cat != null and c.cat.pose == &"sit" and absf(c.cat.global_position.y - h.level(2) - 0.76) < 0.1, "the door is open; the General on the table")
	# --- The note, the bowl ---
	_to(h.landing_point(2) + Vector3(0.2, 0, 0))
	ok = await _until(func(): return mm.get_flag("side_cat_door", false))
	check(ok and s.spoken.has("side_cat.02"), "it isn't Friday any more")
	c.note.interact(p.player_interaction_component)
	check(p.discoveries._card_text.text.contains("The cat is fed until Friday"), "Mrs. Chou's note")
	check(c.seat == null or c.seat.collision_layer == 0, "no waiting before he has looked")
	_to(h.chou_point(2.6, 3.9))
	c.bowl.interact(p.player_interaction_component)
	await wait_until(func(): return mm.get_flag("side_cat_bowl", false), 10.0)
	check(s.spoken.has("side_cat.03"), "you're not starving")
	await frames(4)
	check(c.seat != null and c.seat.collision_layer == 3, "a chair in the dark corner")
	# --- Half past ten ---
	c.seat.interact(p.player_interaction_component)
	ok = await wait_until(func(): return mm.get_flag("side_cat_talked", false), 60.0)
	var hour := RadioSchedule.hour(get_tree())
	check(ok and mm.get_flag("side_cat_waited", false) and absf(hour - 22.5) < 0.6, "somebody comes up three floors at half past ten (%.2f)" % hour)
	check(s.spoken.slice(-7) == ["side_cat.04", "side_cat.05", "side_cat.06", "side_cat.07", "side_cat.08", "side_cat.09", "side_cat.10"], "What cat? (%s)" % [s.spoken.slice(-7)])
	var kao := s.who(&"uncle_kao")
	check(c.cat and Vector2(c.cat.global_position.x - kao.global_position.x, c.cat.global_position.z - kao.global_position.z).length() < 1.6 and absf(c.cat.global_position.y - h.level(2)) < 0.1, "he leans on Uncle Kao's leg")
	check(!s.hold_kao, "Uncle Kao goes home")
	# --- What he writes ---
	await frames(4)
	check(c.crate == null or c.crate.collision_layer == 0, "no basket before he has written")
	c._at_the_note(null)
	await frames(3)
	var box := DialogueBox.current(get_tree())
	check(box != null and box.choice_texts().size() == 2, "a pen on a string")
	if box:
		box.dialogue.choose(0)
	await wait_until(func(): return mm.get_flag("side_cat_note_safe", false), 5.0)
	await frames(4)
	check(c._written.size() == 1 and c.crate != null and c.crate.collision_layer == 3, "written under it; the shopping basket")
	# --- Both hands full of cat ---
	c.crate.interact(p.player_interaction_component)
	await frames(6)
	check(c.basket.carried() and c.basket.held != null and is_instance_valid(c.basket.held) and c.cat == null, "the General is in his hands")
	var heard := []
	NoiseSystem.noise_emitted.connect(func(e):
		if e.type == NoiseEvent.Type.VOICE:
			heard.append(e.radius))
	_to(Vector3(-44.0, SafehouseInterior.GROUND, 150.0))
	for i in 40:
		s.tick(1.0)
	check(heard.size() >= 1 and heard[0] >= 15.0, "he is heard as far as a shout (%s)" % [heard])
	StoryKit.give(get_tree(), &"golf_umbrella")
	for slot in p.inventory_data.inventory_slots:
		if slot and EFTItemData.of(slot.inventory_item) and EFTItemData.of(slot.inventory_item).id == &"golf_umbrella":
			p.player_interaction_component.change_wieldable_to(slot.inventory_item)
			break
	await wait_until(func(): return !c.basket.carried(), 8.0)
	check(c.basket.where() is Array and c.basket.lying != null, "a weapon in his hand: the basket stands at his feet (%s)" % [c.basket.where()])
	await frames(3)
	c.basket.lying.interact(p.player_interaction_component)
	await wait_until(func(): return c.basket.carried() and p.player_interaction_component.equipped_wieldable_item == null, 8.0)
	check(c.basket.carried(), "picked up again, the weapon put away")
	# --- Lulu ---
	a2._place_lulu() if a2.has_method("_place_lulu") and s.who(&"dj_lulu_room") == null else null
	var st := AnheLanes.STUDIO
	_to(Vector3(st.get_center().x, SideCat.new()._studio_floor(), st.get_center().y - 1.0))
	ok = await _until(func(): return mm.get_flag("side_cat_done", false), 60.0)
	check(ok and s.spoken.slice(-3) == ["side_cat.11", "side_cat.12", "side_cat.13"], "Well, General. You're on in five minutes. (%s)" % [s.spoken.slice(-3)])
	check(c.cat and c.cat.pose == &"loaf" and c.cat.global_position.distance_to(c._rack()) < 0.3, "asleep on the transmitter")
	check(!region.anhe.cat.visible and c.eyes != null, "two eyes under the desk")
	check(mm.is_completed(&"side_cat") and !c.basket.carried(), "done")
	# --- Afterwards ---
	region.get_node("Lighting").call("set_time_of_day", 23.0)
	s.tick(1.0)
	check(c.radio != null, "a small radio by Uncle Kao's chair, at night")
	kao.global_position = SmallScenes.KAO_DOWN + Vector3(0, 0.1, 0)
	kao.set_mode(&"Wait")
	_to(SmallScenes.KAO_DOWN + Vector3(-1.4, 0, 1.2))
	ok = await _until(func(): return s.spoken.has("side_cat.15"))
	check(ok, "it's for the news")
	check(RadioSchedule.segment(&"side_cat.14").voice == "side_cat.14", "the General is on the radio")
	Damageable.god_mode = false
	StorySequence.fast = false
