extends "res://tools/qa/test_case.gd"
## WP-105: the powers framework (D-083). The player has a serum meter and a PowerCaster. Using a power's
## syringe unlocks (and equips) it; only one power is equipped at a time and Z switches; Q casts: serum is
## spent, the wind-up runs, then the effect; the power cools down; without serum or while cooling down it
## refuses. Hit infected fly along a knockback arc, tumble and land stunned. Serum vials refill the meter.
## Unlocks, the equipped power and cooldowns survive a save and load. Free roam: casting costs nothing.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const OPEN := Vector3(-40.0, 1.1, 150.0)
var SLOT := "qa_eft_powers_%d" % OS.get_process_id()

var p : EFTPlayer
var caster : PowerCaster
var def_a : PowerDefinition
var def_b : PowerDefinition


func _syringe(id: StringName) -> PowerUnlockItemPD:
	var it := PowerUnlockItemPD.new()
	it.power_id = id
	it.name = "Syringe"
	return it


func _setup() -> void:
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	caster = p.get_node("PowerCaster") as PowerCaster
	def_a = load("res://tools/qa/fixtures/fixture_power.tres")
	def_b = load("res://tools/qa/fixtures/fixture_power_b.tres")
	caster.register(def_a)
	caster.register(def_b)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	await _setup()
	var serum := p.get_attribute("serum")
	check(caster != null and serum != null and serum.value_max == 100.0 and caster.unlocked.is_empty() and caster.equipped == &"" and !caster.cast(),
		"the player has a serum meter (%.0f/100) and no power yet; casting does nothing" % serum.value_current)

	# Unlock and equip, one at a time.
	var used_a : bool = _syringe(&"fixture_burst").use(p)
	var again : bool = _syringe(&"fixture_burst").use(p)
	var first := caster.equipped
	_syringe(&"fixture_burst_b").use(p)
	var second := caster.equipped
	caster.cycle()
	check(used_a and !again and first == &"fixture_burst" and second == &"fixture_burst_b" and caster.equipped == &"fixture_burst" and caster.unlocked.size() == 2
		and caster.hud_text().contains("Test Burst"),
		"a syringe unlocks a power and equips it (a second of the same does nothing); a newer one takes the slot; Z switches back: one equipped at a time")

	# Cast: serum, wind-up, effect, knockback arc, cooldown.
	place_player(p, OPEN, OPEN + Vector3(0, 0, -10))
	await frames(5)
	var pop := PopulationManager.find(get_tree())
	var map : RID = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	var targets := []
	for off in [Vector3(-1.2, 0, -3.0), Vector3(1.2, 0, -3.5), Vector3(0, 0, -12.0)]:
		var inf := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, OPEN + off))
		targets.append(inf)
	await seconds(1.0)
	for inf in targets:
		inf.perception.set_active(false)
		inf.state_machine.transition_to(&"Idle")
		inf.stop()
		inf.health.set_attribute(100.0, 100.0)
	serum.set_attribute(50.0, 100.0)
	var landed := []
	for inf in targets:
		inf.landed_from_fling.connect(func(): landed.append(inf))
	var started := caster.cast()
	var after_cost := serum.value_current
	await frames(3)
	var hp_during_windup : float = targets[0].health.value_current
	await wait_until(func(): return targets[0].flying or targets[0].health.value_current < 100.0, 2.0)
	var flew : bool = targets[0].flying and targets[1].flying
	await wait_until(func(): return landed.size() >= 2, 5.0)
	var peak : float = targets[0].fling_peak
	var moved : float = Vector2(targets[0].global_position.x - OPEN.x, targets[0].global_position.z - OPEN.z).length()
	check(started and is_equal_approx(after_cost, 20.0) and hp_during_windup == 100.0 and flew and landed.size() >= 2 and peak > 0.6
		and targets[0].health.value_current == 70.0 and targets[2].health.value_current == 100.0 and !targets[2].flying,
		"casting spends 30 serum; nothing happens during the wind-up; then both infected in the burst take 30 and fly (peak %.1f m) and land; the one 12 m away is untouched" % peak)
	var stunned_after : bool = targets[0].current_state() == &"Stunned"
	await seconds(1.6)
	check(stunned_after and targets[0].current_state() != &"Stunned" and !targets[0].flying and moved > 3.0,
		"on landing the infected is stunned briefly (%.1f m from the player), then recovers" % moved)

	# Cooldown and serum refusals; serum vial refills.
	var cd := caster.cooldown_left(&"fixture_burst")
	var refused_cd := !caster.cast()
	caster.cooldowns.clear()
	serum.set_attribute(10.0, 100.0)
	var refused_serum := !caster.cast()
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"serum_vial", 1))
	var vial : InventoryItemPD = ItemDatabase.get_item(&"serum_vial")
	var drank : bool = vial.use(p)
	check(cd > 1.0 and refused_cd and refused_serum and drank and is_equal_approx(serum.value_current, 50.0) and caster.cast(),
		"right after casting it is cooling down (%.1f s) and refuses; with 10 serum it refuses; a serum vial adds 40 and it casts again" % cd)
	await seconds(1.0)

	# Save / load.
	caster.equip(&"fixture_burst_b")
	caster.cooldowns[&"fixture_burst"] = 100.0   # long enough to outlast the load
	CogitoSceneManager.save_game(SLOT)
	await seconds(0.5)
	caster.unlocked.clear()
	caster.equipped = &""
	CogitoSceneManager.load_game(SLOT)
	await wait_until(func():
		var pl := find_player()
		var c = pl.get_node_or_null("PowerCaster") if pl else null
		return c != null and c != caster and c.unlocked.size() == 2, 40.0)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(5)
	var c2 := find_player().get_node("PowerCaster") as PowerCaster
	check(c2.unlocked == [&"fixture_burst", &"fixture_burst_b"] and c2.equipped == &"fixture_burst_b" and c2.cooldown_left(&"fixture_burst") > 50.0,
		"unlocked powers, the equipped one and cooldowns are restored on load (%s, %s, %.1f s)" % [c2.unlocked, c2.equipped, c2.cooldown_left(&"fixture_burst")])
	CogitoSceneManager.delete_save_slot(SLOT)

	# Free roam: no cost.
	GameMode.set_mode(GameMode.Mode.FREE_ROAM)
	var old := get_tree().current_scene
	var old_id := old.get_instance_id()   # a lambda must not capture a node that gets freed
	CogitoSceneManager.start_new_game(REGION)
	await wait_until(func(): return !is_instance_id_valid(old_id) and get_tree().current_scene is TaipeiRegion, 60.0)
	await frames(30)
	await _setup()
	_syringe(&"fixture_burst").use(p)
	p.get_attribute("serum").set_attribute(0.0, 100.0)
	check(caster.cast() and p.get_attribute("serum").value_current == 0.0, "free roam: powers cast without serum")
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
