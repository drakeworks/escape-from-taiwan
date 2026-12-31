extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 400
## WP-168: the people. Everyone in the catalogue has a body of their own size with every clip; everyone the story names
## has their own look, not a neighbour's; ordinary infected come in several looks, and a body keeps the one it got.
## The movement sweep's animation part (D-268): at the speed the catalogue gives a walk or run, the foot on the ground
## stays where it is (sliding feet), proven on a planted fault; and nobody's limbs reach far out of their body while
## they stand, walk or run (limbs through walls).
const STORY := ["zhen", "ah_hui", "kao", "maya", "captain_chen", "dr_lin", "lulu", "amy", "jun", "victor", "ko", "ho", "fei", "wang", "sister_hsu", "mr_wu", "ting", "porter", "clerk"]
const SLIDE := 0.22        # of the speed: how much a planted foot may drift
const REACH := 0.62        # m from the middle of the body: hands and feet while standing, walking, running

func _visual(id: StringName) -> HumanoidVisual:
	var v := (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
	v.catalog_id = id
	get_tree().root.add_child(v)
	return v


## [drift of a planted foot as a share of the speed, furthest hand or foot from the middle] over one round of [param clip].
func _gait(v: HumanoidVisual, clip: StringName, speed: float) -> Array:
	var sk := v.skeleton()
	var an := v.animation_player.get_animation(v.clip_name(clip))
	var feet := [sk.find_bone("Foot.L"), sk.find_bone("Foot.R")]
	var ends := feet + [sk.find_bone("Wrist.L"), sk.find_bone("Wrist.R")]
	var dt := 1.0 / 30.0
	var pts := []
	var reach := 0.0
	v.play(clip, 0.0)
	var t := 0.0
	while t < an.length:
		v.animation_player.seek(t, true)
		var row := []
		for b in ends:
			var p := (sk.global_transform * sk.get_bone_global_pose(b)).origin
			row.append(p)
			reach = maxf(reach, Vector2(p.x - v.global_position.x, p.z - v.global_position.z).length())
		pts.append(row)
		t += dt
	var drift := []
	for k in 2:
		var low := 9.0
		for r in pts:
			low = minf(low, r[k].y)
		for i in range(1, pts.size()):
			if pts[i][k].y < low + 0.02 and pts[i - 1][k].y < low + 0.02:
				# The model looks down -z: walking at speed carries it that way, so a planted foot goes back at speed.
				drift.append(absf((pts[i][k].z - pts[i - 1][k].z) / dt - speed) / speed)
	drift.sort()
	return [drift[drift.size() / 2] if drift.size() else 9.0, reach]


func run() -> void:
	# The engine imports a model again only when its .gltf changes, not its .bin: whoever writes one stamps the .bin's fingerprint in the .gltf (WP-220).
	var stale := []
	var stamped := 0
	for dir : String in ["res://assets/people", "res://assets/items", "res://assets/vehicles"]:
		for f in DirAccess.get_files_at(dir) if DirAccess.dir_exists_absolute(dir) else PackedStringArray():
			if f.ends_with(".gltf") and FileAccess.file_exists(dir + "/" + f.get_basename() + ".bin"):
				var said := String((JSON.parse_string(FileAccess.get_file_as_string(dir + "/" + f)) as Dictionary).asset.get("generator", "")).get_slice(" ", 1)
				stamped += 1
				if said != FileAccess.get_md5(dir + "/" + f.get_basename() + ".bin").left(12):
					stale.append(f)
	check(stamped > 60 and stale.is_empty(), "%d models carry the fingerprint of their data %s" % [stamped, stale.slice(0, 6)])
	# WP-222: everybody comes with three lighter versions, each a good deal lighter than the last, that the import script makes levels of detail of (whether an import kept them is
	# asked with a renderer: tools/build/check_lods.gd, before every build); a head has its surfaces, and hair has the material that knows how light runs along it.
	var heavy := []
	var people := 0
	for file in DirAccess.get_files_at("res://assets/people"):
		if !file.ends_with(".gltf"):
			continue
		people += 1
		var j := JSON.parse_string(FileAccess.get_file_as_string("res://assets/people/" + file)) as Dictionary
		var n := []
		for m: Dictionary in j.meshes:
			var sum := 0
			for prim: Dictionary in m.primitives:
				sum += int(j.accessors[int(prim.indices)].count) / 3
			n.append(sum)
		var how := FileAccess.get_file_as_string("res://assets/people/" + file + ".import")
		if n.size() != 4 or n[0] > 64000 or n[1] > n[0] * 0.6 or n[2] > n[1] * 0.6 or n[3] > n[2] * 0.8 or n[3] < 700 or !how.contains("far.gd") or !j.materials.any(func(m: Dictionary) -> bool: return m.name == "Head"):
			heavy.append([file, n, how.contains("far.gd")])
	check(people >= 63 and heavy.is_empty(), "%d people, each in full and in three lighter versions %s" % [people, heavy.slice(0, 5)])
	var cat := AssetCatalog.shared()
	var ids := cat.entries.keys().filter(func(k): return cat.entries[k].kind == "character")
	var bad := []
	var paths := {}
	for id in ids:
		var v := _visual(StringName(id))
		await frames(1)
		var missing := AssetCatalog.REQUIRED_CLIPS.filter(func(c): return !v.has_clip(c))
		var h := v.visual_aabb().size.y
		if v.is_placeholder or v.skeleton() == null or missing.size() or h < 1.5 or h > 2.1:
			bad.append([id, v.is_placeholder, missing, snappedf(h, 0.01)])
		v.queue_free()
		await frames(1)
	check(ids.size() >= 30 and bad.is_empty(), "%d people, each with a body and every clip %s" % [ids.size(), bad])
	for w in STORY:
		paths[cat.entries.get("character." + w, {}).get("path", "")] = w
	check(paths.size() == STORY.size() and !paths.has(""), "%d of %d people of the story have a look of their own" % [paths.size(), STORY.size()])

	var slide := []
	var far := []
	for id in ids:
		var v := _visual(StringName(id))
		await frames(1)
		for clip in [&"idle", &"walk", &"run"]:
			var speed := float(v.entry().clip_speeds.get(String(clip), 1.0))
			var g := _gait(v, clip, speed)
			if clip != &"idle" and !String(id).contains("crawler") and g[0] > SLIDE:
				slide.append([id, clip, snappedf(g[0], 0.01)])
			if !String(id).contains("crawler") and g[1] > REACH + (0.35 if String(id).contains("infected") else 0.0):
				far.append([id, clip, snappedf(g[1], 0.01)])
		v.queue_free()
		await frames(1)
	check(slide.is_empty(), "walking and running, a planted foot stays put (within %d%% of the speed) %s" % [int(SLIDE * 100), slide])
	check(far.is_empty(), "standing, walking and running, hands and feet keep within %.2f m of the body (an infected's reach: %.2f) %s" % [REACH, REACH + 0.35, far])
	var f := _visual(&"character.neighbour")
	await frames(1)
	var fault := _gait(f, &"walk", float(f.entry().clip_speeds.walk) * 1.6)
	check(fault[0] > SLIDE, "a planted fault, the walk at 1.6 times its speed, is caught (%d%%)" % int(fault[0] * 100))
	f.queue_free()

	# The ordinary infected: several looks, and each body keeps its own.
	var looks := {}
	var kept := true
	var scene := load("res://game/characters/infected/infected.tscn") as PackedScene
	for i in 24:
		var inf := scene.instantiate() as Infected
		inf.position = Vector3(i * 3.0, 0, 0)
		get_tree().root.add_child(inf)
		await frames(1)
		var a := inf.humanoid.catalog_id
		looks[a] = int(looks.get(a, 0)) + 1
		inf.apply_settings()
		kept = kept and inf.humanoid.catalog_id == a and inf.hit_zones.size() >= 9
		inf.queue_free()
		await frames(1)
	check(looks.size() >= 3 and kept, "ordinary infected come in several looks %s; a body keeps its own, hit zones and all" % looks)
