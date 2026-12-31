extends "res://tools/qa/test_case.gd"
## WP-218 (D-291): Zhen's hands in the powers, and what the powers are made of now. Every power has its move, and each move ends with the hands away
## again; while they are up the weapon is down and does not fire, and comes back after. The fingers have joints that move. The slipper is in his hand
## until it flies and is caught in it again; the stool is in both fists, and the swing the player sees is the swing that hits; the tea is between his
## palms before it is in the street. The arms wear what he wears; the bandage is the story's. Every sound the effects name exists, every material is
## there to be warmed. The beehive's storm stays inside the particles' rings, empties the rack, and leaves nothing running. The signature powers'
## syringes lie about in free roam only. On a gamepad a tap of the shared button casts and holding it switches.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const OPEN := Vector3(-40.0, 1.1, 150.0)
const EFFECTS := "res://game/systems/powers/effects/"

var p : EFTPlayer
var caster : PowerCaster
var hands : PowerHands
var holder := {"fx": null}


func _cast(id: StringName) -> PowerEffect:
	caster.cooldowns.clear()
	caster.equip(id)
	p.get_attribute("serum").set_attribute(100.0, 100.0)
	holder.fx = null
	caster.cast()
	await wait_until(func(): return holder.fx != null, 2.0)
	return holder.fx


func _gone() -> void:
	var wr : WeakRef = weakref(holder.fx)
	holder.fx = null
	await wait_until(func(): return wr.get_ref() == null and !hands.is_up(), 8.0)


