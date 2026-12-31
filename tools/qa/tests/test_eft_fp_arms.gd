extends "res://tools/qa/test_case.gd"
## WP-145 (D-211), WP-220: the first-person arms. The catalog's arms are fp_arms.tscn (FPArms: Zhen's own two arms, a bone in every joint of every
## finger), the hand sockets where every grip expects them; each hand closes round the handle line without entering it; a two-handed bat puts the left hand
## on the handle above the right, the shotgun on its fore-end, a one-handed cleaver hides the left arm; clothing shows on both arms, and a long sleeve covers the watch;
## what he holds is drawn as his hands are (InHand).

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 1.2, 140.0)
const PARTS := ["Sleeve", "SleeveLong", "Forearm", "Hand"]

var p : EFTPlayer


func _wield(id: StringName) -> Node3D:
	var inv := p.inventory_data
	inv.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item).id == id:
			inv.use_slot_data(i)
			break
	await seconds(1.2)
	return (p.get_node("Neck/Head/FPRig") as FPWeaponRig).wielded_node()


func _tris(m: Node3D) -> int:
	var n := 0
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var mesh := (mi as MeshInstance3D).mesh
		for s in mesh.get_surface_count():
			var a := mesh.surface_get_arrays(s)
			var idx = a[Mesh.ARRAY_INDEX]
			n += (idx.size() if idx != null else (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	return n


## How the hand of [param side] lies round a handle: sides of it with flesh within 2 cm (of 4), points touching it (3 mm), how deep the deepest goes in (m).
func _flesh(m: FPArms, side: int, at: Vector3, axis: Vector3, r: float) -> Dictionary:
	var mi := m.part(side, "Hand")
	var skel := m.arms[side].skel as Skeleton3D
	var arr := mi.mesh.surface_get_arrays(0)
	var vs : PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var js : PackedInt32Array = arr[Mesh.ARRAY_BONES]
	var ws : PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
	var per := js.size() / vs.size()
	var skin := mi.skin
	var by := []
	var to := m.global_transform.affine_inverse() * skel.global_transform
	for b in skin.get_bind_count():
		var bone := skin.get_bind_bone(b)
		if bone < 0:
			bone = skel.find_bone(skin.get_bind_name(b))
		by.append(to * skel.get_bone_global_pose(bone) * skin.get_bind_pose(b))
	var u := axis.cross(Vector3.UP).normalized()
	var v := axis.cross(u)
	var sides := {}
	var deepest := 0.0
	var touching := 0
	for i in vs.size():
		var q := Vector3.ZERO
		for k in per:
			if ws[i * per + k] > 0.0:
				q += ((by[js[i * per + k]] as Transform3D) * vs[i]) * ws[i * per + k]
		var d := q - at
		if absf(d.dot(axis)) > 0.06:
			continue
		var x := Vector2(d.dot(u), d.dot(v))
		deepest = maxf(deepest, r - x.length())
		if x.length() < r + 0.003:
			touching += 1
		if x.length() < r + 0.02:
			sides[int(posmod(roundi(x.angle() / (PI / 2.0)), 4))] = true
	return {"sides": sides.size(), "deepest": deepest, "touching": touching}


func run() -> void:
	# The model itself.
	var e := AssetCatalog.entry(&"arms.first_person")
	var m := (load(e.path) as PackedScene).instantiate() as FPArms
	add_child(m)
	var named := [1, -1].all(func(side): return PARTS.all(func(n): return m.part(side, n) != null)) and m.part(-1, "Watch") != null and m.part(1, "Bandage") != null
	var hr := m.get_node("HandR") as Marker3D
	var hl := m.get_node("HandL") as Marker3D
	var tris := _tris(m)
	check(String(e.path).ends_with("models/fp_arms.tscn") and named and hr.position.is_equal_approx(Vector3(0.2, -0.22, -0.56)) and hl.position.is_equal_approx(Vector3(-0.2, -0.22, -0.56)) and tris > 1500 and tris < 40000,
		"the catalog arms are Zhen's own: sleeves, forearms, hands and a watch, hand sockets in place, %d triangles" % tris)
	# Each hand closes round the handle's line, whatever its thickness: flesh on every side of it, and next to none inside.
	var bad := []
	for side in [1, -1]:
		for r in [0.0135, 0.019, 0.026, 0.045]:
			var at := Vector3(0.2 * side, -0.22, -0.56)
			m.hold(side, at, Vector3(0.0, 0.25, -1.0).normalized(), HandPoses.fist_for(r), r, Vector3.ZERO)
			var f := _flesh(m, side, at, Vector3(0.0, 0.25, -1.0).normalized(), r)
			if f.sides < (4 if r < 0.04 else 3) or f.deepest > 0.004 or f.touching < 40:
				bad.append("%d %.3f %s" % [side, r, f])
	check(bad.is_empty(), "each hand closes round its handle, thin or thick, and does not enter it (%s)" % [bad])
	m.queue_free()

	# In the game.
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	var rig := p.get_node("Neck/Head/FPRig") as FPWeaponRig
	place_player(p, SPOT, SPOT + Vector3(0, 0, -10))
	await wait_until(func(): return p.is_on_floor(), 3.0)
	var left := rig.arms.model.find_child("ArmL", true, false) as Node3D
	var bat := await _wield(&"baseball_bat")
	await frames(2)
	var gp : Vector3 = rig.left_grip_point(bat)
	var lh : Vector3 = rig.left_hand_global()
	var v := bat.get("visual") as CatalogVisual
	var g := v.socket(&"grip").global_position
	var tip := v.socket(&"tip").global_position
	var along := (gp - g).dot((tip - g).normalized())
	var off_line := (gp - g).cross((tip - g).normalized()).length()
	var rh := rig.arms.socket(&"hand_r").global_position
	check(left.visible and lh.distance_to(gp) < 0.02 and absf(along - FPWeaponRig.LEFT_ALONG_MELEE) < 0.01 and off_line < 0.005 and rh.distance_to(g) < 0.03,
		"a two-handed bat: the left hand closes on the handle %.2f m above the right (%.3f m off)" % [along, lh.distance_to(gp)])
	var cleaver := await _wield(&"chef_cleaver")
	await frames(2)
	check(!left.visible and !bool(cleaver.get_meta(&"fp_two_handed", false)), "a one-handed cleaver hides the left arm")
	var gun := await _wield(&"police_shotgun")
	await frames(2)
	var gv := gun.get("visual") as CatalogVisual
	var gg := gv.socket(&"grip").global_position
	var mz := gv.socket(&"muzzle").global_position
	var gp2 : Vector3 = rig.left_grip_point(gun)
	var lh2 : Vector3 = rig.left_hand_global()
	var frac := (gp2 - gg).dot(mz - gg) / (mz - gg).length_squared()
	check(left.visible and lh2.distance_to(gp2) < 0.02 and absf(frac - FPWeaponRig.LEFT_ALONG_GUN) < 0.02,
		"the shotgun: the left hand on the fore-end, %.0f%% of the way to the muzzle" % (frac * 100.0))

	# Clothing colours both arms' named parts.
	var inv := p.inventory_data
	for id in [&"leather_jacket", &"work_gloves"]:
		inv.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
		for i in inv.inventory_slots.size():
			var s : InventorySlotPD = inv.inventory_slots[i]
			if s and EFTItemData.of(s.inventory_item).id == id:
				p.equipment.equip_from_inventory(i)
				break
	await frames(2)
	var jacket : Color = Clothing.LOOKS[&"leather_jacket"].color
	var glove : Color = Clothing.LOOKS[&"work_gloves"].color
	var ok := true
	var am := rig.arms_model()
	for side in [1, -1]:
		for pair in [["Sleeve", jacket], ["SleeveLong", jacket], ["Hand", glove]]:
			var mat := am.part(side, pair[0]).get_active_material(0) as ShaderMaterial
			ok = ok and mat != null and (mat.get_shader_parameter(&"tint") as Color).is_equal_approx(pair[1])
		ok = ok and am.part(side, "SleeveLong").visible and !am.part(side, "Sleeve").visible and !am.part(side, "Forearm").visible
	check(ok and rig.arm_colours() == [jacket, jacket, glove] and !am.part(-1, "Watch").visible, "a leather jacket's long sleeves and work gloves show on both arms; the watch goes under the sleeve")

	# What he holds is drawn as his hands are.
	var plain := []
	for mi : MeshInstance3D in gun.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh and (mi.get_active_material(0) == null or mi.get_active_material(0).resource_path != InHand.HELD):
			plain.append(mi.name)
	var cam := get_viewport().get_camera_3d()
	var at_centre := cam.global_position - cam.global_transform.basis.z * 0.6
	check(plain.is_empty() and InHand.seen_at(cam, at_centre).distance_to(at_centre) < 0.0005, "the shotgun is drawn with the hands' angle of view, before the world (%s)" % [plain])
