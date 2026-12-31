extends "res://tools/qa/test_case.gd"
## WP-106: Beehive Blast (蜂炮). Using its syringe unlocks it; casting spends serum; the rack appears in
## front and nothing is hurt during the anticipation; then the eruption sends dozens of rockets into the
## cone in front: every infected in the cone is hit and flung, none behind or beyond the range; the rack
## lights the area and the blast is heard 60 m away; then the rack burns out and the effect is gone.
## The syringe is found in the clinic's treatment cabinet.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const OPEN := Vector3(-40.0, 1.1, 150.0)

var p : EFTPlayer
var caster : PowerCaster


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	caster = p.get_node("PowerCaster") as PowerCaster
	var def := caster.definition(&"beehive_blast")
	var syringe := ItemDatabase.get_item(&"syringe_beehive") as PowerUnlockItemPD
	var guaranteed := XinyiSouth.FREE_ROAM_POWERS.get("commercial/1F/treatment_cabinet", []) as Array
	check(def != null and def.effect != null and syringe != null and syringe.power_id == &"beehive_blast" and guaranteed.has(&"syringe_beehive") and !XinyiSouth.loot_plan().values().any(func(v): return v.has(&"syringe_beehive")),
		"Beehive Blast is a power resource with its syringe, found in the clinic's treatment cabinet in free roam, and nowhere in the story")
	syringe.use(p)
	check(caster.equipped == &"beehive_blast", "the syringe unlocks and equips Beehive Blast")

	# Targets: five in the cone ahead (5-12 m), one behind, one beyond the range.
	place_player(p, OPEN, OPEN + Vector3(0, 0, -10))
	await frames(5)
	var pop := PopulationManager.find(get_tree())
	var map : RID = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	var ahead := []
	for off in [Vector3(0, 0, -6), Vector3(-2.5, 0, -8), Vector3(2.5, 0, -9), Vector3(-4.0, 0, -12), Vector3(3.5, 0, -14)]:
		ahead.append(pop.spawn_at(NavigationServer3D.map_get_closest_point(map, OPEN + off)))
	var behind := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, OPEN + Vector3(0, 0, 6)))
	var beyond := pop.spawn_at(NavigationServer3D.map_get_closest_point(map, OPEN + Vector3(0, 0, -26)))
	await seconds(1.0)
	for inf in ahead + [behind, beyond]:
		inf.perception.set_active(false)
		inf.state_machine.transition_to(&"Idle")
		inf.stop()
		inf.health.set_attribute(200.0, 200.0)
	var flung := {}
	for inf in ahead + [behind, beyond]:
		inf.flung.connect(func(_v): flung[inf] = true)
	var noises := []
	NoiseSystem.noise_emitted.connect(func(e): if e.source == p: noises.append(e))

	# Cast.
	var serum := p.get_attribute("serum")
	serum.set_attribute(100.0, 100.0)
	var fx_holder := {"fx": null}
	caster.cast_effect.connect(func(_id, fx): fx_holder.fx = fx)
	var cast_ok := caster.cast()
	await wait_until(func(): return fx_holder.fx != null, 2.0)
	var fx = fx_holder.fx
	await frames(5)
	var rack_ok : bool = fx != null and fx.rack != null and fx.rack.global_position.distance_to(p.global_position) < 4.5 and fx.phase == &"activation"
	var hurt_early := ahead.any(func(i): return i.health.value_current < 200.0)
	await wait_until(func(): return fx.phase == &"eruption", 2.0)
	await seconds(0.4)
	var lit : bool = fx.light.light_energy > 4.0 and fx.light.omni_range > 20.0
	await wait_until(func(): return fx.phase == &"end", 4.0)
	var all_hit := ahead.all(func(i): return i.health.value_current < 200.0 and flung.has(i))
	var spared : bool = behind.health.value_current == 200.0 and beyond.health.value_current == 200.0 and !flung.has(behind) and !flung.has(beyond)
	var loud := noises.any(func(e): return e.radius >= 60.0)
	check(cast_ok and is_equal_approx(serum.value_current, 100.0 - def.serum_cost) and rack_ok and !hurt_early,
		"casting spends %.0f serum; the beehive rack appears in front, fuses lit, and nobody is hurt during the anticipation" % def.serum_cost)
	check(fx.rockets_fired >= 40 and all_hit and spared and lit and loud,
		"the eruption sends %d rockets: all 5 infected in the cone are hit and flung (%d hits), the ones behind and 26 m away are not; the area is lit, heard 60 m away" % [fx.rockets_fired, fx.hits])
	var wr : WeakRef = weakref(fx)   # a lambda capturing the freed effect would log an error
	fx = null
	var gone := await wait_until(func(): return wr.get_ref() == null, 6.0)
	check(gone and caster.cooldown_left(&"beehive_blast") > 0.0 and !caster.cast(), "the rack burns out and disappears; the power is recharging (%.0f s)" % caster.cooldown_left(&"beehive_blast"))
	Damageable.god_mode = false
