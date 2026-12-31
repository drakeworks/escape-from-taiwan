extends "res://tools/qa/test_case.gd"
## WP-006: the humanoid NPC (HumanoidCharacter on an AIAgent). Tree built from the catalog; model faces
## the way the agent walks; locomotion blend and playback speed follow the agent's speed; hit / stagger
## one-shots fire from the Damageable, attacks from play_action; death holds its pose; a catalog model
## swap keeps the tree working; scale / tint variants; a placeholder without animations does not break.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const A := Vector3(-40.5, 0.3, 122.0)
const B := Vector3(-40.5, 0.3, 140.0)


func _npc(scene: Node, pos: Vector3, hp := 100.0) -> AIAgent:
	var npc := (load("res://game/characters/humanoid/humanoid_npc.tscn") as PackedScene).instantiate() as AIAgent
	npc.get_node("StateMachine").process_mode = Node.PROCESS_MODE_DISABLED
	var h := CogitoHealthAttribute.new()
	h.attribute_name = "health"
	h.value_max = hp
	h.value_start = hp
	npc.add_child(h)
	var d := Damageable.new()
	d.name = "Damageable"
	npc.add_child(d)
	scene.add_child(npc)
	npc.global_position = pos
	return npc


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var scene := get_tree().current_scene
	var npc := _npc(scene, A)
	await frames(10)
	var hc := npc.get_node("Model/Humanoid") as HumanoidCharacter
	var loco := npc.get_node("LocomotionAnimator") as LocomotionAnimator
	await seconds(0.3)
	check(hc.tree != null and hc.tree.active and String(hc.tree.get(HumanoidCharacter.PARAM_STATE_CURRENT)) == HumanoidCharacter.STATE_ALIVE and hc.tree.get_node_or_null(hc.tree.anim_player) == hc.visual.animation_player
		and !hc.visual.is_placeholder and hc.state() == HumanoidCharacter.STATE_ALIVE and loco.animation_tree == hc.tree and loco.bob_target == null,
		"humanoid NPC: catalog model with an active AnimationTree, driven by the agent's LocomotionAnimator (no bob)")

	# Idle, then walk along Lane A.
	await seconds(0.5)
	var idle_blend := float(hc.tree.get(HumanoidCharacter.PARAM_LOCOMOTION))
	npc.settings.walk_speed = 1.3   # the model's own walking pace (WP-168)
	npc.move_to(B)
	await seconds(2.0)
	var walk_blend := float(hc.tree.get(HumanoidCharacter.PARAM_LOCOMOTION))
	var walk_scale := float(hc.tree.get(HumanoidCharacter.PARAM_SPEED_SCALE))
	var walk_speed := npc.current_speed
	# The tree really animates the rig: the hand swings relative to the body while walking.
	var swing := []
	for i in 6:
		swing.append(npc.to_local(hc.visual.socket("hand_r").global_position).z)
		await seconds(0.1)
	var swing_range : float = swing.max() - swing.min()
	# Facing: the model's right hand is on the right of the direction of travel.
	var dir := Vector3(npc.velocity.x, 0, npc.velocity.z).normalized()
	var right := dir.cross(Vector3.UP)
	var hand := hc.visual.socket("hand_r").global_position - npc.global_position
	var fwd := -hc.global_transform.basis.z
	check(idle_blend < 0.05 and walk_blend > 0.85 and walk_blend < 1.1 and is_equal_approx(snappedf(walk_scale, 0.05), snappedf(clampf(walk_speed / float(hc.visual.entry().clip_speeds.walk), 0.6, 1.85), 0.05)),
		"blend follows speed: idle %.2f, walking at %.2f m/s %.2f, playback x%.2f" % [idle_blend, walk_speed, walk_blend, walk_scale])
	check(fwd.dot(dir) > 0.9 and hand.dot(right) > 0.05 and swing_range > 0.05,
		"the model faces where it walks (forward·motion %.2f, right hand on the right) and its hand swings %.2f m" % [fwd.dot(dir), swing_range])
	npc.stop()
	npc.global_position = A
	npc.move_to(B, true)
	await seconds(2.5)
	var run_blend := float(hc.tree.get(HumanoidCharacter.PARAM_LOCOMOTION))
	var run_scale := float(hc.tree.get(HumanoidCharacter.PARAM_SPEED_SCALE))
	npc.settings.walk_speed = 0.8
	npc.global_position = A
	npc.move_to(B)
	await seconds(2.0)
	var slow_scale := float(hc.tree.get(HumanoidCharacter.PARAM_SPEED_SCALE))
	var slow_speed := npc.current_speed
	# (KI-087: how long the steps are, times how quick, is the ground he covers; both by the whole of it covered half)
	var slow_covers := float(hc.visual.entry().clip_speeds.walk) * float(hc.tree.get(HumanoidCharacter.PARAM_LOCOMOTION)) * slow_scale
	npc.stop()
	await seconds(1.0)
	check(run_blend > 1.8 and run_scale > 1.0 and slow_scale < 0.95 and absf(slow_covers - slow_speed) < 0.06 and float(hc.tree.get(HumanoidCharacter.PARAM_LOCOMOTION)) < 0.1,
		"running blends to run (%.2f, x%.2f); a slow walk slows the clip (x%.2f) and its steps cover %.2f m/s at %.2f; stopping returns to idle" % [run_blend, run_scale, slow_scale, slow_covers, slow_speed])

	# One-shots: hit and stagger from the Damageable, attack from play_action.
	var d := Damageable.on(npc)
	var actions := []
	hc.action_started.connect(func(l): actions.append(l))
	d.apply_damage(DamageInfo.new(5, DamageInfo.Type.BLUNT))
	await frames(3)
	var hit_active := hc.is_action_playing()
	for i in 6:
			await frames(5)
	await seconds(1.5)
	d.apply_damage(DamageInfo.new(30, DamageInfo.Type.BLUNT))
	await seconds(1.5)
	var attacked := hc.play_action(&"attack_1")
	await frames(3)
	var attack_active := hc.is_action_playing()
	check(actions == [&"hit", &"stagger", &"attack_1"] and hit_active and attack_active and attacked and !hc.play_action(&"no_such_clip"),
		"one-shots: a light hit plays hit, a heavy one stagger, play_action plays an attack %s" % [actions])
	await seconds(1.5)

	# Death holds its pose.
	var head_alive := hc.visual.socket("head").global_position.y
	d.apply_damage(DamageInfo.new(500, DamageInfo.Type.BLUNT))
	await seconds(2.5)
	var head_dead := hc.visual.socket("head").global_position.y
	npc.move_to(B)
	await seconds(0.5)
	check(hc.is_dead and hc.state() == HumanoidCharacter.STATE_DEAD and head_dead < head_alive - 0.4 and !hc.play_action(&"attack_1"),
		"death from the Damageable: dead state, the body stays down (head %.2f -> %.2f m), no more actions" % [head_alive, head_dead])
	npc.stop()

	# Model swap through the catalog: the tree is rebuilt with the new model's clips.
	hc.revive()
	hc.catalog_id = &"character.infected_base"
	await frames(3)
	var bs := (hc.tree.tree_root as AnimationNodeBlendTree).get_node(&"locomotion") as AnimationNodeBlendSpace1D
	var walk_clip := (bs.get_blend_point_node(1) as AnimationNodeAnimation).animation
	npc.settings.walk_speed = 1.09   # the infected's shamble
	npc.global_position = A
	npc.move_to(B)
	await seconds(2.0)
	var inf_blend := float(hc.tree.get(HumanoidCharacter.PARAM_LOCOMOTION))
	npc.stop()
	check(hc.tree.active and walk_clip == hc.visual.clip_name(&"shamble") and inf_blend > 0.85 and hc.state() == HumanoidCharacter.STATE_ALIVE
		and hc.tree.get_node_or_null(hc.tree.anim_player) == hc.visual.animation_player,
		"swapping to the infected model rebuilds the tree: it shambles ('%s', blend %.2f)" % [walk_clip, inf_blend])

	# Variants.
	var h0 := hc.visual.visual_aabb().size.y
	hc.model_scale = 1.2
	hc.tint = Color(1.0, 0.5, 0.5)
	await frames(2)
	var h1 := hc.visual.visual_aabb().size.y
	var tinted := 0
	var meshes := hc.visual.model.find_children("*", "MeshInstance3D", true, false).size()
	for mi in hc.visual.model.find_children("*", "MeshInstance3D", true, false):
		var m := (mi as MeshInstance3D).get_surface_override_material(0) as StandardMaterial3D
		if m and m.albedo_color.g < m.albedo_color.r:
			tinted += 1
	check(absf(h1 / h0 - 1.2) < 0.03 and tinted >= 1 and tinted == meshes, "variants: scale x1.2 (%.2f -> %.2f m), tint on %d of %d meshes" % [h0, h1, tinted, meshes])

	# A placeholder model (no animations) does not break the character.
	var npc2 := _npc(scene, A + Vector3(2, 0, 0))
	var hc2 := npc2.get_node("Model/Humanoid") as HumanoidCharacter
	hc2.catalog_id = &"character.qa_missing"
	await frames(3)
	npc2.move_to(B)
	await seconds(0.5)
	check(hc2.visual.is_placeholder and hc2.tree == null and !hc2.play_action(&"attack_1"), "a placeholder model without animations walks without a tree and without errors")
	npc2.queue_free()
	npc.queue_free()
