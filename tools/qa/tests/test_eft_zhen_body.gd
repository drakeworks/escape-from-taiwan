extends "res://tools/qa/test_case.gd"
## WP-153 (D-222): Zhen's third-person body wears what he wears.
## - The body: his own model under the player's Body node in place of the capsule (its mesh gone, the visor
##   hidden), facing as he does, feet at the standing box's foot; on the body's render layer only, the model's
##   props hidden; the first-person camera does not draw that layer.
## - Seen only out of first person: hidden in first person (its animation paused), shown and animated in third person.
## - Clothing: his polo and bare forearms and hands; a leather jacket and work gloves; a hoodie and nitrile
##   gloves; the same colours as his first-person arms each time, and back to his own when taken off.
## - It walks and runs with him: idle standing, walk at a walk, run at a run.
## - WP-223: seen from outside, a power and a weapon are in his body's own hands (ZhenBodyArms): the arms he sees himself are not drawn, what he holds is a
##   thing in the world, within a hand's breadth of the body's wrist; his own eyes again: all as before, and the body's arms are its own again.

var p : EFTPlayer


func _idx(id: StringName) -> int:
	for i in p.inventory_data.inventory_slots.size():
		var s = p.inventory_data.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			return i
	return -1


func _wear(id: StringName) -> bool:
	Money.give(p.inventory_data, id, 1)
	return p.equipment.equip_from_inventory(_idx(id))


## [sleeve, forearm, hand] of the body.
func _body(b: ZhenBody) -> Array:
	return b.look_colours()


func _same(a: Array, b: Array) -> bool:
	if a.size() != b.size():
		return false
	for i in a.size():
		if a[i] == null or b[i] == null or !(a[i] as Color).is_equal_approx(b[i]):
			return false
	return true


func run() -> void:
	p = (load("res://game/player/eft_player.tscn") as PackedScene).instantiate() as EFTPlayer
	get_tree().root.add_child(p)
	p.global_position = Vector3(0, 50.0, 0)
	await frames(5)
	p.set_physics_process(false)
	var host := p.get_node("Body") as MeshInstance3D
	var b := p.body
	var cc := p.get_node("CameraController") as PlayerCameraController
	var bit := 1 << (cc.body_render_layer - 1)
	var vis := b.find_children("*", "VisualInstance3D", true, false) if b else []
	var off_layer := vis.filter(func(v): return (v as VisualInstance3D).layers != bit)
	var skinned := vis.filter(func(v): return v is MeshInstance3D and (v as MeshInstance3D).skin != null and (v as MeshInstance3D).visible)
	var props := vis.filter(func(v): return v is MeshInstance3D and (v as MeshInstance3D).skin == null and (v as MeshInstance3D).visible)
	# His clothes' material on the body alone, with its picture; face and teeth keep their own (WP-245: the teeth's, which is none, had made him white all over).
	var on := skinned.filter(func(m): return (m as MeshInstance3D).get_surface_override_material(0) == b.material)
	var mat_ok : bool = on.size() == 1 and on[0].name == &"Body" and [&"picture", &"relief", &"shine"].all(func(t): return b.material.get_shader_parameter(t) is Texture2D)
	check(b != null and b.get_parent() == host and host.mesh == null and !(host.get_node("Visor") as Node3D).visible and !b.visual.is_placeholder
		and off_layer.is_empty() and mat_ok and props.is_empty() and b.global_transform.basis.z.dot(p.global_transform.basis.z) > 0.99
		and absf(b.position.y - ZhenBody.FEET_Y) < 0.001 and !cc.first_person_camera.get_cull_mask_value(cc.body_render_layer),
		"the body: his own model in place of the capsule, facing as he does, feet at the box's foot; all on layer %d (%d off it), its props hidden (%d shown); the first-person camera does not draw it" % [cc.body_render_layer, off_layer.size(), props.size()])

	cc.set_mode(PlayerCameraController.CameraMode.FIRST_PERSON)
	await frames(2)
	var hidden_fp := !b.is_visible_in_tree()
	cc.set_mode(PlayerCameraController.CameraMode.THIRD_PERSON)
	await frames(2)
	var shown_tp := b.is_visible_in_tree()
	cc.set_mode(PlayerCameraController.CameraMode.FIRST_PERSON)
	await physics_frames(3)
	var paused := !b.visual.animation_player.is_playing()
	cc.set_mode(PlayerCameraController.CameraMode.THIRD_PERSON)
	await physics_frames(3)
	var resumed := b.visual.animation_player.is_playing()
	check(hidden_fp and shown_tp and paused and resumed, "hidden in first person (%s), its animation paused there (%s); shown in third person (%s), animated (%s)" % [hidden_fp, paused, shown_tp, resumed])

	var rig := p.find_children("*", "FPWeaponRig", true, false)[0] as FPWeaponRig
	await frames(3)
	var plain := _body(b)
	var plain_ok := _same(plain, [Clothing.SHIRT, Clothing.SKIN, Clothing.SKIN]) and _same(plain, rig.arm_colours())
	var worn_ok := _wear(&"leather_jacket") and _wear(&"work_gloves")
	await frames(2)
	var jacket := _body(b)
	var jacket_ok := _same(jacket, [Clothing.LOOKS[&"leather_jacket"]["color"], Clothing.LOOKS[&"leather_jacket"]["color"], Clothing.LOOKS[&"work_gloves"]["color"]]) and _same(jacket, rig.arm_colours())
	p.equipment.unequip(&"top")
	p.equipment.unequip(&"gloves")
	worn_ok = worn_ok and _wear(&"hoodie") and _wear(&"nitrile_gloves")
	await frames(2)
	var hoodie := _body(b)
	var hoodie_ok := _same(hoodie, [Clothing.LOOKS[&"hoodie"]["color"], Clothing.LOOKS[&"hoodie"]["color"], Clothing.LOOKS[&"nitrile_gloves"]["color"]]) and _same(hoodie, rig.arm_colours())
	p.equipment.unequip(&"top")
	p.equipment.unequip(&"gloves")
	await frames(2)
	var back := _body(b)
	check(plain_ok and worn_ok and jacket_ok and hoodie_ok and _same(back, plain),
		"clothing as on his arms: his own %s; the jacket and work gloves %s; the hoodie and nitrile gloves %s; his own again" % [plain, jacket, hoodie])

	p.velocity = Vector3.ZERO
	await seconds(1.2)          # (he hangs in the air here: at the top of a jump he keeps the pose for up to a second, WP-231)
	var clips := []
	for v in [Vector3.ZERO, Vector3(1.6, 0, 0), Vector3(0, 0, -5.5), Vector3.ZERO]:
		p.velocity = v
		await physics_frames(3)
		clips.append(b.clip())
	var playing := b.visual.animation_player != null and b.visual.animation_player.is_playing()
	check(clips == [&"idle", &"walk", &"run", &"idle"] and playing, "it moves with him: %s at 0, 1.6 and 5.5 m/s and standing again" % [clips])
	await _held_outside(b, cc, rig)
	p.queue_free()
	await frames(2)


