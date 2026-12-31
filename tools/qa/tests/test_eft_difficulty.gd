extends "res://tools/qa/test_case.gd"
## WP-098 stage 2 (D-167): difficulty (in the Accessibility settings and tab).
## - Easy, normal and hard scale the damage Zhen takes (0.5, 1, 1.5), a region's infected budget (0.6, 1, 1.4)
##   and containers' loot rolls (1.4, 1, 0.7); saved; reset is normal.
## - In play: the same hit hurts half as much on easy and half again on hard; infected and their hits on each
##   other are not scaled (only the player's damage).
## - Taipei loaded on hard holds 17 infected at once (12 x 1.4); on easy 7.
## - The same ten containers, filled with the same seeds, give more on easy and less on hard.
## - The tab's difficulty choice changes and saves it.

const TEST_PATH := "user://test_difficulty.cfg"
const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"

var acc : Node


func _hit(p: Node, amount: float) -> float:
	var hp := p.get_attribute("health") as CogitoAttribute
	hp.set_attribute(hp.value_max, hp.value_max)
	await seconds(0.8)   # past the hit window
	return Damageable.deal(p, DamageInfo.new(amount, DamageInfo.Type.BLUNT))


func _loot(containers: Array) -> int:
	var n := 0
	for c in containers:
		var lc := c as LootContainer
		for i in lc.inventory_data.inventory_slots.size():
			lc.inventory_data.inventory_slots[i] = null
		lc.fill()
		for s in lc.inventory_data.inventory_slots:
			if s:
				n += s.quantity
	return n


func _budget(level: String) -> int:
	acc.set_option("difficulty", level)
	var old := _scene_id()   # an id: a lambda must not capture a scene that gets freed
	CogitoSceneManager.start_new_game(TAIPEI)
	await wait_until(func(): return _scene_id() != old and get_tree().current_scene != null and get_tree().current_scene.name == "TaipeiRegion", 90.0)
	await frames(20)
	var pop := PopulationManager.find(get_tree())
	return pop.global_budget if pop else -1


func run() -> void:
	acc = get_node("/root/Accessibility")
	var real_path : String = acc.path
	acc.path = TEST_PATH
	acc.reset()
	var f_ok := true
	for d in [["easy", 0.5, 0.6, 1.4], ["normal", 1.0, 1.0, 1.0], ["hard", 1.5, 1.4, 0.7]]:
		acc.difficulty = d[0]
		f_ok = f_ok and acc.damage_factor() == d[1] and acc.infected_factor() == d[2] and acc.loot_factor() == d[3]
	acc.set_option("difficulty", "hard")
	acc.difficulty = "normal"
	acc.load_file()
	var saved : bool = acc.difficulty == "hard"
	acc.reset()
	check(f_ok and saved and acc.difficulty == "normal", "difficulty factors by level; saved and loaded; reset is normal")

	# Damage.
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	var b_hard := await _budget("hard")
	var b_easy := await _budget("easy")
	var region := get_tree().current_scene
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	check(b_hard == 17 and b_easy == 7, "Taipei holds %d infected at once on hard and %d on easy (12 on normal)" % [b_hard, b_easy])
	var p := StoryKit.player(get_tree())
	acc.set_option("difficulty", "normal")
	var n := await _hit(p, 20.0)
	acc.set_option("difficulty", "easy")
	var e := await _hit(p, 20.0)
	acc.set_option("difficulty", "hard")
	var h := await _hit(p, 20.0)
	var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Node3D
	region.add_child(inf)
	inf.global_position = p.global_position + Vector3(40, 0, 0)
	await frames(5)
	var on_infected := Damageable.deal(inf, DamageInfo.new(10.0, DamageInfo.Type.BLUNT))
	inf.queue_free()
	check(n > 0.0 and absf(e - n * 0.5) < 0.01 and absf(h - n * 1.5) < 0.01 and absf(on_infected - 10.0) < 0.01,
		"the same blow: %.1f on normal, %.1f on easy, %.1f on hard; an infected takes its full 10" % [n, e, h])

	# Loot.
	var conts := region.find_children("*", "LootContainer", true, false).filter(func(c): return (c as LootContainer).loot_table != null and !(c as LootContainer).persistent_storage).slice(0, 10)
	acc.set_option("difficulty", "easy")
	var l_e := _loot(conts)
	acc.set_option("difficulty", "normal")
	var l_n := _loot(conts)
	acc.set_option("difficulty", "hard")
	var l_h := _loot(conts)
	check(conts.size() == 10 and l_e > l_n and l_n > l_h, "ten containers, same seeds: %d items on easy, %d on normal, %d on hard" % [l_e, l_n, l_h])

	# The tab.
	acc.reset()
	var menu := (load("res://framework/ui/menus/Scenes/OptionsTabMenu.tscn") as PackedScene).instantiate() as OptionsTabMenu
	get_tree().root.add_child(menu)
	await frames(3)
	var panel := menu.find_child("AccessibilityPanel", true, false) as AccessibilityPanel
	panel.difficulty_opt.select(2)
	panel.difficulty_opt.item_selected.emit(2)
	var cf := ConfigFile.new()
	cf.load(TEST_PATH)
	check(acc.difficulty == "hard" and String(cf.get_value("accessibility", "difficulty", "")) == "hard" and menu.nodes_to_focus.back() == panel.difficulty_opt,
		"the tab's difficulty choice changes and saves it (and takes the gamepad's focus first)")
	menu.queue_free()
	acc.reset()
	acc.path = real_path
	acc.load_file()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
