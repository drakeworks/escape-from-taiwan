extends "res://tools/qa/test_case.gd"
## WP-020: combat feedback, driven by signals. Melee `swing_hit` and ranged `impact` become a hit marker
## (body / head / kill; nothing for a hit that did no damage); heavy hits stagger infected; damage taken
## shows a direction indicator pointing at the attacker and shakes the camera (accessibility switch);
## damage over time and falls do not; markers fade.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 0.3, 128.0)

var p : EFTPlayer
var cf : CombatFeedback
var hits := []


func _infected() -> Infected:
	var inf := (load("res://game/characters/infected/infected.tscn") as PackedScene).instantiate() as Infected
	get_tree().current_scene.add_child(inf)
	inf.global_position = SPOT + Vector3(0, 0, 6)
	return inf


## The collider (body or Area3D) tagged with [param zone], as a weapon would hit it.
func _zone(inf: Infected, zone: StringName) -> Node3D:
	for hz in inf.find_children("", "HitZone", true, false):
		if (hz as HitZone).zone == zone:
			return hz.get_parent() as Node3D
	return null


func _marker(pos: Vector3) -> Node3D:
	var n := Node3D.new()
	get_tree().current_scene.add_child(n)
	n.global_position = pos
	return n


func _hurt(source: Node3D, amount := 10.0, type := DamageInfo.Type.BLUNT) -> void:
	await seconds(0.3)   # past the player's invulnerability window
	p.damageable.apply_damage(DamageInfo.new(amount, type, source))


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = false
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	cf = p.get_node_or_null("CombatFeedback") as CombatFeedback
	for n in ["SurvivalNeeds", "Infection", "Fatigue"]:
		p.get_node(n).enabled = false
	p.get_node("StatusEffects").enabled = false
	var melee := p.get_node("Neck/Head/Wieldables/Melee")
	var ranged := p.get_node("Neck/Head/Wieldables/Ranged")
	check(cf != null and cf.hud != null and cf.camera != null and melee.swing_hit.get_connections().size() > 0 and ranged.impact.get_connections().size() > 0,
		"the EFT player has CombatFeedback with its HUD, bound to the melee and ranged wieldables' signals")
	cf.sounds_enabled = true
	cf.hit_confirmed.connect(func(t, i, k): hits.append(k))
	place_player(p, SPOT + Vector3(0, 0.9, 0), SPOT + Vector3(0, 0.9, 6))

	# Body hit through the melee signal.
	var inf := _infected()
	await frames(5)
	var torso := _zone(inf, HitZone.TORSO)
	var info := DamageInfo.new(10.0, DamageInfo.Type.BLUNT, p)
	Damageable.deal(torso, info)
	melee.swing_hit.emit(torso, info)
	check(hits == [&"body"] and cf.hud.is_hit_visible() and cf.hud.hit_kind == &"body", "a melee body hit shows the white body marker")

	# Head hit through the ranged signal.
	var head := _zone(inf, HitZone.HEAD)
	info = DamageInfo.new(5.0, DamageInfo.Type.BULLET, p)
	Damageable.deal(head, info)
	ranged.impact.emit(head.global_position, head, info)
	check(head != null and hits.back() == &"head" and cf.hud.hit_kind == &"head", "a ranged head hit shows the amber head marker")

	# Kill.
	info = DamageInfo.new(500.0, DamageInfo.Type.BLUNT, p)
	Damageable.deal(torso, info)
	melee.swing_hit.emit(torso, info)
	check(hits.back() == &"kill" and inf.is_dead, "a killing hit shows the red kill marker")

	# No damage, no marker.
	var before := hits.size()
	var zero := DamageInfo.new(10.0, DamageInfo.Type.BLUNT, p)
	melee.swing_hit.emit(torso, zero)   # applied 0: the target was already dead
	check(hits.size() == before, "a hit that did no damage shows no marker")
	await seconds(0.45)
	check(!cf.hud.is_hit_visible(), "the hit marker fades within half a second")

	# Heavy hits stagger infected (WP-023/024 reaction).
	var inf2 := _infected()
	await frames(5)
	var light := DamageInfo.new(1.0, DamageInfo.Type.BLUNT, p)
	Damageable.deal(_zone(inf2, HitZone.TORSO), light)
	await frames(2)
	var after_light := inf2.current_state()
	var heavy := DamageInfo.new(12.0, DamageInfo.Type.BLUNT, p)
	heavy.stagger = true
	await seconds(0.2)
	Damageable.deal(_zone(inf2, HitZone.TORSO), heavy)
	await frames(2)
	check(after_light != &"Stunned" and inf2.current_state() == &"Stunned", "a heavy hit staggers an infected (Stunned); a 1-point hit does not (%s)" % after_light)
	inf2.queue_free()
	inf.queue_free()
	await frames(2)

	# Hurt from the right: indicator angle ~ +90 degrees, camera shake.
	var hp := p.get_attribute("health") as CogitoAttribute
	hp.set_attribute(100, 100)
	place_player(p, SPOT + Vector3(0, 0.9, 0), SPOT + Vector3(0, 0.9, 6))
	await frames(2)
	var right := p.global_position + (cf.camera.global_transform.basis.x * Vector3(1, 0, 1)).normalized() * 3.0
	var src := _marker(right)
	var got := []
	cf.hurt.connect(func(i, a): got.append(a))
	await _hurt(src, 10.0)
	await frames(2)
	var shook := cf.shake_amount() > 0.0 and (cf.camera.h_offset != 0.0 or cf.camera.v_offset != 0.0)
	check(got.size() == 1 and absf(got[0] - PI * 0.5) < 0.15 and cf.hud.arcs.size() == 1 and shook,
		"a hit from the right shows the indicator at %.0f degrees (90) and shakes the camera" % (rad_to_deg(got[0]) if got.size() else -1.0))
	var front := _marker(p.global_position + (-cf.camera.global_transform.basis.z * Vector3(1, 0, 1)).normalized() * 3.0)
	await _hurt(front, 10.0)
	var behind := _marker(p.global_position + (cf.camera.global_transform.basis.z * Vector3(1, 0, 1)).normalized() * 3.0)
	await _hurt(behind, 10.0)
	check(got.size() == 3 and absf(got[1]) < 0.15 and absf(absf(got[2]) - PI) < 0.15, "from the front the indicator points ahead (%.0f), from behind it points back (%.0f)" % [rad_to_deg(got[1]), rad_to_deg(got[2])])

	# Damage over time and falls: nothing.
	await seconds(1.2)
	var n_before := got.size()
	p.damageable.apply_damage(DamageInfo.new(2.0, DamageInfo.Type.ENVIRONMENTAL, null))
	await _hurt(null, 6.0, DamageInfo.Type.FALL)
	check(got.size() == n_before and cf.hud.arcs.is_empty(), "bleeding/hunger damage and falls show no indicator and do not shake")

	# Accessibility: no shake.
	ProjectSettings.set_setting(CombatFeedback.SHAKE_SETTING, false)
	await seconds(0.4)
	await _hurt(src, 10.0)
	await frames(2)
	var no_shake := cf.shake_amount() == 0.0 and cf.camera.h_offset == 0.0 and cf.camera.v_offset == 0.0
	ProjectSettings.set_setting(CombatFeedback.SHAKE_SETTING, true)
	check(no_shake and cf.hud.arcs.size() >= 1, "with camera shake turned off the indicator still shows but the camera does not move")
	await seconds(1.1)
	check(cf.hud.arcs.is_empty() and cf.camera.h_offset == 0.0, "indicators fade after a second and the camera is back at rest")
	for n in [src, front, behind]:
		n.queue_free()
	hp.set_attribute(100, 100)
