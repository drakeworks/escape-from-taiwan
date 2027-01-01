extends "res://tools/qa/test_case.gd"
## WP-247 (D-314, KI-122): the controls in one short line, each when it is first of use. Every line comes in its moment, goes when the thing is done with the
## real key, and does not come again; a fight goes before the rest; nothing in free roam, nothing when it is switched off; an old save knows everything; the key
## names follow the bindings. (Hitting, blocking and shoving: test_eft_first_minutes, where a robot learns them from the porter.)
## QA_TIMEOUT: 240
## QA_ARGS: --fixed-fps 60

var p : EFTPlayer
var l : Lessons
var mm : Node


func _floor() -> void:
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(200, 1, 200)
	cs.shape = bs
	b.position.y = -0.5
	b.add_child(cs)
	add_child(b)


## Everything is known but [param ids].
func _only(ids: Array) -> void:
	l._hide_now()
	for e in Lessons.LIST:
		if e[0] in ids:
			l.done().erase(String(e[0]))
		else:
			l.done()[String(e[0])] = true
	l._offered.clear()
	l._not_before.clear()
	l._held.clear()
	l._turned = 0.0
	l._walked = 0.0
	l._wait = 0.0


## The line of [param id] comes; [param act] does it; it goes and stays away.
func _learns(id: StringName, act: Callable, what: String) -> void:
	_only([id])
	var came := await wait_until(func(): return l.current == id and l.panel.visible, 4.0)
	var words := l.text(id)
	await seconds(0.3)
	var still := !l.knows(id)
	await act.call()
	var went := await wait_until(func(): return l.knows(id) and l.current == &"" and !l.panel.visible, 4.0)
	await seconds(1.2)
	check(came and still and went and l.current != id, "%s: \"%s\" (came %s, waited %s, went %s)" % [what, words, came, still, went])


func _hold(action: String, time: float) -> void:
	press(action)
	await seconds(time)
	release(action)
	await frames(3)


func _infected(at: Vector3, yaw: float) -> Infected:
	var inf := (load(StoryKit.INFECTED_SCENE) as PackedScene).instantiate() as Infected
	inf.position = at
	add_child(inf)
	inf.facing_node.rotation.y = yaw
	return inf


