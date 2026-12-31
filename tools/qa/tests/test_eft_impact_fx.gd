extends "res://tools/qa/test_case.gd"
## WP-093 stage 2 (D-180): what a hit looks like (ImpactFx).
## - Kinds by what was struck: a hit zone is flesh (blood); the world by its surface: steel sparks, wood splinters,
##   a rain puddle splashes, grass kicks up dirt, concrete and asphalt puff dust.
## - A real pistol shot into Lane A's asphalt: a dust burst and a bullet hole on the ground, facing up (projecting
##   down into it); into an infected's torso: blood, and a splat on the ground under it. A hit on a parked car's
##   roof: sparks and a hole that is the car's child (it moves with it).
## - A melee blow on an infected: blood and no hole.
## - Bursts are one-shot and free themselves; at most MAX_BURSTS at once; marks are capped at MAX_DECALS, the oldest
##   going first; the textures are drawn once, with mipmaps.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 1.2, 136.0)

var p : EFTPlayer
var rw : RangedWieldable


func _index(id: StringName) -> int:
	for i in p.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = p.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			return i
	return -1


func _zone(inf: Infected, zone: StringName) -> Node3D:
	for hz in inf.find_children("", "HitZone", true, false):
		if (hz as HitZone).zone == zone:
			return hz.get_parent() as Node3D
	return null


## Aims the camera at [param target] and fires once; returns the new marks.
func _shoot_at(target: Vector3) -> Array:
	var before := ImpactFx.decals.filter(func(d): return is_instance_valid(d)).size()
	place_player(p, p.global_position, target)   # the eye ray on the target
	rw.spread_scale = 0.0
	rw._cooldown = 0.0
	rw.fire()
	await frames(2)
	var live := ImpactFx.decals.filter(func(d): return is_instance_valid(d))
	return live.slice(before)


