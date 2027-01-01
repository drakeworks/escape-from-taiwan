extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 6000
## Exploration: what one region holds, if everything in it is searched (each container rolled as the game rolls it).
##   REGION=taipei <godot> --headless --audio-driver Dummy --path . res://tools/qa/test_runner.tscn -- res://tools/qa/probes/loot_probe.gd
## At true speed (no --fixed-fps): until KI-121 is put right, infected are nearly blind in faster runs. FIRST_PLAYTHROUGH_PLAN.md.
func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	PopulationManager.default_auto_spawn = false
	var id := OS.get_environment("REGION")
	CogitoSceneManager.start_new_game(RegionManager.get_definition(StringName(id)).scene_path)
	await _ready_by_clock(func(): return get_tree().current_scene != null and RegionManager.current_id == StringName(id) and find_player() != null and !CogitoSceneManager.is_loading)
	await frames(120)
	var tot := {}
	var n := 0
	var empty := 0
	var hunger := 0.0
	var thirst := 0.0
	var tables := {}
	for c in get_tree().root.find_children("*", "LootContainer", true, false):
		if c.persistent_storage: continue
		n += 1
		var t : String = c.loot_table.resource_path.get_file().get_basename() if c.loot_table else "-"
		tables[t] = int(tables.get(t, 0)) + 1
		c.fill()
		var any := false
		for s in c.inventory_data.inventory_slots:
			if s == null: continue
			any = true
			var it = s.inventory_item
			var d = EFTItemData.of(it)
			var k : String = String(d.id) if d else it.name
			tot[k] = int(tot.get(k, 0)) + s.quantity
			if "hunger_restore" in it:
				hunger += it.hunger_restore * s.quantity; thirst += it.thirst_restore * s.quantity
		if !any: empty += 1
	var keys := tot.keys(); keys.sort_custom(func(a, b): return tot[a] > tot[b])
	print("PROBE loot %s: %d containers (%d empty), food for %.1f in-game days, drink for %.1f" % [id, n, empty, hunger / 50.0, thirst / 80.0])
	print("PROBE loot %s items: %s" % [id, ", ".join(keys.map(func(k): return "%s %d" % [k, tot[k]]))])
	print("PROBE loot %s tables: %s" % [id, tables])
	check(true, "done")

func _ready_by_clock(c: Callable) -> void:
	var t := Time.get_ticks_msec()
	while !c.call() and Time.get_ticks_msec() - t < 90000:
		OS.delay_msec(16)
		await get_tree().process_frame
	print("PROBE loaded in %.1f s" % ((Time.get_ticks_msec() - t) / 1000.0))