func _slot(id: StringName) -> InventorySlotPD:
	for s in p.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			return s
	return null


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	mm = get_node("/root/MissionManager")
	mm.reset()
	CogitoSceneManager.global_state.erase(Lessons.KEY)
	_floor()
	p = (load("res://game/player/eft_player.tscn") as PackedScene).instantiate() as EFTPlayer
	p.position = Vector3(0, 0.9, 0)
	add_child(p)
	l = Lessons.of(p)
	check(l != null and l.done().is_empty() and l.panel != null and !l.panel.visible, "a new game: nothing learned, nothing on the screen")

	# In the first shop: looking and walking, and nothing that is of no use yet.
	var came := await wait_until(func(): return l.current == &"look", 4.0)
	check(came and l.text(&"look") == "[Mouse] look round", "first: %s" % l.text(l.current))
	for k in 30:
		p.rotation.y += 0.04
		await frames(1)
	came = await wait_until(func(): return l.current == &"walk", 5.0)
	check(l.knows(&"look") and came, "then: %s" % l.text(&"walk"))
	await _hold("forward", 0.9)
	await seconds(3.0)
	check(l.knows(&"walk") and l.current == &"", "the rest waits until the story is that far (%s)" % l.current)
	mm.set_flag("a1_fever_done", true)
	mm.set_flag("a1_morning_done", true)

	await _learns(&"bag", func(): await tap("inventory"); await seconds(0.3); await tap("inventory"), "the bag")
	await _learns(&"journal", func(): await tap("journal"); await seconds(0.3); await tap("menu"), "the journal")
	await _close()
	await _learns(&"map", func(): await tap("map"); await seconds(0.3); await tap("map"), "the map")
	await _close()
	Lessons.offer(get_tree(), &"run")
	_only([&"run"])
	Lessons.offer(get_tree(), &"run")
	came = await wait_until(func(): return l.current == &"run", 4.0)
	press("forward")
	await _hold("sprint", 1.0)
	release("forward")
	check(came and l.knows(&"run"), "running, brought forward by the story: \"%s\"" % l.text(&"run"))

	# The torch: with one, in the dark.
	_only([&"torch"])
	T101Lighting.underground = 1.0
	await seconds(1.5)
	check(l.current == &"", "no torch: no word of it")
	Torch.give(p)
	await _learns(&"torch", func(): await tap("flashlight"), "the torch in the dark")
	T101Lighting.underground = 0.0

	# Hurt, with a bandage.
	var h := p.get_attribute("health") as CogitoAttribute
	StoryKit.give(get_tree(), &"bandage", 1)
	h.set_attribute(40.0, h.value_max)
	await _learns(&"heal", func(): await tap("inventory"); await seconds(0.3); await tap("inventory"), "hurt, with a bandage")
	h.set_attribute(h.value_max, h.value_max)

	# Something to climb.
	var box := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(4.0, 0.9, 0.5)
	cs.shape = bs
	box.add_child(cs)
	add_child(box)
	place_player(p, Vector3(0, 0.9, 0), Vector3(0, 0.9, -10))
	box.position = Vector3(0, 0.45, -1.0)
	_only([&"climb"])
	press("forward")
	came = await wait_until(func(): return l.current == &"climb", 5.0)
	await tap("jump")
	var over := await wait_until(func(): return l.knows(&"climb"), 3.0)
	release("forward")
	check(came and over, "a wall in the way: \"%s\" (came %s, climbed %s)" % [l.text(&"climb"), came, over])
	box.queue_free()
	await seconds(1.0)

	# Two things on the number keys, something to throw, a gun.
	for id in [&"golf_umbrella", &"kitchen_knife"]:
		StoryKit.give(get_tree(), id)
	var eq := p.equipment as EFTEquipment
	eq.bind_quick(0, _slot(&"golf_umbrella").inventory_item)
	eq.bind_quick(1, _slot(&"kitchen_knife").inventory_item)
	await _learns(&"quick", func(): await tap("quickslot_1"), "two things at hand")
	await seconds(1.5)
	StoryKit.give(get_tree(), &"glass_bottle", 2)
	await _learns(&"throw", func(): await _hold("throw", 0.5); await seconds(0.8), "something to throw")
	StoryKit.give(get_tree(), &"police_pistol")
	StoryKit.give(get_tree(), &"ammo_9mm", 20)
	var gun := _slot(&"police_pistol").inventory_item
	StoryKit.put_in_hand(get_tree(), &"police_pistol")
	await wait_until(func(): return l._weapon is RangedWieldable, 4.0)
	await _learns(&"aim", func(): await _hold("action_secondary", 0.8), "a gun in the hand")
	(l._weapon as RangedWieldable).item.charge_current = 1
	await _learns(&"reload", func(): await tap("reload"), "hardly a round in it")
	await seconds(3.0)
	check(gun != null, "(the gun)")

	# One of them that has not seen him.
	place_player(p, Vector3(0, 0.9, 0), Vector3(0, 0.9, -10))
	var inf := _infected(Vector3(0, 0.05, -14.0), 0.0)
	inf.perception.set_active(false)
	await _learns(&"crouch", func(): await _hold("crouch", 0.9), "one that has not seen him")

	# One that has: the fight comes before the map.
	_only([&"map", &"power"])
	await wait_until(func(): return l.current == &"map", 4.0)
	var c := p.get_node("PowerCaster") as PowerCaster
	check(!c.serum().shown_in_hud, "no power yet: no bar for serum")
	c.unlock(&"divine_slipper")
	check(c.serum().shown_in_hud, "the first power brings its bar")
	inf.perception.set_active(true)
	inf.set_physics_process(false)
	inf.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
	inf.facing_node.rotation.y = PI
	inf.global_position = Vector3(0, 0.05, -8.0)
	inf.perception.notice_hit(p.global_position)
	came = await wait_until(func(): return l.current == &"power", 6.0)
	await tap("power_use")
	var cast := await wait_until(func(): return l.knows(&"power"), 3.0)
	check(came and cast and !l.knows(&"map"), "one comes at him: \"%s\" goes before the map (%s, %s)" % [l.text(&"power"), came, cast])
	inf.queue_free()
	await seconds(1.0)

	# Switched off, free roam, other keys, an old save.
	var acc := get_node("/root/Accessibility")
	acc.path = "user://lessons_test.cfg"
	acc.set_option("lessons", false)
	_only([&"bag"])
	await seconds(1.5)
	await tap("inventory")
	await seconds(0.3)
	await tap("inventory")
	check(l.current == &"" and !l.panel.visible and !l.knows(&"bag"), "switched off in the options: no line")
	acc.set_option("lessons", true)
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	await seconds(1.5)
	check(l.current == &"", "free roam: no line")
	GameMode.set_mode(GameMode.Mode.STORY)
	var was := InputMap.action_get_events(&"inventory")
	InputMap.action_erase_events(&"inventory")
	var e := InputEventKey.new()
	e.physical_keycode = KEY_O
	InputMap.action_add_event(&"inventory", e)
	check(l.text(&"bag") == "[O] your bag", "another key for it: %s" % l.text(&"bag"))
	InputMap.action_erase_events(&"inventory")
	for x in was:
		InputMap.action_add_event(&"inventory", x)
	CogitoSceneManager.global_state.erase(Lessons.KEY)
	check(!l.knows(&"walk"), "a new game begins with nothing learned")
	CogitoSceneManager.global_state.erase(Lessons.KEY)
	mm.set_flag("a1_hui_home", true)
	check(Lessons.LIST.all(func(x): return l.knows(x[0])), "a save from after the first supply run knows everything")
	mm.reset()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://lessons_test.cfg"))


## Whatever screen is still open.
func _close() -> void:
	for k in 3:
		if bool(p.is_showing_ui) or get_tree().get_nodes_in_group(&"hud_page").any(func(n): return n.is_visible_in_tree()):
			await tap("menu")
			await seconds(0.2)
