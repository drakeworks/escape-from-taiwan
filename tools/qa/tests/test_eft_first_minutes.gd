extends "res://tools/qa/test_case.gd"
## WP-247 (D-314, KI-122, KI-127): the first ten minutes.
## - A new game asks how hard it should be; Escape goes back.
## - A robot that does only what the tracker and the line on the screen say, with real keys, serves Mr. Wu within 15 seconds of the start and wins the first fight.
## - Zhen looks at Mr. Wu, in full health; hunger and thirst stand still and have no bar, nor has serum; the big umbrella is in his hand when it is needed.
## - Auntie Hui and the porter come into the shop; the porter gets up as himself; the others reach the back room.
## - Who does nothing at all gets through the shift just the same, and the porter finds him behind the counter.
## QA_TIMEOUT: 420
## QA_ARGS: --fixed-fps 60

const PROLOGUE := "res://game/story/prologue/famiway_prologue.tscn"

var p : EFTPlayer
var pro : FamiWayPrologue
var l : Lessons
var mm : Node
var s := 0.0
var lines := []
var steps := {}


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	mm = get_node("/root/MissionManager")
	await _asks()
	await _robot()
	await _nobody()


func _asks() -> void:
	var acc := get_node("/root/Accessibility")
	acc.path = "user://first_minutes_test.cfg"
	var menu := load("res://game/menus/eft_main_menu.tscn").instantiate() as EFTMainMenu
	add_child(menu)
	await frames(5)
	var slots := menu.find_child("MainMenu_SaveSlotManager", true, false)
	check(slots != null and (slots.before_new_game as Callable).is_valid(), "the slots ask before a new game")
	var begun := [0]
	menu.ask_how_hard(func(): begun[0] += 1)
	await frames(3)
	var ask := AskPanel.current(get_tree())
	var f := get_viewport().gui_get_focus_owner() as Button
	check(ask != null and f != null and f.text == "Normal", "how hard should it be? Normal is chosen to begin with (%s)" % (f.text if f else "nothing"))
	await tap("ui_cancel")
	check(AskPanel.current(get_tree()) == null and begun[0] == 0 and acc.difficulty == "normal", "Escape goes back and starts nothing")
	menu.ask_how_hard(func(): begun[0] += 1)
	await frames(3)
	(AskPanel.current(get_tree()).find_child("Answer0", true, false) as Button).pressed.emit()
	await frames(2)
	check(begun[0] == 1 and acc.difficulty == "easy", "easy: and the game begins")
	acc.set_option("difficulty", "normal")
	menu.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://first_minutes_test.cfg"))
	await frames(3)


func _open() -> void:
	mm.reset()
	if is_instance_valid(pro):      # (the one before stands still and has another name until the new one is there)
		pro.name = "Old"
		pro.process_mode = Node.PROCESS_MODE_DISABLED
	CogitoSceneManager.start_new_game(PROLOGUE)
	pro = await wait_for_scene("FamiWayPrologue", 60.0) as FamiWayPrologue
	await frames(5)
	p = StoryKit.player(get_tree()) as EFTPlayer
	l = Lessons.of(p)


func _value(a: String) -> float:
	return (p.get_attribute(a) as CogitoAttribute).value_current


func _bar(a: String) -> bool:
	return (p.get_attribute(a) as CogitoAttribute).shown_in_hud


func _inside(who: Node3D) -> bool:
	return who != null and is_instance_valid(who) and pro.store.to_local(who.global_position).z < -0.3


func _face(at: Vector3) -> float:
	var d := at - p.global_position
	p.rotation.y = lerp_angle(p.rotation.y, atan2(-d.x, -d.z), 0.25)
	return Vector2(d.x, d.z).length()


## Whether there was a key to let go of: no hand lets go and presses again within one frame.
func _let_go() -> bool:
	var any := false
	for a in ["action_primary", "action_secondary", "melee", "forward", "back", "interact", "sprint"]:
		if Input.is_action_pressed(a):
			release(a)
			any = true
	return any