## Bone name -> its turn now, of the right arm.
func _fingers() -> Dictionary:
	var out := {}
	var sk := hands.arms[1].skel as Skeleton3D
	for n in ["Index1", "Index2", "Middle2", "Little2", "Thumb1"]:
		out[n] = sk.get_bone_pose_rotation(sk.find_bone(n))
	return out


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	p = find_player() as EFTPlayer
	caster = p.get_node("PowerCaster") as PowerCaster
	hands = caster.hands
	for id in caster.power_ids():
		caster.unlock(id)
	caster.cast_effect.connect(func(_id, fx): holder.fx = fx)
	place_player(p, OPEN, OPEN + Vector3(0, 0, -10))
	await frames(5)

	# --- what it is made of
	var no_move := caster.power_ids().filter(func(id): return !PowerCaster.MOVES.has(id) or !PowerHands.MOVES.has(PowerCaster.MOVES[id]))
	var unnamed := []
	for m in PowerHands.MOVES:
		for side in ["R", "L"]:
			for k in PowerHands.MOVES[m].get(side, []):
				if !PowerHands.POSES.has(k[3]):
					unnamed.append([m, k[3]])
	check(hands != null and hands.is_inside_tree() and !hands.is_up() and no_move.is_empty() and unnamed.is_empty(), "every power has a move for his hands, every move its poses; between powers the hands are away (%s %s)" % [no_move, unnamed])
	var missing := []
	var named := 0
	var re := RegEx.create_from_string("sound\\(&\"(\\w+)\"")
	for f in DirAccess.get_files_at(EFFECTS):
		if f.ends_with(".gd"):
			for r in re.search_all(FileAccess.get_file_as_string(EFFECTS + f)):
				named += 1
				var s := PowerFx.SOUNDS + r.get_string(1)
				if !ResourceLoader.exists(s + ".ogg") and !ResourceLoader.exists(s + "_0.ogg"):
					missing.append(r.get_string(1))
	check(named > 25 and missing.is_empty(), "the effects name %d sounds, all there (%s missing)" % [named, missing])
	var warm := ShaderWarmup.collect(caster)
	var shaders := {}
	for m in warm.values():
		if m is ShaderMaterial and m.shader:
			shaders[m.shader.resource_path.get_file()] = true
	check(["thing.gdshader", "vortex.gdshader", "swoosh.gdshader", "trail.gdshader", "wave.gdshader", "bend.gdshader", "mark.gdshader", "push.gdshader", "hive.gdshader", "veil.gdshader", "taken.gdshader", "thread.gdshader", "particles_glow.gdshader", "particles_puff.gdshader"].all(func(n): return shaders.has(n)),
		"every shader of the powers is under the caster, to be compiled while the region loads (%d)" % shaders.size())

	# --- a weapon goes down and comes back
	var inv := p.inventory_data
	inv.pick_up_slot_data(ItemDatabase.make_slot(&"chef_cleaver", 1))
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s and EFTItemData.of(s.inventory_item).id == &"chef_cleaver":
			inv.use_slot_data(i)
			break
	await seconds(1.2)
	var rig := p.get_node("Neck/Head/FPRig") as FPWeaponRig
	var y0 := rig.wieldables.position.y
	var melee := rig.wielded_node()
	hands.play(&"shove_push")
	var a0 := _fingers()                     # as they come up: loose
	hands.stop()
	var fx = await _cast(&"brute_shove")
	var busy := p.has_meta(&"hands_busy") and hands.is_up()
	await seconds(0.3)
	var a1 := _fingers()
	var y1 := rig.wieldables.position.y
	Input.action_press(&"action_primary")
	var ev := InputEventAction.new()
	ev.action = &"action_primary"
	ev.pressed = true
	p.player_interaction_component._handle_extra_input(ev)
	var quiet : bool = melee.get("state") == 0
	Input.action_release(&"action_primary")
	await _gone()
	await wait_until(func(): return rig.put_down <= 0.0, 3.0)
	await frames(2)
	var moved := a0.keys().filter(func(n): return (a0[n] as Quaternion).angle_to(a1[n]) > 0.10).size()
	check(busy and moved >= 3 and y1 < y0 - 0.4 and quiet and absf(rig.wieldables.position.y - y0) < 0.03 and !p.has_meta(&"hands_busy"),
		"with a cleaver in hand: it goes down (%.2f m) while his hands shove, does not strike, and comes back; %d of 5 joints moved" % [y0 - y1, moved])
	p.player_interaction_component.change_wieldable_to(null)      # put away
	await seconds(1.0)

	# --- the slipper: out of his hand, and back into it
	fx = await _cast(&"divine_slipper")
	await frames(2)
	var in_hand := hands.held != null and !(fx._body as Node3D).visible
	await wait_until(func(): return fx.phase == &"throw", 2.0)
	await frames(2)
	var flying := hands.held == null and (fx._body as Node3D).visible
	var caught := {"yes": false}
	var t := 0.0
	while t < 5.0 and !caught.yes:
		caught.yes = hands.move == &"slipper_catch" and hands.held != null
		t += 0.02
		await frames(1)
	await _gone()
	check(in_hand and flying and caught.yes and hands.held == null, "the slipper is in his hand until it is thrown, then in the street, then caught in it again and put on")

	# --- the stool: both fists on its legs, and one swing
	fx = await _cast(&"uncle_rage")
	await wait_until(func(): return fx.phase == &"spin", 3.0)
	await frames(6)
	var stool := hands.carried
	var worst := 0.0
	var off := 0.0
	if stool:
		off = absf(hands.swing - rad_to_deg(fx.swept))
		for side in [1, -1]:
			var fist : Vector3 = hands.arms[side].hand * Vector3(0.0, -0.034, -0.084)          # the middle of what the fist closes on
			var local := stool.transform.affine_inverse() * fist
			worst = maxf(worst, absf(Vector2(local.x, local.z).length() - 0.1695))             # the leg's distance from the stool's axis there
	check(stool != null and fx.stool == stool and off < 0.5 and worst < 0.02, "the stool is swung by both fists on its legs (%.3f m off), the swing seen is the swing that hits (%.1f degrees apart)" % [worst, off])
	await _gone()

	# --- the tea: between his palms, then in the street
	fx = await _cast(&"tapioca_vortex")
	await frames(3)
	var cup : bool = is_instance_valid(fx._cup) and fx._cup.get_parent() == hands and !(fx._disc as Node3D).visible
	await wait_until(func(): return fx.phase == &"pull", 3.0)
	await frames(2)
	check(cup and !is_instance_valid(fx._cup) and (fx._disc as Node3D).visible and fx._size > 0.95, "the tea turns between his palms first, and only then opens in the street")
	await _gone()

	# --- the beehive: hundreds, inside the rings, and quiet afterwards
	var parts := PowerParticles.of(get_tree())
	await wait_until(func(): return !parts.is_processing(), 8.0)
	var g0 : int = parts.born[&"glow"]
	var q0 : int = parts.born[&"puff"]
	fx = await _cast(&"beehive_blast")
	await wait_until(func(): return fx.phase == &"eruption", 3.0)
	var full : int = fx._from.left()
	await wait_until(func(): return fx.phase == &"end", 5.0)
	var left : int = fx._from.left()
	var total : int = fx.rockets_fired + fx.wild_fired
	var glows : int = parts.born[&"glow"] - g0
	var puffs : int = parts.born[&"puff"] - q0
	await _gone()
	await wait_until(func(): return !parts.is_processing(), 9.0)
	check(full == 264 and left == 0 and total == 264 and glows > 1500 and !parts.is_processing() and parts.alive() == 0,
		"the rack holds 264 rockets and all of them go (%d that hit, the rest for the eye); %d lights and %d puffs of smoke were born, none is left running" % [48, glows, puffs])
	check(glows < PowerParticles.GLOW_MAX * 2 and puffs < PowerParticles.PUFF_MAX * 2, "the storm fits the particles' rings (%d of %d, %d of %d)" % [glows, PowerParticles.GLOW_MAX, puffs, PowerParticles.PUFF_MAX])

	# --- clothes, bandage, watch
	hands.play(&"sense_listen")
	var bare : Array = hands.colours()
	var bandage := (hands.arms[1].root.find_child("Bandage", true, false) as Node3D).visible
	var watch := (hands.arms[-1].root.find_child("Watch", true, false) as Node3D).visible
	hands.stop()
	for id in [&"leather_jacket", &"work_gloves"]:
		inv.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
		for i in inv.inventory_slots.size():
			var s : InventorySlotPD = inv.inventory_slots[i]
			if s and EFTItemData.of(s.inventory_item).id == id:
				p.equipment.equip_from_inventory(i)
				break
	hands.play(&"sense_listen")
	var worn : Array = hands.colours()
	var long := (hands.arms[1].root.find_child("SleeveLong", true, false) as Node3D).visible and !(hands.arms[1].root.find_child("Forearm", true, false) as Node3D).visible and !(hands.arms[-1].root.find_child("Watch", true, false) as Node3D).visible
	hands.stop()
	check(bare[0] == Clothing.SHIRT and bandage and watch and worn[0] == Clothing.LOOKS[&"leather_jacket"].color and worn[1] == Clothing.LOOKS[&"work_gloves"].color and long,
		"the arms wear what he wears: the shirt, the watch and the bandage; a jacket's long sleeves over them, gloves")

	# --- the syringes, by mode
	var story := XinyiSouth.loot_plan()
	GameMode.mode = GameMode.Mode.FREE_ROAM
	var roam := XinyiSouth.loot_plan()
	var bitten := hands.bitten()
	GameMode.mode = GameMode.Mode.STORY
	var ids := [&"syringe_vortex", &"syringe_uncle", &"syringe_beehive"]
	check(ids.all(func(id): return !story.values().any(func(v): return v.has(id)) and roam.values().any(func(v): return v.has(id))) and !bitten,
		"the signature powers' syringes lie in Xinyi South in free roam only; the story brings each with its scene")

	# --- one shoulder button for two things
	caster.equip(&"divine_slipper")
	caster.cooldowns.clear()
	var casts := {"n": 0}
	caster.cast_started.connect(func(_id): casts.n += 1)
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_LEFT_SHOULDER
	pad.pressed = true
	Input.parse_input_event(pad)
	Input.flush_buffered_events()      # nobody else does it without a window
	await seconds(0.12)
	var early : int = casts.n
	var up := pad.duplicate() as InputEventJoypadButton
	up.pressed = false
	Input.parse_input_event(up)
	Input.flush_buffered_events()      # nobody else does it without a window
	await seconds(0.12)
	var tapped : bool = early == 0 and casts.n == 1 and caster.equipped == &"divine_slipper"
	await wait_until(func(): return holder.fx != null, 2.0)
	await _gone()
	Input.parse_input_event(pad.duplicate())
	Input.flush_buffered_events()      # nobody else does it without a window
	await seconds(PowerCaster.HOLD_TO_SWITCH + 0.15)
	Input.parse_input_event(up.duplicate())
	Input.flush_buffered_events()      # nobody else does it without a window
	await seconds(0.12)
	check(tapped and casts.n == 1 and caster.equipped != &"divine_slipper", "on a gamepad a tap of the left shoulder casts when it is let go, and holding it takes the next power instead (now %s)" % caster.equipped)
	var panel := caster._hud
	check(panel.visible and panel.id == caster.equipped and PowerPanel.picture(caster.definition(caster.equipped)) != null and caster.power_ids().all(func(id): return ResourceLoader.exists(PowerPanel.ICONS % id)),
		"the panel shows the power taken; every power has its picture")
	Damageable.god_mode = false
