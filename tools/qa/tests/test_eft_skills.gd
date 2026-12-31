extends "res://tools/qa/test_case.gd"
## WP-090 (D-194): skills (Skills).
## - Levels at the thresholds; bonus and time factors per level; a new level is told; kept in the global state.
## - Each skill grows by doing it and changes its system: searching (a container's search shorter), firing (the
##   reload shorter), a melee hit (more damage), crafting (less work time), a medical item (more health), sprinting
##   (stamina back faster).
## - The Standing page lists the six skills.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.start_new_game(TAIPEI)
	await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	var p := find_player() as EFTPlayer
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)

	# The rules.
	var fresh := Skills.level(&"scavenging") == 0 and is_equal_approx(Skills.time_factor(&"scavenging"), 1.0)
	var lv := Skills.gain(&"scavenging", Skills.THRESHOLDS[1])
	var saved = CogitoSceneManager.get_global(Skills.KEY)
	check(fresh and lv == 2 and is_equal_approx(Skills.time_factor(&"scavenging"), 0.9) and is_equal_approx(Skills.bonus(&"scavenging"), 1.1)
		and saved is Dictionary and float(saved.scavenging) >= Skills.THRESHOLDS[1] and Skills.gain(&"bogus", 100.0) == 0,
		"levels: %d experience is level %d; searching takes x%.2f; kept in the saved global state" % [Skills.THRESHOLDS[1], lv, Skills.time_factor(&"scavenging")])

	# Scavenging: a container's search.
	var all := get_tree().current_scene.find_children("*", "LootContainer", true, false).filter(func(x): return !x.searched and !x.persistent_storage)
	var c := all[0] as LootContainer
	c.search_time = 2.0
	c.is_searching = true
	c._elapsed = 0.0
	c.set_process(true)
	var xp0 := Skills.xp(&"scavenging")
	await seconds(1.85)
	var done_early := c.searched
	var xp1 := Skills.xp(&"scavenging")
	check(done_early and absf(xp1 - xp0 - Skills.XP.search) < 0.01,
		"scavenging 2: a 2 s search finished by 1.85 s (x0.9), and taught %d more" % int(xp1 - xp0))

	# Melee.
	var dmg := []
	for l in [0, 3]:
		CogitoSceneManager.set_global(Skills.KEY, {"melee": 0.0 if l == 0 else float(Skills.THRESHOLDS[2])})
		dmg.append(10.0 * Skills.bonus(&"melee"))
	check(is_equal_approx(dmg[1] / dmg[0], 1.15) and Skills.level(&"melee") == 3,
		"melee 3: a 10-damage blow does %.1f" % dmg[1])

	# Weapons, crafting, medical: the factors the systems read.
	CogitoSceneManager.set_global(Skills.KEY, {"weapons": float(Skills.THRESHOLDS[4]), "crafting": float(Skills.THRESHOLDS[0]), "medical": float(Skills.THRESHOLDS[0])})
	var hp := p.get_attribute("health") as CogitoAttribute
	Damageable.god_mode = false
	hp.subtract(60.0)
	var low := hp.value_current
	var med := ItemDatabase.get_item(&"bandage")
	var used : bool = med.use(p) if med and med.has_method("use") else false
	var healed := hp.value_current - low
	var amount : float = med.get("attribute_change_amount") if med else 0.0
	Damageable.god_mode = true
	check(is_equal_approx(Skills.time_factor(&"weapons"), 0.75) and is_equal_approx(Skills.time_factor(&"crafting"), 0.95)
		and used and absf(healed - amount * 1.05) < 0.6 and Skills.xp(&"medical") > Skills.THRESHOLDS[0],
		"weapons 5: reloads x0.75; crafting 1: work x0.95; medical 1: a bandage heals %.1f (%.1f plain) and teaches" % [healed, amount])

	# Crafting at the bench: the work time.
	var found := get_tree().current_scene.find_children("*", "SafehouseInterior", true, false)
	var bench : Workbench = found[0].get("workbench") if found.size() > 0 else null
	var r := Crafting.recipes()[0]
	var menu := CraftingMenu.new()
	menu.bench = bench
	bench.add_child(menu)
	await frames(2)
	menu.start(r)
	var work := menu._left
	menu.working = null
	menu.queue_free()
	check(absf(work - r.seconds * 0.95) < 0.01, "crafting 1: '%s' takes %.2f s (%.2f plain)" % [r.title, work, r.seconds])

	# Endurance: sprinting and the stamina bonus.
	CogitoSceneManager.set_global(Skills.KEY, {})
	var sk := p.get_node("Skills") as Skills
	p.is_sprinting = true
	p.velocity = Vector3(6, 0, 0)
	sk._process(2.5)
	var e_xp := Skills.xp(&"endurance")
	p.is_sprinting = false
	CogitoSceneManager.set_global(Skills.KEY, {"endurance": float(Skills.THRESHOLDS[1])})
	sk._process(0.016)
	var stam = p.get("stamina_attribute")
	var mod : float = stam.regen_modifiers.get(&"endurance", 0.0) if stam else 0.0
	check(is_equal_approx(e_xp, 2.0) and is_equal_approx(mod, 1.12),
		"endurance: 2.5 s of sprinting taught %.0f; at level 2 stamina comes back x%.2f" % [e_xp, mod])

	# The Standing page.
	var standing := p.find_child("StandingPanel", true, false) as StandingPanel
	standing.refresh()
	var text := standing.skills_label.text
	check(text.contains("Endurance 2") and text.contains("Scavenging 0") and text.contains("Medical 0") and text.split("\n").size() == 2,
		"the Standing page lists the skills: %s" % text.replace("\n", " | "))
