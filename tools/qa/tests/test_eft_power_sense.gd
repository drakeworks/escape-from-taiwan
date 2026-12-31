extends "res://tools/qa/test_case.gd"
## WP-108 power 2 (D-202): Hive Sense (蜂巢感). Its syringe waits in An-he Hospital's dispensary (New Taipei).
## Cast: for 6 s every living infected within 30 m of Zhen glows red, drawn through walls (an overlay without the
## depth test): one in the open, one behind a wall; not one 40 m away nor a dead one. One that walks out of range
## stops glowing, one that comes into range starts. Nothing is heard and nobody is alerted; afterwards every body
## looks as before. 15 serum, 25 s.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const OPEN := Vector3(-40.0, 1.1, 150.0)

var p : EFTPlayer
var caster : PowerCaster
var map : RID


func _spawn(at: Vector3) -> Infected:
	var pop := PopulationManager.find(get_tree())
	var inf : Infected = pop.spawn_at(NavigationServer3D.map_get_closest_point(map, at))
	return inf


func _overlays(inf: Infected) -> Array:
	return inf.humanoid.visual.find_children("*", "MeshInstance3D", true, false).map(func(m): return m.material_overlay)


## A walkable point 8-25 m from OPEN that a wall hides from Zhen's eyes.
func _hidden_spot(eye: Vector3) -> Vector3:
	var space := (get_tree().current_scene as Node3D).get_world_3d().direct_space_state
	for r in [10.0, 14.0, 18.0, 22.0]:
		for k in 16:
			var a := TAU * k / 16.0
			var q := NavigationServer3D.map_get_closest_point(map, OPEN + Vector3(cos(a), 0, sin(a)) * r)
			if q.distance_to(OPEN + Vector3(cos(a), 0, sin(a)) * r) > 2.0 or Vector2(q.x - OPEN.x, q.z - OPEN.z).length() < 8.0:
				continue
			var ray := PhysicsRayQueryParameters3D.create(eye, q + Vector3(0, 1.0, 0), 1)
			ray.exclude = [p.get_rid()]
			if !space.intersect_ray(ray).is_empty():
				return q
	return Vector3.ZERO


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue", "StatusEffects"]:
		p.get_node(n).enabled = false
	map = (get_tree().current_scene as Node3D).get_world_3d().navigation_map
	var pop := PopulationManager.find(get_tree())
	pop.kill_all()
	pop.set_process(false)
	caster = p.get_node("PowerCaster") as PowerCaster
	var def := caster.definition(&"hive_sense")
	var placed := ZhongheSouth.CONTAINERS.any(func(c): return c[0] == "zhonghe_s/pharmacy_cabinet" and c.size() > 6 and (c[6] as Array).has(&"syringe_sense"))
	check(def != null and ItemDatabase.get_item(&"syringe_sense") is PowerUnlockItemPD and placed and def.serum_cost == 15.0 and def.cooldown == 25.0,
		"Hive Sense is a power resource (15 serum, 25 s); its syringe is in An-he Hospital's dispensary")
	(ItemDatabase.get_item(&"syringe_sense") as PowerUnlockItemPD).use(p)
	caster.equip(&"hive_sense")

	place_player(p, OPEN, OPEN + Vector3(0, 0, -10))
	await frames(5)
	var eye : Vector3 = p.head.global_position
	var hidden_at := _hidden_spot(eye)
	var open_one := _spawn(OPEN + Vector3(0, 0, -8))
	var hidden := _spawn(hidden_at) if hidden_at != Vector3.ZERO else null
	var walker := _spawn(OPEN + Vector3(0, 0, -14))
	var far := _spawn(OPEN + Vector3(0, 0, -45))
	var dead := _spawn(OPEN + Vector3(0, 0, -11))
	await seconds(1.0)
	var all := [open_one, hidden, walker, far, dead].filter(func(i): return i != null)
	for inf in all:
		inf.perception.set_active(false)
		inf.state_machine.transition_to(&"Idle")
		inf.stop()
	dead.damageable.apply_damage(DamageInfo.new(10000.0, DamageInfo.Type.ENVIRONMENTAL))
	await frames(3)
	var before := {}
	for inf in all:
		before[inf] = _overlays(inf)
	var noises := []
	var on_noise := func(e: NoiseEvent): noises.append(e)
	NoiseSystem.noise_emitted.connect(on_noise)

	var holder := {"fx": null}
	caster.cast_effect.connect(func(_id, fx): holder.fx = fx)
	p.get_attribute("serum").set_attribute(100.0, 100.0)
	caster.cast()
	await wait_until(func(): return holder.fx != null, 2.0)
	var fx = holder.fx
	await seconds(0.6)
	var mat : ShaderMaterial = fx._mat if fx else null
	var space := (get_tree().current_scene as Node3D).get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.create(eye, (hidden.global_position if hidden else Vector3.ZERO) + Vector3(0, 1.0, 0), 1)
	ray.exclude = [p.get_rid()]
	var walled := hidden != null and !space.intersect_ray(ray).is_empty()
	check(fx != null and mat.shader.code.contains("depth_test_disabled") and float(mat.get_shader_parameter(&"shown")) > 0.6 and fx.glowing(open_one) and walled and fx.glowing(hidden)
		and !fx.glowing(far) and !fx.glowing(dead) and p.get_attribute("serum").value_current == 85.0,
		"the infected in the open and the one behind a wall glow red through it; not the one 45 m away nor the dead one; 15 serum spent")

	# One walks out of range, one comes in.
	walker.global_position = NavigationServer3D.map_get_closest_point(map, OPEN + Vector3(0, 0, -48))
	var late := _spawn(OPEN + Vector3(0, 0, -5))
	late.perception.set_active(false)
	await seconds(1.2)
	var walker_off : bool = !fx.glowing(walker) and _overlays(walker) == before[walker]
	check(walker_off and fx.glowing(late), "one taken out of range stops glowing (looks as before); one that comes within 30 m starts")

	var wr : WeakRef = weakref(fx)
	fx = null
	await wait_until(func(): return wr.get_ref() == null, 8.0)
	NoiseSystem.noise_emitted.disconnect(on_noise)
	var restored := all.all(func(i): return _overlays(i) == before[i]) and _overlays(late).all(func(o): return o == null)
	var calm := [open_one, hidden, late].all(func(i): return i.current_state() == &"Idle" or i.current_state() == &"Wander" or i.current_state() == &"Return")
	var heard := noises.filter(func(e: NoiseEvent): return e.position.distance_to(p.global_position) < 3.0).size()
	check(wr.get_ref() == null and restored and calm and heard == 0 and caster.cooldown_left(&"hive_sense") > 0.0,
		"after 6 s the sense ends: every body looks as before, nobody was alerted, Zhen made no sound; the power recharges")
	Damageable.god_mode = false
