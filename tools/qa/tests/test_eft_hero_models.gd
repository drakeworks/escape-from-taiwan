extends "res://tools/qa/test_case.gd"
## WP-135: hero models (D-097). The packs the user uploaded replace the code-built and placeholder models:
## the project's own people and infected (WP-168, one model per variant);
## the project's own cars (WP-202) for every parked, left and driven car and the garbage truck;
## Quaternius street trees; Quaternius bin bags. All recorded in assets/LICENSES.md.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"


func run() -> void:
	# Catalog: the infected variants and the survivors use the people built by tools/assets/people.
	var cat := AssetCatalog.shared()
	var paths := {}
	for id in [&"character.infected_base", &"character.infected_runner", &"character.infected_brute", &"character.infected_crawler",
			&"character.survivor_a", &"character.survivor_b", &"character.humanoid_base"]:
		paths[id] = String(cat.entries[String(id)].path).get_file()
	var variants := {}
	for v in ["walker", "variants/runner", "variants/brute", "variants/crawler"]:
		variants[v] = (load("res://game/characters/infected/%s.tres" % v) as InfectedSettings).catalog_id
	var files := paths.values()
	var different := {}
	for f in files:
		different[f] = true
	check(different.size() >= 6 and paths.keys().all(func(id): return String(cat.entries[String(id)].path).begins_with("res://assets/people/"))
		and variants["variants/brute"] == &"character.infected_brute" and variants["variants/crawler"] == &"character.infected_crawler",
		"infected: walker %s, runner %s, brute %s, crawler %s (crawling); survivors %s, %s" % [paths[&"character.infected_base"], paths[&"character.infected_runner"],
			paths[&"character.infected_brute"], paths[&"character.infected_crawler"], paths[&"character.survivor_a"], paths[&"character.survivor_b"]])
	var lic := FileAccess.get_file_as_string("res://assets/LICENSES.md")
	check(["quaternius_zombie_apocalypse", "car_models_generated", "quaternius_ultimate_nature"].all(func(k): return lic.contains("| `%s` |" % k))
		and ["ZombieApocalypse", "UltimateNature"].all(func(d): return FileAccess.file_exists("res://assets/Models/Quaternius/%s/License.txt" % d)),
		"the packs (CC0) and the project's cars are in assets/LICENSES.md with their licence files")

	# Cars: every paint key gives one of the project's own cars (WP-202), of real size, in its paint.
	var sizes := {}
	var bad := []
	for colour in VehicleModels.PAINT:
		var m := T101Parking.car_mesh(colour)
		var a := m.get_aabb()
		sizes[colour] = "%.1fx%.1fx%.1f" % [a.size.x, a.size.y, a.size.z]
		var mat := m.surface_get_material(0) as ShaderMaterial
		if mat == null or !mat.shader.resource_path.ends_with("vehicle.gdshader") or a.size.z < 4.0 or a.size.z > 5.0 or a.size.x > 2.3 or absf(a.position.y) > 0.02:
			bad.append(colour)
	check(bad.is_empty() and VehicleModels.PAINT.size() >= 6, "cars of 4 to 5 m, on the ground %s (bad: %s)" % [sizes, bad])

	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var region := get_tree().current_scene

	# The drivable car and the garbage truck.
	var car := region.find_child("*", true, false) as Node
	for n in region.find_children("*", "DrivableCar", true, false):
		if (n as DrivableCar).body_kind == &"sedan":   # not the scooter beside it (WP-060)
			car = n
	var body := car.get_node_or_null("Body") as MeshInstance3D
	var wheels := car.find_children("*", "VehicleWheel3D", true, false)
	var wheel_meshes : Array = wheels.filter(func(w): return w.get_child_count() > 0 and (w.get_child(0) as MeshInstance3D).mesh is ArrayMesh)
	check(car is DrivableCar and body != null and body.mesh.get_aabb().size.z > 4.0 and wheel_meshes.size() == 4,
		"the drivable car is the sedan (%.1f m) on 4 modelled wheels" % [body.mesh.get_aabb().size.z if body else 0.0])
	var truck := region.find_child("GarbageTruck", true, false) as GarbageTruck
	var tm := truck.get_node("TruckMesh") as MeshInstance3D
	var tmat := tm.mesh.surface_get_material(0) as ShaderMaterial
	var tsize := tm.mesh.get_aabb().size
	check(tmat != null and (tmat.get_shader_parameter("paint") as Color).is_equal_approx(GarbageTruck.YELLOW) and absf(tsize.z - GarbageTruck.LENGTH) < 0.2,
		"the garbage truck is Taipei's yellow one, %.1f m long, loading at the back" % tsize.z)

	# Street trees and bin bags.
	var trees := region.find_children("Trees_*_near", "MultiMeshInstance3D", true, false)
	var far_trees := region.find_children("Trees_*_far", "MultiMeshInstance3D", true, false)
	var far_cheap : bool = far_trees.size() > 0 and far_trees.all(func(t): return (t as MultiMeshInstance3D).multimesh.mesh != (trees[0] as MultiMeshInstance3D).multimesh.mesh)
	var tree_mesh := (trees[0] as MultiMeshInstance3D).multimesh.mesh if trees.size() else null
	var mats := []
	var tris := 0
	if tree_mesh:
		for s in tree_mesh.get_surface_count():
			mats.append(tree_mesh.surface_get_material(s))
			tris += (tree_mesh as ArrayMesh).surface_get_array_index_len(s) / 3 if (tree_mesh as ArrayMesh).surface_get_format(s) & Mesh.ARRAY_FORMAT_INDEX else (tree_mesh as ArrayMesh).surface_get_array_len(s) / 3
	check(tree_mesh != null and mats.has(StreetKit.leaf_material()) and tris > 1000 and tree_mesh.get_aabb().size.y > 6.5 and far_cheap,
		"street trees are camphors in a planter (%d triangles, %.1f m tall), their leaves cut out of leaves.png; beyond %.0f m the light one" % [tris, tree_mesh.get_aabb().size.y if tree_mesh else 0.0, T101SiteBuilder.PROP_SHADOW_RANGE])
	var d := region.find_child("Dressing", true, false) as XinyiSouthDressing
	check(d.bags.multimesh.mesh is ArrayMesh and !(d.bags.multimesh.mesh is SphereMesh), "the dropped rubbish is Quaternius bin bags")

	# An infected in the district: the Quaternius zombie, with hit zones on its own bones.
	var pop := PopulationManager.find(get_tree())
	var map := (truck as Node3D).get_world_3d().navigation_map
	var inf : Infected = pop.spawn_at(NavigationServer3D.map_get_closest_point(map, Vector3(-40.0, 0.3, 160.0))) if pop else null
	await frames(5)
	var zones := []
	if inf:
		for z in inf.hit_zones:
			if BoneFollow.bone_of(z.get_parent()) != "":
				zones.append(BoneFollow.bone_of(z.get_parent()))
		inf.queue_free()
	check(inf != null and zones.has("Head") and zones.has("Torso") and zones.size() >= 10,
		"a spawned infected wears the zombie model with hit zones on its bones (%d zones: head, torso, limbs)" % zones.size())
