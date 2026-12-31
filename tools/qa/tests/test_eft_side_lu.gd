extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 900
## WP-215: Old Lu's Post (side_lu) and how side stories are offered (SideStories).
## - Offered when Zhen has the note and has seen the stool, not while the hospital's clock runs; in the journal, the main mission stays on the screen; the
##   next one waits twenty minutes.
## - Uncle Kao asks; the three patrol boxes; the guards' room in B2: the man in it does not turn round, the hatch, the last page; the answer in the hall:
##   put off (Escape), then the order, then (from a copy of the flags) the cap; the cap on its hook; he can cross the river.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const BEFORE := ["a1_prologue_done", "a1_home", "a1_rules_heard", "a1_fever_done", "a1_morning_done", "a1_kao", "a1_hui_met", "a1_hui_home", "a1_kao_word", "a1_kao_pills_done", "a1_rage_done", "a1_cup_seen", "a1_oil_seen",
	"a1_sleeve_seen", "t101_note_read", "a1_tower_done", "a1_radio_done", "a1_done", "a1_stool_new"]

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


func _pick(n: int) -> void:
	var box := DialogueBox.current(get_tree())
	if box == null:
		return
	if n < 0:
		box.dialogue.end()
	else:
		box.dialogue.choose(n)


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
	var lu := s.stories.story(&"side_lu") as SideLu
	check(lu != null and s.stories.story(&"side_cat") != null, "the side stories of Taipei are there")
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
	for f in BEFORE:
		mm.set_flag(f, true)
	mm.complete(XinyiSouth.FIRST_MISSION, true) if mm.is_active(XinyiSouth.FIRST_MISSION) else null
	var a1 := get_tree().get_first_node_in_group(&"act1_director") as Act1Director
	a1._find_world()
	a1._place_kao()
	a1._update_kao()
	mm.start(&"a2_daan")
	region.get_node("Lighting").call("set_time_of_day", 12.0)
	await frames(10)
	# --- When it is offered ---
	_to(Vector3(-44.0, SafehouseInterior.GROUND, 150.0))
	s.tick(1.0)
	check(mm.status(&"side_lu") != mm.Status.ACTIVE, "not before Zhen knows the note and the stool")
	mm.set_flag("a1_lu_note", true)
	mm.set_flag("a1_stool_seen", true)
	mm.set_flag("a2_power_heard", true)
	s.tick(1.0)
	check(!mm.is_active(&"side_lu"), "not while the hospital's clock is running")
	mm.set_flag("a2_hospital_out", true)
	var since := Time.get_ticks_msec()
	while !mm.is_active(&"side_lu") and Time.get_ticks_msec() - since < 30000:      # (a new story waits while somebody else is speaking)
		s.tick(1.0)
		await frames(3)
	check(mm.is_active(&"side_lu") and mm.tracked == &"a2_daan", "in the journal; the main mission stays on the screen (%s)" % mm.tracked)
	check(!s.stories.spaced(), "the next one waits")
	CogitoSceneManager.set_global(mm.FLAG_PREFIX + SideStories.CLOCK, SideStories.played(mm) + 1201.0)
	check(s.stories.spaced(), "for twenty minutes of play")
	# --- Uncle Kao asks ---
	_to(SmallScenes.KAO_DOWN + Vector3(-1.4, 0, 1.2))
	var ok := await _until(func(): return mm.get_flag("side_lu_asked", false))
	check(ok and s.spoken.slice(-3) == ["side_lu.01", "side_lu.02", "side_lu.03"], "he wants his two hundred dollars (%s)" % [s.spoken])
	# --- The rounds ---
	for n in [1, 2, 3]:
		var at := SideLu.box_place(n)   # (on 89F the core has another shape: wherever it hangs, one can get at it)
		_to(at[0] + at[1] * 1.0 - Vector3(0, 1.45, 0))
		await wait_until(func(): return lu.boxes.has(n) and is_instance_valid(lu.boxes[n]), 40.0)
		check(lu.boxes.has(n) and is_instance_valid(lu.boxes[n]), "patrol box %d hangs there" % n)
		if !lu.boxes.has(n):
			continue
		await frames(10)
		at[1] = -((lu.boxes[n] as Node3D).get_child(-1) as Node3D).position.normalized()
		print("BOX ", n, " at ", lu.boxes[n].global_position, " looks ", at[1])
		_to(lu.boxes[n].global_position + at[1] * 1.0 - Vector3(0, 1.45, 0))
		await frames(3)
		var q := PhysicsRayQueryParameters3D.create(lu.boxes[n].global_position + at[1] * 1.2, lu.boxes[n].global_position, 3)
		var hit := region.get_world_3d().direct_space_state.intersect_ray(q)
		check(!hit.is_empty() and hit.collider == lu.boxes[n], "box %d can be reached (%s)" % [n, hit.get("collider")])
		q = PhysicsRayQueryParameters3D.create(lu.boxes[n].global_position, lu.boxes[n].global_position - at[1] * 0.3, 1, [lu.boxes[n].get_rid()])
		check(!p.get_world_3d().direct_space_state.intersect_ray(q).is_empty(), "box %d hangs on a wall" % n)
		lu.boxes[n].interact(p.player_interaction_component)
		check(p.discoveries.is_card_open() and p.discoveries._card_text.text == SideLu.CARDS[n], "its card: %s" % SideLu.CARDS[n])
		await wait_until(func(): return mm.get_flag("side_lu_box_%d" % n, false), 10.0)
		check(mm.get_flag("side_lu_box_%d" % n, false), "signed %d" % n)
	check(s.spoken.count("side_lu.04") == 1 and s.spoken.has("side_lu.05"), "he signed it, all of it; the last from the inside (%s)" % [s.spoken.slice(-4)])
	# --- The guards' room ---
	var front := Vector3(SideLu.ROOM.get_center().x + 0.43, T101Spec.elevation(-2), SideLu.ROOM.end.y + 1.0)
	check(lu.hatch == null, "the hatch says nothing yet")
	_to(front)
	ok = await _until(func(): return mm.get_flag("side_lu_called", false))
	check(ok and s.spoken.has("side_lu.06"), "Mr. Lu?")
	check(is_instance_valid(lu.lu) and lu.lu.current_clip() != "" and absf(lu.lu.global_rotation.y) < 0.01, "he sits very straight, with his back to the glass (%s)" % (lu.lu.current_clip() if is_instance_valid(lu.lu) else "nobody"))
	await frames(6)
	check(lu.hatch != null and is_instance_valid(lu.hatch), "the hatch for the keys")
	if lu.hatch:
		lu.hatch.interact(p.player_interaction_component)
	await wait_until(func(): return s.spoken.has("side_lu.07"), 10.0)
	check(mm.get_flag("side_lu_found", false) and StoryKit.count(get_tree(), &"guard_cap") == 1 and p.discoveries._card_text.text.contains("nobody to hand over to"), "the last page, the cap, the envelope")
	await frames(2)
	check(Discoveries.is_found(get_tree(), &"n_lu_book") or Discoveries.refresh(get_tree()).has(&"n_lu_book"), "in the journal too")
	# --- The answer ---
	await wait_until(func(): return !lu._speaking, 10.0)
	_to(SmallScenes.KAO_DOWN + Vector3(-1.4, 0, 1.2))
	ok = await _until(func(): return DialogueBox.current(get_tree()) != null)
	check(ok and s.spoken.slice(-3) == ["side_lu.08", "side_lu.09", "side_lu.10"], "from which side? (%s)" % [s.spoken.slice(-3)])
	_pick(-1)
	await wait_until(func(): return s.current == &"", 10.0)
	check(!mm.get_flag("side_lu_done", false), "put off")
	for i in 6:
		s.tick(1.0)
		await frames(2)
	check(DialogueBox.current(get_tree()) == null, "he does not ask again at once")
	_to(Vector3(-44.0, SafehouseInterior.GROUND, 150.0))
	s.tick(1.0)
	_to(SmallScenes.KAO_DOWN + Vector3(-1.4, 0, 1.2))
	ok = await _until(func(): return DialogueBox.current(get_tree()) != null)
	check(ok and s.spoken.count("side_lu.08") == 1, "asked again, without telling it all again")
	mm.set_flag("a2_done", true)
	_pick(0)
	ok = await _until(func(): return mm.get_flag("side_lu_done", false))
	check(ok and mm.get_flag("side_lu_order", false) and s.spoken.slice(-4) == ["side_lu.11", "side_lu.12", "side_lu.13", "side_lu.14"], "the order: So. I'm relieved. (%s)" % [s.spoken.slice(-4)])
	await frames(4)
	check(mm.is_completed(&"side_lu") and mm.get_flag("a2_kao_left", false), "done; and after act 2 he leaves his building now")
	check(lu.cap != null and lu.cap.get_meta(&"as") == "cap_paper" and StoryKit.count(get_tree(), &"guard_cap") == 0, "the cap by the letter boxes, the paper under it")
	mm.set_flag("side_lu_order", false)
	await frames(4)
	check(lu.cap != null and lu.cap.get_meta(&"as") == "cap_hook", "without the order: only the cap")
	Damageable.god_mode = false
	StorySequence.fast = false
