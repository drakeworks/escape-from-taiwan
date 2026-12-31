extends "res://tools/qa/test_case.gd"
## WP-147 (D-213), WP-220: hand poses. HandPoses.GRIPS has a hand for every thickness of handle (test_eft_fp_arms looks at the flesh) and for a pistol's grip,
## with the first finger along the frame or not. The pose is read from the item's own model (the part at the grip: its axis and thickness), and where nothing is marked,
## from its triangles. Every weapon gets the pose its handle calls for; in the game the rig takes it, the left hand gets its own, and an item can name its poses.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 1.2, 140.0)
## Every weapon definition's right-hand pose (the grip: the trigger on guns, round the upright slingshot handle).
const EXPECT := {
	"bamboo_spear": &"medium", "baseball_bat": &"thin", "chef_cleaver": &"thin", "electrified_pipe": &"thick",
	"fire_extinguisher": &"thin", "flare_gun": &"trigger", "gang_pistol": &"trigger", "golf_umbrella": &"thin",
	"mrt_hammer": &"thin", "nail_gun": &"trigger", "nailed_bat": &"thin", "police_pistol": &"trigger",
	"police_shotgun": &"trigger", "pvc_cannon": &"trigger", "kitchen_knife": &"thin", "crowbar": &"thin", "slingshot": &"grip", "speargun": &"trigger",
	"steel_pipe": &"thick", "steering_wheel_lock": &"medium", "taped_cleaver": &"thin", "wok": &"thin",
}
const RANGED := ["flare_gun", "gang_pistol", "nail_gun", "police_pistol", "police_shotgun", "pvc_cannon", "slingshot", "speargun"]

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