func _robot() -> void:
	StorySequence.fast = false
	await _open()
	var wu := pro._customer_spot() - p.global_position
	check(rad_to_deg(absf(angle_difference(p.rotation.y, atan2(-wu.x, -wu.z)))) < 3.0, "he looks at Mr. Wu")
	check(_value("health") == 100.0 and _bar("health") and !_bar("hunger") and !_bar("thirst") and !_bar("fatigue") and !_bar("serum"), "full health, and no bar for hunger, thirst, rest or serum")
	var look := pro.store.containers().filter(func(c): return c.find_children("*", "InteractionComponent", true, false).any(func(i): return !i.is_disabled))
	check(look.is_empty(), "no \"Search\" on the shelves while customers are in the shop")
	l.shown.connect(func(id): lines.append(l.text(id)); print("  %.1f  %s" % [s, l.text(id)]))
	pro.start()
	var hold := 0.0
	var was := ""
	var inside := {}
	var hungry := _value("thirst")
	while s < 130.0 and !steps.has("shutter"):
		await get_tree().physics_frame
		s += get_physics_process_delta_time()
		var o = mm.current_objective(&"a1_prologue") if mm.is_active(&"a1_prologue") else null
		if o and String(o.id) != was:
			was = String(o.id)
			steps[was] = s
			print("  %.1f  tracker: %s" % [s, o.text])
		for line in {"a1_prologue.11": "hui", "a1_prologue.16": "porter"}.keys():
			var who : String = {"a1_prologue.11": "hui", "a1_prologue.16": "porter"}[line]
			if !inside.has(who) and pro.spoken.has(line):
				inside[who] = _inside(pro.npcs.get(who))
		var inf := pro.porter_infected as Infected
		var away := 99.0
		if inf and is_instance_valid(inf) and !inf.is_dead:
			away = _face(inf.global_position)
			if !inside.has("looks"):
				inside["looks"] = inf.humanoid.catalog_id == &"character.infected_porter" and p.player_interaction_component.is_wielding
				inside["thirst"] = _value("thirst")
		hold -= get_physics_process_delta_time()
		if hold > 0.0:
			continue
		if _let_go() or l._done:
			continue
		match l.current:
			&"look":
				p.rotation.y += 0.02
			&"walk":
				press("back")
				hold = 0.3
			&"use":
				if !steps.has("serve") or steps.has("shift"):
					continue
				if _face(pro.tea.global_position) > 1.7:
					press("forward")
				var eye := p.get_viewport().get_camera_3d().global_position
				var d := pro.tea.global_position + Vector3(0, 0.12, 0) - eye
				(p.get_node("Neck/Head") as Node3D).rotation.x = atan2(d.y, Vector2(d.x, d.z).length())
				if l._usable:
					press("interact")
					hold = 0.1
			&"hit", &"":
				(p.get_node("Neck/Head") as Node3D).rotation.x = 0.0
				if away < 2.0:
					press("action_primary")
					hold = 0.05
			&"heavy":
				if away < 2.4:
					press("action_primary")
					hold = 0.55
			&"block":
				press("action_secondary")
				hold = 0.5
			&"shove":
				if away < 2.0:
					press("melee")
					hold = 0.1
	_let_go()
	check(float(steps.get("serve", 99.0)) < 15.0 and float(steps.get("shift", 99.0)) < 15.0, "the first thing to do comes at %.1f s and is done at %.1f s" % [steps.get("serve", 99.0), steps.get("shift", 99.0)])
	check(inside.get("hui", false) and inside.get("porter", false), "Auntie Hui and the porter are in the shop when they speak (%s)" % [inside])
	check(inside.get("looks", false), "the porter gets up as himself, and the umbrella is in Zhen's hand")
	check(float(inside.get("thirst", 0.0)) >= hungry, "no thirst during the shift (%.1f, then %.1f)" % [hungry, inside.get("thirst", 0.0)])
	check(steps.has("shutter") and _value("health") > 40.0, "the robot wins the first fight in %.0f s with %.0f health" % [float(steps.get("shutter", 999.0)) - float(steps.get("porter", 0.0)), _value("health")])
	check([&"look", &"walk", &"use", &"hit", &"heavy"].all(func(i): return l.knows(i)), "by then he knows how to look, walk, use, hit and hit hard (%s)" % [l.done().keys()])
	var twice := lines.filter(func(x): return lines.count(x) > 1)
	check(twice.is_empty(), "no line came twice (%s)" % [twice])
	var off := await wait_until(func(): return ["wu", "ting", "hui"].all(func(k): return pro.npcs.has(k) and pro.store.to_local(pro.npcs[k].global_position).z < -9.0), 12.0)
	check(off, "the others are in the back room")
	var run_ := await wait_until(func(): return l.current == &"run", 25.0)
	check(run_, "the shutter is by the door, and more of them come: \"%s\"" % l.text(&"run"))


## Hands off: the tea goes of itself, and behind the counter is no safe place.
func _nobody() -> void:
	StorySequence.fast = true
	await _open()
	pro.start()
	var turned := await wait_until(func(): return pro.stage == "fight", 60.0)
	check(turned and pro.tea.gone and mm.is_objective_done(&"a1_prologue", &"serve") and mm.is_objective_done(&"a1_prologue", &"shift"), "who does nothing gets to the porter too; Mr. Wu takes his tea himself")
	var at := p.global_position
	var hurt := await wait_until(func(): return _value("health") < 100.0, 20.0)
	check(hurt and p.global_position.distance_to(at) < 1.0, "the porter finds him behind the counter (%.0f health)" % _value("health"))
	StorySequence.fast = false
