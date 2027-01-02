extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 6000
## Exploration: what one region holds, if everything in it is searched (each container rolled as the game rolls it), as the mean of GAMES new games
## (one game differs much from the next: Taipei had food for 41 days in one and for 70 in another).
##   REGION=taipei <godot> --headless --audio-driver Dummy --path . res://tools/qa/test_runner.tscn -- res://tools/qa/probes/loot_probe.gd
## GAMES=40. LIST=1 also writes down every container: where it is, its table, what was in it in the first game.
## Add --fixed-fps 60 to run faster than the clock (since WP-243 infected are as sharp then). FIRST_PLAYTHROUGH_PLAN.md.
const GROUPS := [&"food", &"medical", &"ammo", &"weapon", &"tool", &"material", &"clothing", &"money", &"finds"]


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	var id := OS.get_environment("REGION")
	var games := maxi(int(OS.get_environment("GAMES")), 1) if OS.get_environment("GAMES") != "" else 40
	CogitoSceneManager.start_new_game(RegionManager.get_definition(StringName(id)).scene_path)
	await _ready_by_clock(func(): return get_tree().current_scene != null and RegionManager.current_id == StringName(id) and find_player() != null and !CogitoSceneManager.is_loading)
	await frames(120)
	var tot := {}
	var sum := {}           # group -> pieces
	var kinds := {}         # table -> {n, empty, food (days), group -> pieces}
	var n := 0
	var empty := 0
	var days : Array[float] = []
	var thirst := 0.0
	for g in games:
		CogitoSceneManager.set_global(LootContainer.SALT_KEY, 1000 + g * 7919)
		days.append(0.0)
		n = 0
		for c: LootContainer in get_tree().root.find_children("*", "LootContainer", true, false):
			if c.persistent_storage:
				continue
			n += 1
			var t : String = c.loot_table.resource_path.get_file().get_basename() if c.loot_table else "-"
			for i in c.inventory_data.inventory_slots.size():
				c.inventory_data.inventory_slots[i] = null
			c.fill()
			var kind : Dictionary = kinds.get(t, {"n": 0, "empty": 0, "days": 0.0})
			kinds[t] = kind
			kind.n += 1
			var held := PackedStringArray()
			for s in c.inventory_data.inventory_slots:
				if s == null:
					continue
				var it = s.inventory_item
				var d = EFTItemData.of(it)
				var k : String = String(d.id) if d else it.name
				tot[k] = int(tot.get(k, 0)) + s.quantity
				held.append("%s %d" % [k, s.quantity])
				var cat := String(d.category) if d else "finds"
				if cat == "water":
					cat = "food"
				elif cat == "quest":
					cat = "money" if k in ["cash", "bank_card", "receipt"] else "finds"
				sum[cat] = int(sum.get(cat, 0)) + s.quantity
				kind[cat] = int(kind.get(cat, 0)) + s.quantity
				if "hunger_restore" in it:
					days[g] += it.hunger_restore * s.quantity / 50.0
					kind.days += it.hunger_restore * s.quantity / 50.0
					thirst += it.thirst_restore * s.quantity
			if held.is_empty():
				empty += 1
				kind.empty += 1
			if g == 0 and OS.get_environment("LIST") != "":
				print("PROBE at %s %s [%s x%.1f%s] %s: %s" % [c.global_position.snapped(Vector3.ONE * 0.1), t, c.look, c.roll_scale, " +" + ",".join(c.guaranteed_items) if !c.guaranteed_items.is_empty() else "", String(get_tree().current_scene.get_path_to(c)), ", ".join(held)])
	var keys := tot.keys()
	keys.sort_custom(func(a, b): return tot[a] > tot[b])
	days.sort()
	var mean := 0.0
	for d in days:
		mean += d / games
	print("PROBE loot %s: %d containers (%.0f empty), food for %.1f in-game days (%.0f to %.0f in %d games), drink for %.1f" % [id, n, float(empty) / games, mean, days[0], days[-1], games, thirst / 80.0 / games])
	print("PROBE loot %s groups: %s" % [id, ", ".join(GROUPS.map(func(c): return "%s %.0f" % [c, float(sum.get(String(c), 0)) / games]))])
	print("PROBE loot %s items: %s" % [id, ", ".join(keys.map(func(k): return "%s %.1f" % [k, float(tot[k]) / games]))])
	for t in kinds:
		var k : Dictionary = kinds[t]
		print("PROBE kind %s %s: %d, %.0f %% empty, food for %.1f days; each holds %s" % [id, t, k.n / games, 100.0 * k.empty / k.n, k.days / games, ", ".join(GROUPS.filter(func(c): return k.has(String(c))).map(func(c): return "%s %.2f" % [c, float(k[String(c)]) / k.n]))])
	check(true, "done")


func _ready_by_clock(c: Callable) -> void:
	var t := Time.get_ticks_msec()
	while !c.call() and Time.get_ticks_msec() - t < 90000:
		OS.delay_msec(16)
		await get_tree().process_frame
	print("PROBE loaded in %.1f s" % ((Time.get_ticks_msec() - t) / 1000.0))