func run() -> void:
	# The table: whatever lies between two entries is between them; the trigger's first finger is straighter than the grip's.
	var g1 := HandPoses.grip(&"medium", 0.0135)
	var g2 := HandPoses.grip(&"medium", 0.017)
	var g3 := HandPoses.grip(&"medium", 0.01525)
	var mid : float = (g1.fingers[1][0] + g2.fingers[1][0]) * 0.5
	var bent := func(k: StringName) -> float: return HandPoses.GRIPS[k].fingers[0][0] + HandPoses.GRIPS[k].fingers[0][1]
	check(absf(g3.fingers[1][0] - mid) < 0.01 and HandPoses.grip(&"thin", 0.002).at == HandPoses.grip(&"thin", 0.010).at and bent.call(&"trigger") < bent.call(&"grip") * 0.6,
		"a hand for every thickness of handle, and the first finger along a gun's frame (%.0f and %.0f degrees)" % [bent.call(&"trigger"), bent.call(&"grip")])

	# Reading handles from a model.
	var probe := Node3D.new()
	var round_h := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.025
	cyl.bottom_radius = 0.025
	cyl.height = 0.4
	round_h.mesh = cyl
	round_h.rotation.x = PI / 2.0
	probe.add_child(round_h)
	var box_h := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.026, 0.1, 0.04)
	box_h.mesh = box
	box_h.position = Vector3(0, -0.3, 0)
	probe.add_child(box_h)
	add_child(probe)
	var h1 := HandPoses.handle_at(probe, Vector3(0, 0, 0.05))
	var h2 := HandPoses.handle_at(probe, Vector3(0, -0.3, 0))
	var h3 := HandPoses.handle_at(probe, Vector3(0.3, 0, 0))
	var ok := absf(h1.radius - 0.025) < 0.001 and absf((h1.axis as Vector3).z) > 0.99 and HandPoses.pose_for(h1, false, true) == &"thick" \
		and absf((h2.axis as Vector3).y) > 0.99 and HandPoses.pose_for(h2, true, true) == &"trigger" and HandPoses.pose_for(h2, false, true) == &"grip" \
		and HandPoses.pose_for(h2, true, false) != &"trigger" and h3.is_empty() and HandPoses.pose_for(h3, true, true) == &"trigger" and HandPoses.pose_for(h3, false, true) == &"medium" \
		and HandPoses.fist_for(0.012) == &"thin" and HandPoses.fist_for(0.02) == &"medium" and HandPoses.fist_for(0.03) == &"thick"
	probe.queue_free()
	check(ok, "a handle is read from the part at the grip: its axis, its thickness; along the weapon a fist, upright a grip or the trigger (%s, %s, %s)" % [h1, h2, h3])

	# Where nothing is marked, the triangles say how thick it is: a round body 6 cm thick, off the point by a centimetre.
	var body := Node3D.new()
	var can := MeshInstance3D.new()
	var tin := CylinderMesh.new()
	tin.top_radius = 0.06
	tin.bottom_radius = 0.06
	tin.height = 0.5
	can.mesh = tin
	can.rotation.x = PI / 2.0
	can.position = Vector3(0.01, 0, 0)
	body.add_child(can)
	add_child(body)
	var cut := HandPoses.section_at(body, Vector3.ZERO, Vector3.FORWARD)
	var none := HandPoses.section_at(body, Vector3(0.3, 0, 0), Vector3.FORWARD)
	body.queue_free()
	check(!cut.is_empty() and absf(cut.radius - 0.06) < 0.003 and (cut.centre as Vector3).distance_to(Vector3(0.01, 0, 0)) < 0.003 and none.is_empty(),
		"an unmarked body's thickness and middle are read from its triangles (%s)" % [cut])

	# Every weapon's right hand.
	var wrong := []
	for name in EXPECT:
		var d = load("res://game/items/weapons/definitions/%s.tres" % name)
		var id : StringName = d.get("catalog_model_id")
		var model := AssetCatalog.instantiate(id, "weapon")
		add_child(model)
		var socks : Dictionary = AssetCatalog.entry(id).get("sockets", {})
		var g := model.find_child(socks.get("grip", "Grip"), true, false) as Node3D
		var gun : bool = name in RANGED and !(id in HandPoses.NO_TRIGGER)
		var pose := HandPoses.pose_for(HandPoses.handle_at(model, g.position), gun, true)
		if pose != EXPECT[name]:
			wrong.append("%s: %s" % [name, pose])
		model.queue_free()
	check(wrong.is_empty(), "all %d weapons get the pose their handle calls for (wrong: %s)" % [EXPECT.size(), wrong])

	# In the game.
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	var rig := p.get_node("Neck/Head/FPRig") as FPWeaponRig
	place_player(p, SPOT, SPOT + Vector3(0, 0, -10))
	await wait_until(func(): return p.is_on_floor(), 3.0)
	var vis := func(side: StringName) -> Array:
		return [rig.arms_model().holds[1 if side == &"R" else -1].pose]
	await _wield(&"police_pistol")
	await frames(2)
	var pistol : Array = [rig.hand_poses[&"R"], vis.call(&"R")]
	await _wield(&"baseball_bat")
	await frames(2)
	var bat : Array = [rig.hand_poses[&"R"], rig.hand_poses[&"L"], vis.call(&"R"), vis.call(&"L")]
	var shotgun_w := await _wield(&"police_shotgun")
	await frames(2)
	var shotgun : Array = [rig.hand_poses[&"R"], rig.hand_poses[&"L"]]
	check(pistol == [&"trigger", [&"trigger"]] and bat == [&"thin", &"thin", [&"thin"], [&"thin"]] and shotgun[0] == &"trigger" and shotgun[1] in [&"thin", &"medium", &"thick"],
		"in the game: the pistol's trigger finger, the bat's thin fists in both hands, the shotgun's trigger and fore-end fist (%s %s %s)" % [pistol, bat, shotgun])

	# An item naming its poses.
	shotgun_w.set_meta(&"fp_hand_pose", &"grip")
	shotgun_w.set_meta(&"fp_hand_pose_l", &"thick")
	rig._poses_for = [null, null]
	await frames(2)
	var named : Array = [rig.hand_poses[&"R"], rig.hand_poses[&"L"], vis.call(&"R"), vis.call(&"L")]
	shotgun_w.remove_meta(&"fp_hand_pose")
	shotgun_w.remove_meta(&"fp_hand_pose_l")
	var index := func() -> float:          # how far the first finger is bent now
		var arm : Dictionary = rig.arms_model().arms[1]
		return rad_to_deg((arm.skel as Skeleton3D).get_bone_pose_rotation(arm.bones[&"Index2"]).angle_to(Quaternion((arm.rest[&"Index2"] as Basis))))
	var closed : float = index.call()
	rig._poses_for = [null, null]
	await frames(2)
	var along : float = index.call()
	check(named == [&"grip", &"thick", [&"grip"], [&"thick"]] and along < closed - 20.0, "an item can name its poses (%s), and the finger moves with them (%.0f to %.0f degrees)" % [named, closed, along])
