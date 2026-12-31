extends "res://tools/qa/test_case.gd"
## WP-007: first-person weapon handling. Arms show with a wielded item (hand on its grip, in the
## no-clip viewmodel space) and hide without; ADS (hold action_secondary) narrows the FOV, centres the
## weapon, scales sensitivity, hides the crosshair, and everything returns on release; no ADS for
## wieldables that do not opt in; sway and bob move the weapon and settle; the aim ray hits what the
## crosshair points at (world and infected hit zones), never the player; recoil hook.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const FLASHLIGHT := "res://modules/wieldables/items/Cogito_Flashlight.tres"
const SPOT := Vector3(-40.5, 1.2, 140.0)


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var scene := get_tree().current_scene
	var p := find_player() as EFTPlayer
	var rig := p.get_node("Neck/Head/FPRig") as FPWeaponRig
	var pic = p.player_interaction_component
	var cam := rig.camera
	var hud := p.get_node(p.player_hud)
	place_player(p, SPOT, SPOT + Vector3(0, 0, -10))
	await wait_until(func(): return p.is_on_floor(), 3.0)
	check(rig != null and rig.arms != null and !rig.arms.is_placeholder and rig.arms_space is ViewmodelSpace and !rig.arms_space.visible,
		"the player has a weapon rig with catalog arms in a viewmodel space (hidden while nothing is wielded)")

	# Wield the flashlight: arms show, right hand on its grip.
	var fl := load(FLASHLIGHT) as WieldableItemPD
	pic.change_wieldable_to(fl)
	await seconds(1.0)
	var w := rig.wielded_node()
	var grip : Vector3 = w.global_transform * (w.get_meta(&"fp_grip", Vector3.ZERO) as Vector3)
	var hand := rig.arms.socket(&"hand_r").global_position
	check(pic.is_wielding and w != null and rig.arms_space.visible and hand.distance_to(grip) < 0.02,
		"wielding the flashlight shows the arms with the right hand on its grip (%.3f m)" % hand.distance_to(grip))

	# No ADS for a wieldable that does not opt in.
	var fov0 := cam.fov
	press("action_secondary")
	await seconds(0.5)
	var fov_no := cam.fov
	release("action_secondary")
	await seconds(0.2)

	# ADS.
	w.set_meta(&"fp_ads_fov", 55.0)
	var sens0 : float = p.MOUSE_SENS
	var pos0 := rig.wieldables.position
	press("action_secondary")
	await seconds(0.5)
	var fov_ads := cam.fov
	var fov_target : float = p.get_node("CameraController").target_fov
	var sens_ads : float = p.MOUSE_SENS
	var centred := absf(rig.wieldables.global_position.x - cam.global_position.x) < absf(pos0.x - 0.0) + 0.5
	var moved := rig.wieldables.position.distance_to(pos0) > 0.1
	var ch_hidden : bool = !hud.crosshair.visible
	release("action_secondary")
	await seconds(0.5)
	check(is_equal_approx(fov_no, fov0) and absf(fov_ads - 55.0) < 1.0 and is_equal_approx(fov_target, 55.0) and is_equal_approx(sens_ads, sens0 * rig.ads_sensitivity) and moved and centred and ch_hidden,
		"ADS: FOV %.0f -> %.0f, weapon moves to the centre, sensitivity x%.1f, crosshair hidden (no ADS without opting in)" % [fov0, fov_ads, rig.ads_sensitivity])
	await seconds(0.4)
	check(absf(cam.fov - fov0) < 0.5 and is_equal_approx(p.MOUSE_SENS, sens0) and hud.crosshair.visible and rig.wieldables.position.distance_to(pos0) < 0.01,
		"releasing ADS restores FOV, sensitivity, crosshair and weapon position")

	# Sway from mouse motion, settling back.
	var ev := InputEventMouseMotion.new()
	ev.relative = Vector2(60, 20)
	rig._input(ev)
	await frames(2)
	var rot_sway := rig.wieldables.rotation.distance_to(rig._base_rot)
	await seconds(1.0)
	var rot_rest := rig.wieldables.rotation.distance_to(rig._base_rot)
	# Bob while walking.
	var ys := []
	press("forward")
	for i in 12:
		await seconds(0.05)
		ys.append(rig.wieldables.position.y)
	release("forward")
	var bob_range : float = ys.max() - ys.min()
	check(rot_sway > 0.02 and rot_rest < 0.005 and bob_range > 0.004, "mouse sway tilts the weapon (%.3f rad) and settles; walking bobs it (%.3f m)" % [rot_sway, bob_range])

	# Aim ray: hits what is at the crosshair, never the player.
	place_player(p, SPOT, SPOT + Vector3(0, 0, -10))
	await frames(5)
	var head := p.get_node("Neck/Head") as Node3D
	head.rotation.x = 0.0
	await frames(2)
	var target := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(2, 2, 0.2)
	cs.shape = bs
	target.add_child(cs)
	scene.add_child(target)
	var ahead := -cam.global_transform.basis.z
	target.global_position = cam.global_position + ahead * 6.0
	await frames(3)
	var r := rig.get_aim_ray(20.0)
	target.queue_free()
	await frames(2)
	var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	scene.add_child(inf)
	inf.global_position = Vector3(cam.global_position.x, SPOT.y - 0.9, cam.global_position.z) + Vector3(ahead.x, 0, ahead.z).normalized() * 5.0
	await seconds(0.6)
	inf.get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED
	inf.stop()
	var chest := (inf.hit_zones.filter(func(z): return HitZone.of(z).zone == HitZone.TORSO)[0] as Area3D).global_position
	cam.look_at(chest)
	await frames(2)
	var r2 := rig.get_aim_ray(20.0)
	var r2_zone := HitZone.of(r2.collider) if r2.hit else null
	check(r.hit and r.collider == target and absf(r.distance - 5.9) < 0.15 and r2.hit and r2_zone != null and r2.collider != p,
		"the aim ray hits the target at the crosshair (%.2f m) and an infected's hit zone (%s), not the player" % [r.distance, r2_zone.zone if r2_zone else "none"])
	cam.rotation = Vector3.ZERO
	inf.queue_free()

	# Recoil hook.
	head.rotation.x = 0.0
	var z0 := rig.wieldables.position.z
	rig.add_recoil(3.0, 0.05)
	await frames(2)
	var kicked := rig.wieldables.position.z - z0
	var pitch := rad_to_deg(head.rotation.x)
	await seconds(1.0)
	check(is_equal_approx(snappedf(pitch, 0.1), 3.0) and kicked > 0.02 and absf(rig.wieldables.position.z - z0) < 0.005,
		"recoil hook: view kicks up %.1f deg, the weapon kicks back %.3f m and settles" % [pitch, kicked])

	# Put away: arms hidden.
	pic.change_wieldable_to(null)
	await seconds(1.0)
	check(!pic.is_wielding and !rig.arms_space.visible and absf(cam.fov - fov0) < 0.5, "putting the item away hides the arms")