func _wrist(b: ZhenBody, side: String) -> Vector3:
	var sk := b.arms.skel
	return sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Wrist" + side)).origin


func _held_outside(b: ZhenBody, cc: PlayerCameraController, rig: FPWeaponRig) -> void:
	var pc := p.get_node("PowerCaster") as PowerCaster
	var hands := pc.hands
	await wait_until(func(): return hands.is_inside_tree(), 2.0)
	pc.unlock(&"divine_slipper")
	p.get_attribute("serum").set_attribute(100.0, 100.0)
	var hung := _wrist(b, ".R")
	var cast := pc.cast()
	await get_tree().create_timer(0.55).timeout
	var arm := hands.arms[1].root as Node3D
	var off := _wrist(b, ".R").distance_to(hands.global_transform * hands.hand(1).origin)
	var thing := hands.held_in_world().origin.distance_to(_wrist(b, ".R")) if hands.held else INF
	var up := _wrist(b, ".R").y - hung.y
	var by_body := hands.outside and !arm.is_visible_in_tree() and hands.held != null and hands.held.is_visible_in_tree()
	check(cast and by_body and off < 0.02 and thing < 0.30 and up > 0.35,
		"from outside the slipper is in his body's hand: the wrist %.3f m from where the power holds it, the slipper %.2f m from it, the arm raised %.2f m; the arms he sees himself are not drawn" % [off, thing, up])
	cc.set_mode(PlayerCameraController.CameraMode.FIRST_PERSON)
	await frames(3)
	check(!hands.outside and arm.is_visible_in_tree(), "through his own eyes again: his own arms")
	hands.stop()
	pc.casting = null
	cc.set_mode(PlayerCameraController.CameraMode.THIRD_PERSON)
	await get_tree().create_timer(0.6).timeout
	var down := absf(_wrist(b, ".R").y - hung.y)
	Money.give(p.inventory_data, &"baseball_bat", 1)
	p.inventory_data.use_slot_data(_idx(&"baseball_bat"))
	await wait_until(func(): return rig.wielded_node() != null, 3.0)
	await get_tree().create_timer(1.2).timeout
	var w := rig.wielded_node()
	var grip : Vector3 = w.to_global(w.get_meta(&"fp_grip", Vector3.ZERO)) if w else Vector3.INF
	var far := grip.distance_to(_wrist(b, ".R"))
	var arms_off := !(rig.arms_model().arms[1].root as Node3D).is_visible_in_tree()
	check(down < 0.05 and w != null and far < 0.14 and arms_off, "his arm hangs again when it is over (%.2f m off); a bat is in his body's fist: its handle %.2f m from the wrist" % [down, far])


func physics_frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame
