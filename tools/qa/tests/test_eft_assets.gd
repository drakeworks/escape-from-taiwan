extends "res://tools/qa/test_case.gd"
## WP-004: the asset catalog and its wrappers. Catalog data and licences; every character loads through
## HumanoidVisual with its sockets, height, hidden pack props and all required clips (which play and
## move the rig); infected extras; weapons and arms sockets and sizes; placeholders for missing or broken
## entries; swapping a model by changing one catalog entry.

const CHARACTERS := [&"character.humanoid_base", &"character.survivor_a", &"character.survivor_b", &"character.infected_base"]
const WEAPONS := {&"weapon.baseball_bat": [0.65, 0.85], &"weapon.chef_cleaver": [0.2, 0.35], &"weapon.steering_wheel_lock": [0.45, 0.7], &"weapon.steel_pipe": [0.7, 0.9]}
const LICENSES := "res://assets/LICENSES.md"


func _visual(scene_path: String, id: StringName) -> CatalogVisual:
	var v := (load(scene_path) as PackedScene).instantiate() as CatalogVisual
	v.catalog_id = id
	get_tree().root.add_child(v)
	return v


func run() -> void:
	var cat := AssetCatalog.shared()
	var errs := cat.validate() if cat else ["no catalog"]
	var ids := CHARACTERS + WEAPONS.keys() + [&"arms.first_person"]
	check(cat != null and errs.is_empty() and ids.all(func(i): return AssetCatalog.has_id(i)),
		"catalog loads, validates and has %d entries (errors %s)" % [cat.entries.size() if cat else 0, errs])

	# Licences: every entry's key is documented; every imported pack file is listed with its LICENSE.txt.
	var lic := FileAccess.get_file_as_string(LICENSES)
	var undocumented := []
	for id in cat.entries:
		var key : String = cat.entries[id].license
		if !lic.contains("| `%s` |" % key):
			undocumented.append(id)
	var unlisted := []
	for dir in ["assets/people", "assets/Models/Quaternius/ZombieApocalypse"]:
		if !lic.contains("`%s/" % dir):
			unlisted.append(dir)
	check(undocumented.is_empty() and unlisted.is_empty() and lic.contains("CC0"),
		"assets/LICENSES.md covers every entry and every imported model, with the pack licences alongside %s %s" % [undocumented, unlisted])

	# Characters.
	var bad := []
	var heights := []
	var vis : Array[HumanoidVisual] = []
	for id in CHARACTERS:
		var v := _visual("res://game/characters/humanoid/humanoid_visual.tscn", id) as HumanoidVisual
		vis.append(v)
		await frames(2)
		var h := v.visual_aabb().size.y
		heights.append(snappedf(h, 0.01))
		var socks_ok := ["hand_r", "hand_l", "head"].all(func(s): return BoneFollow.bone_of(v.socket(s)) != "")
		var missing_clips := AssetCatalog.REQUIRED_CLIPS.filter(func(c): return !v.has_clip(c))
		var hidden_ok : bool = v.entry().hide.all(func(n): return !(v.model.find_child(n, true, false) as Node3D).visible)
		if v.is_placeholder or v.skeleton() == null or !socks_ok or !missing_clips.is_empty() or !hidden_ok or h < 1.55 or h > 1.95:
			bad.append([id, v.is_placeholder, socks_ok, missing_clips, hidden_ok, h])
	check(bad.is_empty(), "characters load with skeleton, hand_r/hand_l/head sockets, all required clips, pack props hidden, height %s m %s" % [heights, bad])

	# Clips play, loop where they should and move the rig.
	var v0 := vis[0]
	v0.play(&"idle", 0.0)
	await seconds(0.3)
	var head_idle := v0.socket("head").global_position
	var idle_loops := v0.animation_player.get_animation(v0.clip_name(&"idle")).loop_mode == Animation.LOOP_LINEAR
	v0.play(&"death_1", 0.0)
	await seconds(2.0)
	var head_dead := v0.socket("head").global_position
	v0.play(&"walk", 0.0)
	await seconds(0.25)
	var hand_a := v0.socket("hand_r").global_position
	await seconds(0.25)
	var hand_b := v0.socket("hand_r").global_position
	check(idle_loops and head_dead.y < head_idle.y - 0.5 and hand_a.distance_to(hand_b) > 0.01 and v0.current_clip() == v0.clip_name(&"walk"),
		"clips play: idle loops, the death clip lowers the head (%.2f -> %.2f m), walking swings the hands" % [head_idle.y, head_dead.y])
	var inf := vis[3]
	# WP-135: the Quaternius zombies have a shambling walk and attack-ready idle; the crawler crawls. (The
	# KayKit skeleton's rise and lie clips were never used in play and have no Quaternius counterpart.)
	var crawler := _visual("res://game/characters/humanoid/humanoid_visual.tscn", &"character.infected_crawler") as HumanoidVisual
	await frames(2)
	check(inf.has_clip(&"shamble") and inf.has_clip(&"idle_combat") and inf.clip_name(&"walk") == inf.clip_name(&"shamble")
		and crawler.has_clip(&"crawl") and crawler.clip_name(&"walk") == "Crawl",
		"the infected have a shambling walk and an attack-ready idle; the crawler crawls")
	crawler.queue_free()

	# Weapons and arms.
	var wbad := []
	var lens := {}
	for id in WEAPONS:
		var w := _visual("res://game/assets/weapon_visual.tscn", id)
		await frames(1)
		var g := w.socket("grip")
		var t := w.socket("tip")
		var len := g.global_position.distance_to(t.global_position) if g and t else 0.0
		lens[id] = snappedf(len, 0.01)
		var r : Array = WEAPONS[id]
		if w.is_placeholder or len < r[0] or len > r[1] or w.visual_aabb().size.length() < len:
			wbad.append(id)
		w.queue_free()
	check(wbad.is_empty(), "improvised weapon models with grip and tip sockets, grip-to-tip %s %s" % [lens, wbad])
	var arms := _visual("res://game/assets/fp_arms_visual.tscn", &"arms.first_person")
	await frames(1)
	check(!arms.is_placeholder and arms.socket("hand_r") != null and arms.socket("hand_l") != null and arms.socket("hand_r").position.x > 0.0,
		"first-person arms placeholder with hand_r / hand_l sockets")
	arms.queue_free()

	# Placeholders: unknown ID and broken path never break a scene.
	var unknown := _visual("res://game/characters/humanoid/humanoid_visual.tscn", &"character.does_not_exist") as HumanoidVisual
	cat.entries["weapon.qa_broken"] = {"kind": "weapon", "path": "res://nope/missing.glb", "sockets": {"grip": "Grip", "tip": "Tip"}, "license": "project"}
	var broken := _visual("res://game/assets/weapon_visual.tscn", &"weapon.qa_broken")
	await frames(1)
	cat.entries.erase("weapon.qa_broken")
	check(unknown.is_placeholder and unknown.socket("hand_r") != null and !unknown.play(&"idle") and broken.is_placeholder and broken.socket("tip") != null,
		"a missing entry or model gives a primitive placeholder with the same sockets")
	unknown.queue_free()
	broken.queue_free()

	# Swapping: one entry change swaps the model everywhere; a wrapper can switch IDs at runtime.
	var saved_path : String = cat.entries["weapon.steel_pipe"].path
	cat.entries["weapon.steel_pipe"].path = cat.entries["weapon.baseball_bat"].path
	var swapped := _visual("res://game/assets/weapon_visual.tscn", &"weapon.steel_pipe")
	await frames(1)
	var bat_len := swapped.socket("grip").global_position.distance_to(swapped.socket("tip").global_position)
	cat.entries["weapon.steel_pipe"].path = saved_path
	var changes := []
	swapped.model_changed.connect(func(m): changes.append(m))
	swapped.catalog_id = &"weapon.chef_cleaver"
	await frames(1)
	var cl_len := swapped.socket("grip").global_position.distance_to(swapped.socket("tip").global_position)
	check(is_equal_approx(snappedf(bat_len, 0.01), lens[&"weapon.baseball_bat"]) and changes.size() == 1 and is_equal_approx(snappedf(cl_len, 0.01), lens[&"weapon.chef_cleaver"])
		and swapped.get_child_count() == 1,
		"changing one catalog entry swaps the model; changing a wrapper's ID rebuilds it in place")
	swapped.queue_free()
	for v in vis:
		v.queue_free()

	# WP-175 (KI-048): the imported characters' prop attachments become BoneFollow followers (BoneAttachment3D logs
	# engine errors with the release templates): none left, the props kept by name and visibility, and a
	# visible one follows its bone.
	var left := 0
	var followers := 0
	var hidden_kept := true
	for id in cat.entries:
		if cat.entries[id].get("kind", "") != "character":
			continue
		var m := AssetCatalog.instantiate(StringName(id), "character")
		left += m.find_children("*", "BoneAttachment3D", true, false).size()
		for sk in m.find_children("*", "Skeleton3D", true, false):
			var f := sk.get_node_or_null(^"BoneFollow") as BoneFollow
			if f:
				followers += f.followers.size()
		for n in cat.entries[id].get("hide", []):
			var h := m.find_child(n, true, false) as Node3D
			if h == null or h.visible:
				hidden_kept = false
		HeadlessMeshKeeper.free_offtree(m)
	# WP-168: the people carry no props of their own; what a guard holds (the entry's "held") follows the hand.
	var gv := _visual("res://game/characters/humanoid/humanoid_visual.tscn", &"character.penglai_guard") as HumanoidVisual
	await frames(2)
	var rifle := gv.find_child("Rifle", true, false) as Node3D
	var held := rifle != null and BoneFollow.bone_of(rifle.get_parent()) == "Wrist.R"
	check(left == 0 and held and hidden_kept,
		"catalog characters have no BoneAttachment3D (%d left, %d followers); a guard's rifle follows the hand (%s), hidden props stay hidden" % [left, followers, held])
