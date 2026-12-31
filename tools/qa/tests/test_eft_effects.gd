extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 240
## WP-206: what a shot and a hit look like, how much blood is shown, the veil, the far city, the night's and the menu's music.
const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"


func _marks(kind: String) -> int:
	return ImpactFx.decals.filter(func(d): return is_instance_valid(d) and String(d.name).begins_with("Mark_" + kind)).size()


func run() -> void:
	var gore0 : String = Accessibility.gore
	var root := Node3D.new()
	get_tree().root.add_child(root)
	get_tree().current_scene = root
	var kit := MeshKit.new()
	T101Materials.apply(kit, ["concrete"])
	kit.solid_box("concrete", Vector3(0, -0.1, 0), Vector3(12, 0.2, 12))
	kit.solid_box("concrete", Vector3(0, 1.5, -1.6), Vector3(12, 3, 0.2))
	kit.build_into(root, "Room", true, 1)
	for i in 3:
		await get_tree().physics_frame
	# A burst: its layers, all of them ending.
	var kinds_ok := []
	for kind : StringName in ImpactFx.LAYERS:
		var b := ImpactFx.burst(get_tree(), Vector3(0, 1, 0), Vector3.UP, kind)
		if b == null or b.get_child_count() != (ImpactFx.LAYERS[kind] as Array).size() - 1 or b.mesh == null or b.get_children().any(func(c): return c.lifetime > b.lifetime):
			kinds_ok.append(kind)
	check(kinds_ok.is_empty(), "%d kinds of burst, each with its layers, the longest first %s" % [ImpactFx.LAYERS.size(), kinds_ok])
	var missing := []
	for what : StringName in ImpactFx.PICTURES:
		for k in (ImpactFx.PICTURES[what] as Array).size():
			if ImpactFx.texture(what, k) == null:
				missing.append(what)
	check(missing.is_empty() and ImpactFx.materials().size() >= 6, "every mark has its picture %s" % [missing])
	# Blood by the player's choice: a body before a wall.
	var body := CharacterBody3D.new()
	body.collision_layer = 8
	var cs := CollisionShape3D.new()
	cs.shape = CapsuleShape3D.new()
	body.add_child(cs)
	root.add_child(body)
	body.position = Vector3(0, 1, -0.6)
	var got := {}
	for g : String in ["full", "less", "none"]:
		Accessibility.gore = g
		for d in ImpactFx.decals:
			if is_instance_valid(d):
				d.free()
		ImpactFx.decals.clear()
		ImpactFx.bursts.clear()
		ImpactFx.impact(get_tree(), body, Vector3(0, 1.2, -0.6), Vector3(0, 0, -1))
		ImpactFx.pool(get_tree(), Vector3(1.0, 0.2, 0.5))
		got[g] = [_marks("blood"), _marks("spatter"), _marks("pool"), String(ImpactFx.bursts[-1].name).begins_with("Impact_blood") if !ImpactFx.bursts.is_empty() else false]
	check(got.full == [1, 1, 1, true] and got.less == [1, 0, 0, true] and got.none == [0, 0, 0, false],
		"blood on the ground, the wall behind and under a body; less: only small marks on the ground; none: none (%s)" % [got])
	Accessibility.gore = "full"
	var spat : Decal = null
	ImpactFx.impact(get_tree(), body, Vector3(0, 1.2, -0.6), Vector3(0, 0, -1))
	for d in ImpactFx.decals:
		if is_instance_valid(d) and String(d.name).begins_with("Mark_spatter"):
			spat = d
	check(spat != null and spat.global_basis.z.normalized().dot(Vector3.DOWN) > 0.98 and spat.global_basis.y.normalized().dot(Vector3.BACK) > 0.98, "on a wall it runs down")
	# The gun.
	var who := Node3D.new()
	root.add_child(who)
	var fx := GunFx.of(who, &"shotgun")
	fx.shot(Vector3(0, 1.3, 1), Vector3(0, 0, -1))
	var lit := fx._flame.visible and fx._star_mi.visible and fx._smoke.emitting and fx._case.emitting
	check(lit and GunFx.of(who, &"shotgun") == fx and fx.global_basis.z.dot(Vector3.BACK) > 0.99, "a shot: flame, star, smoke and a case, along the barrel; one node a gun")
	await seconds(0.25)
	check(!fx._flame.visible and !fx._light.visible, "gone after two frames")
	who.queue_free()
	await frames(3)
	check(!is_instance_valid(fx), "it goes with the gun")
	# The veil.
	var hud := CombatFeedbackHUD.new()
	root.add_child(hud)
	await frames(2)
	var clear := hud.veil.visible
	hud.show_wound(20.0)
	await frames(2)
	var wound := hud.veil_amount()
	hud._wound = 0.0
	hud.health = 0.08
	await frames(2)
	var low := hud.veil_amount()
	hud.health = 0.9
	await frames(2)
	check(!clear and wound > 0.5 and low > 0.4 and hud.veil_amount() == 0.0, "the veil: nothing when well, with a wound %.2f, near death %.2f" % [wound, low])
	# The far city.
	var far := FarCity.new()
	root.add_child(far)
	far.tick(0.25, Vector3.ZERO, true, false)
	var quiet := far.played == 0
	far.next_in = 0.1
	far.tick(0.25, Vector3.ZERO, false, true)
	var inside := far.played == 0
	far.tick(0.25, Vector3.ZERO, true, true)
	var heard := {}
	for k in 200:
		heard[far.pick(k % 2 == 0, 0.9 if k % 5 == 0 else 0.0)] = true
	check(quiet and inside and far.played == 1 and far.player.stream != null and far.next_in > 60.0 and heard.size() == 4, "far off: nothing at first nor indoors, then %s; of four kinds" % far.last)
	Accessibility.gore = gore0
	# Music by night.
	var md := MusicDirector.new()
	root.add_child(md)
	await frames(2)
	check(md.calm_streams.get(true) != null and md.calm_streams[true] != md.calm_streams[false] and MusicDirector._loop("menu") != null, "another calm cue at night, and one for the menu")
	root.queue_free()