func physics_frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.start_new_game(REGION)
	var region := await wait_for_scene("TaipeiRegion", 90.0)
	await frames(30)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	p = find_player() as EFTPlayer
	for n in ["SurvivalNeeds", "Infection", "Fatigue"]:
		p.get_node(n).enabled = false
	rw = p.get_node("Neck/Head/Wieldables/Ranged") as RangedWieldable

	# Kinds by what was struck (a scene of its own beside the region: a steel plate, wood, grass, concrete).
	var root := Node3D.new()
	region.add_child(root)
	root.global_position = Vector3(0, 200.0, 0)
	var k := MeshKit.new()
	k.box("steel_plate", Vector3(0, 0, 0), Vector3(2, 0.2, 2))
	k.box("wood_floor", Vector3(4, 0, 0), Vector3(2, 0.2, 2))
	k.box("grass", Vector3(8, 0, 0), Vector3(2, 0.2, 2))
	k.box("concrete", Vector3(12, 0, 0), Vector3(2, 0.2, 2))
	k.build_into(root, "Kit", true, 1)
	await physics_frames(3)
	var kinds := []
	for x in [0.0, 4.0, 8.0, 12.0]:
		kinds.append(ImpactFx.kind_for(get_tree(), null, root.global_position + Vector3(x + 0.3, 0.1, 0.2), Vector3.DOWN))
	root.queue_free()
	var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	region.add_child(inf)
	inf.global_position = NavigationServer3D.map_get_closest_point(region.get_world_3d().navigation_map, SPOT + Vector3(0, 0, -7.0))
	await frames(5)
	var torso := _zone(inf, HitZone.TORSO)
	check(kinds == [&"sparks", &"splinters", &"dirt", &"dust"] and ImpactFx.kind_for(get_tree(), torso, torso.global_position, Vector3.FORWARD) == &"blood",
		"kinds by what was struck: steel %s, wood %s, grass %s, concrete %s; an infected's torso blood" % kinds)

	# The pistol.
	place_player(p, SPOT, SPOT + Vector3(0, 0, -5))
	await wait_until(func(): return p.is_on_floor(), 3.0)
	p.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(&"gang_pistol", 1))
	var gun := p.inventory_data.inventory_slots[_index(&"gang_pistol")].inventory_item as RangedWeaponItemPD
	gun.charge_current = 10.0
	p.inventory_data.use_slot_data(_index(&"gang_pistol"))
	await seconds(1.0)
	ImpactFx.counts.clear()
	var ground := await _shoot_at(p.global_position + Vector3(0.6, -0.9, -3.0))
	var dust_burst := get_tree().current_scene.find_children("Impact_dust", "CPUParticles3D", true, false).size()
	var hole : Decal = ground[0] if ground.size() == 1 else null
	check(ImpactFx.counts.get(&"dust", 0) == 1 and dust_burst == 1 and hole != null and hole.name.begins_with("Mark_hole")
		and hole.global_basis.y.dot(Vector3.UP) > 0.95 and hole.get_parent() == get_tree().current_scene and hole.texture_albedo != null,
		"a shot into Lane A: a dust burst and a bullet hole on the ground, facing up (%s)" % [ImpactFx.counts])

	var car := (region.find_child("XinyiSouth", true, false) as XinyiSouth).car
	# A shot that lands on the car's roof (the hit as the weapon reports it).
	var space : PhysicsDirectSpaceState3D = (region as Node3D).get_world_3d().direct_space_state
	var roof := space.intersect_ray(PhysicsRayQueryParameters3D.create(car.global_position + Vector3(0, 5, 0), car.global_position, 1))
	ImpactFx.counts.clear()
	var n0 := ImpactFx.decals.filter(func(d): return is_instance_valid(d)).size()
	ImpactFx.impact(get_tree(), roof.get("collider"), roof.get("position", car.global_position), Vector3.DOWN)
	var on_car := ImpactFx.decals.filter(func(d): return is_instance_valid(d)).slice(n0)
	var car_hole : Decal = on_car[0] if on_car.size() == 1 else null
	check(ImpactFx.counts.get(&"sparks", 0) == 1 and car_hole != null and car_hole.get_parent() == car,
		"a shot on the parked car's roof: sparks, and a hole that moves with the car (%s)" % [ImpactFx.counts])

	place_player(p, inf.global_position + Vector3(0, 0.9, 5.0), inf.global_position)
	inf.stop()
	await seconds(0.4)
	ImpactFx.counts.clear()
	var on_inf := await _shoot_at(_zone(inf, HitZone.TORSO).global_position)
	var splat : Decal = on_inf[0] if on_inf.size() == 1 else null
	check(ImpactFx.counts.get(&"blood", 0) == 1 and splat != null and splat.name.begins_with("Mark_blood") and splat.global_position.y < inf.global_position.y + 0.3
		and splat.global_basis.y.dot(Vector3.UP) > 0.95 and get_tree().current_scene.find_children("Impact_blood", "CPUParticles3D", true, false).size() == 1,
		"a shot into an infected's torso: a spray of blood and a splat on the ground under it (%s)" % [ImpactFx.counts])

	# A melee blow.
	var melee := p.get_node("Neck/Head/Wieldables/Melee") as MeleeWieldable
	ImpactFx.counts.clear()
	var marks_before := ImpactFx.decals.filter(func(d): return is_instance_valid(d)).size()
	ImpactFx.impact(get_tree(), torso, torso.global_position, Vector3.FORWARD, false)
	var wood_marks := ImpactFx.decals.filter(func(d): return is_instance_valid(d)).size()
	var door := StaticBody3D.new()
	region.add_child(door)
	door.set_meta(&"footstep_surface", &"wood")
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1, 2, 0.1)
	cs.shape = bs
	door.add_child(cs)
	door.global_position = p.global_position + Vector3(0, 1.0, -2.0)
	await physics_frames(2)
	var marks_mid := ImpactFx.decals.filter(func(d): return is_instance_valid(d)).size()
	var blow := ImpactFx.impact(get_tree(), door, door.global_position + Vector3(0, 0, 0.05), Vector3.FORWARD, false)
	var after := ImpactFx.decals.filter(func(d): return is_instance_valid(d)).size()
	check(ImpactFx.counts.get(&"blood", 0) == 1 and wood_marks == marks_before + 1 and blow == &"splinters" and after == marks_mid
		and melee.has_method("_try_hit"),
		"a blow on flesh bleeds (a splat), a blow on a wooden door splinters and leaves no hole")
	door.queue_free()

	# Bursts free themselves; caps.
	await seconds(1.2)
	var left := get_tree().current_scene.find_children("Impact_*", "CPUParticles3D", true, false).size()
	ImpactFx.bursts.clear()
	var made := 0
	for i in ImpactFx.MAX_BURSTS + 6:
		if ImpactFx.burst(get_tree(), SPOT + Vector3(0, 1, 0), Vector3.UP, &"dust") != null:
			made += 1
	var first : Decal = null
	for i in ImpactFx.MAX_DECALS + 10:
		var d := ImpactFx.mark(get_tree(), SPOT + Vector3(i * 0.2, 0.02, 0), Vector3.UP, &"hole", 0.1)
		if i == 0:
			first = d
	await frames(2)
	var live := ImpactFx.decals.filter(func(d): return is_instance_valid(d)).size()
	var tex := ImpactFx.texture(&"blood")
	check(left == 0 and made == ImpactFx.MAX_BURSTS and live == ImpactFx.MAX_DECALS and !is_instance_valid(first)
		and tex.get_image().has_mipmaps() and ImpactFx.texture(&"blood") == tex,
		"bursts free themselves (%d left); at most %d at once (%d made); marks capped at %d, the oldest gone; textures drawn once, with mipmaps"
		% [left, ImpactFx.MAX_BURSTS, made, ImpactFx.MAX_DECALS])
	inf.queue_free()
