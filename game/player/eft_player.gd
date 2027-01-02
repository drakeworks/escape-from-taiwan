class_name EFTPlayer
extends InventoryPlayer
## The Escape from Taiwan player (WP-005, decision D-021): first person, built on the framework player
## with COGITO's inventory (InventoryPlayer) and wieldables (WieldablePlayerInteractionComponent).
##
## Composition (game/player/eft_player.tscn, inherited from framework/player/player.tscn):
## - root script EFTPlayer (InventoryPlayer) with game/player/eft_player_inventory.tres;
## - PlayerInteractionComponent switched to WieldablePlayerInteractionComponent, wielding nodes under
##   Neck/Head/Wieldables (empty until the weapon packages, WP-018/019);
## - HealthAttribute and StaminaAttribute children;
## - movement from game/player/eft_movement_settings.tres (ordinary civilian; no slide, no bunny-hop);
## - CameraController limited to first person (free roam re-enables the others, WP-104).
## Game tuning goes through the settings resource or this script, never into the framework player.

## Headbob scale for comfort, 0 (off) to 1 (full preset value). Exposed for the options menu (WP-121).
@export_range(0.0, 1.0) var headbob_comfort : float = 1.0


## Carry weight (WP-012); child node "Carry".
@onready var carry : EFTCarry = get_node_or_null("Carry")
## Equipment and quick slots (WP-013); child node "Equipment".
@onready var equipment : EFTEquipment = get_node_or_null("Equipment")
## WP-153 (D-222): the third-person body (free roam's third person and orbit).
var body : ZhenBody
## Damage pipeline (WP-016); child node "Damageable". All health damage goes through it.
@onready var damageable : Damageable = get_node_or_null("Damageable")


func _ready() -> void:
	super()
	# The settings resource sets look values; the player's own options (sensitivity, invert) win.
	_reload_options()
	# The player's head bob option (WP-121) wins over the exported default.
	var ib := get_node_or_null(^"/root/InputBindings")
	if ib:
		headbob_comfort = ib.headbob
		ib.options_changed.connect(_on_options_changed)
	# WP-150: reduced motion stills the head bob (the comfort value is kept for when it is off).
	var acc := get_node_or_null(^"/root/Accessibility")
	if acc:
		acc.changed.connect(_on_options_changed)
	apply_headbob_comfort(headbob_comfort)
	# WP-153: his third-person body in place of the capsule, wearing what he wears.
	body = ZhenBody.attach(self)
	# WP-092 stage 2: footsteps by surface, and a landing sound for a drop.
	if footstep_surface_detector:
		footstep_surface_detector.surface_resolver = FootstepSurfaces.resolver(get_tree())
		footstep_surface_detector.bus = &"World"
		footstep_surface_detector.unit_size = 2.0      # (WP-249: his own ears are 1.6 m off: the levels below are what he hears)
		Ear.level(footstep_surface_detector, walk_volume_db, 40.0)
	landed.connect(_on_landed_sound)
	# WP-092 stage 4: weapon sounds.
	weapon_audio = WeaponAudio.new()
	weapon_audio.name = "WeaponAudio"
	add_child(weapon_audio)
	ui_audio = UiAudio.new()
	ui_audio.name = "UiAudio"
	add_child(ui_audio)
	# WP-008: vault and climb on the jump key.
	vault = EFTVault.new()
	vault.name = "Vault"
	add_child(vault)
	# WP-090: skills (sprinting counted here; the stamina bonus kept applied).
	skills = Skills.new()
	skills.name = "Skills"
	add_child(skills)
	# WP-064: the map (M).
	world_map = WorldMap.new()
	world_map.name = "WorldMap"
	add_child(world_map)
	# WP-070: notes, phones and the radio; the journal's third page.
	discoveries = DiscoveryDirector.new()
	discoveries.name = "Discoveries"
	add_child(discoveries)
	journal = JournalPanel.new()
	journal.name = "JournalPanel"
	add_child(journal)
	# WP-067: world events.
	world_events = WorldEvents.new()
	world_events.name = "WorldEvents"
	add_child(world_events)
	# WP-250: the rhythm of the streets.
	street_director = StreetDirector.new()
	street_director.name = "StreetDirector"
	add_child(street_director)
	# WP-094: the music.
	music = MusicDirector.new()
	music.name = "Music"
	add_child(music)
	# WP-211: what Zhen and the people with him say between scenes.
	remarks = Remarks.new()
	remarks.name = "Remarks"
	add_child(remarks)
	add_child(KaoAlong.new())   # WP-213: Uncle Kao, once he can leave his building
	add_child(AwayPause.new())   # WP-242: the game waits while another program is in front
	add_child(Torch.new())       # WP-246: the light on his strap (T)
	var lessons := Lessons.new()   # WP-247: each control in one line, when it is first of use
	lessons.name = "Lessons"
	add_child(lessons)
	# After the movement preset: the carry system scales these values.
	if carry:
		carry.setup.call_deferred(self)
	if equipment:
		equipment.setup.call_deferred(self)
	if damageable:
		damageable.armour_provider = _armour_for
		damageable.damage_filter = _block_filter


var weapon_audio : WeaponAudio
var ui_audio : UiAudio
var vault : EFTVault
var world_map : WorldMap
var skills : Skills
var discoveries : DiscoveryDirector
var journal : JournalPanel
var world_events : WorldEvents
var street_director : StreetDirector
var music : MusicDirector
var remarks : Remarks

## WP-092: the fall speed (m/s) above which a landing makes its own sound (a hop off a kerb does not).
const LAND_SOUND_SPEED := 3.5
var last_land_surface : StringName = &""


func _on_landed_sound(fall_speed: float) -> void:
	if fall_speed < LAND_SOUND_SPEED or footstep_surface_detector == null:
		return
	var from := footstep_surface_detector.global_position
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + Vector3(0, -1.2, 0)))
	last_land_surface = FootstepSurfaces.surface_of(get_tree(), hit)[0]
	footstep_surface_detector.stream = FootstepSurfaces.land_stream(last_land_surface)
	Ear.level(footstep_surface_detector, clampf(-8.0 + fall_speed, -5.0, 4.0))
	footstep_surface_detector.play()


func apply_save_data(data: Variant) -> void:
	super(data)
	if carry:
		carry.bind_inventory(inventory_data)
	if ui_audio:
		ui_audio.bind_inventory(inventory_data)
	if remarks:
		remarks.bind_inventory(inventory_data)
	if equipment:
		equipment.setup(self)


## Health damage from framework code (hazard zones, sanity) goes through the Damageable as
## environmental damage; other attributes are unchanged.
func decrease_attribute(attribute_name: String, value: float):
	if attribute_name == "health" and damageable:
		damageable.apply_damage(DamageInfo.new(value, DamageInfo.Type.ENVIRONMENTAL))
		return
	super(attribute_name, value)


func take_fall_damage(amount: float) -> void:
	if damageable:
		damageable.apply_damage(DamageInfo.new(amount, DamageInfo.Type.FALL).at(global_position, Vector3.DOWN))
	else:
		super(amount)


## Melee block (WP-018): while the wielded melee weapon blocks, blunt / sharp / bite damage from the
## front is reduced by the weapon's block_reduction (stamina and durability are spent).
func _block_filter(info: DamageInfo) -> float:
	var m := get_node_or_null("Neck/Head/Wieldables/Melee") as MeleeWieldable
	if m == null or !m.is_blocking() or m.def == null:
		return 1.0
	var types : Array = m.def.block_types if !m.def.block_types.is_empty() else [DamageInfo.Type.BLUNT, DamageInfo.Type.SHARP, DamageInfo.Type.BITE]
	if !(int(info.type) in types):
		return 1.0
	if info.source is Node3D and (info.source as Node3D).is_inside_tree():
		var to := (info.source as Node3D).global_position - global_position
		to.y = 0.0
		var cam := get_node("Neck/Head/Eyes/Camera") as Node3D
		var fwd := -cam.global_transform.basis.z
		fwd.y = 0.0
		if to.length() > 0.01 and fwd.normalized().dot(to.normalized()) < 0.3:
			return 1.0   # from the side or behind
	m.on_blocked(info)
	return 1.0 - m.def.block_reduction


## Armour of the equipped body armour (WP-013 slot "body_armour") and of the top worn over it (WP-091), at most 0.9.
func _armour_for(_info: DamageInfo) -> float:
	if equipment == null or equipment.data == null:
		return 0.0
	var a := 0.0
	for slot in [&"body_armour", &"top"]:
		var d := EFTItemData.of(equipment.data.get_item(slot))
		a += d.armour if d else 0.0
	return minf(a, 0.9)


## Developer god mode (dev_god_mode, F10), debug builds only: the player ignores all damage.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("dev_god_mode") and OS.is_debug_build():
		Damageable.god_mode = !Damageable.god_mode
		if player_interaction_component:
			player_interaction_component.send_hint(null, "God mode %s" % ("on" if Damageable.god_mode else "off"))
		get_viewport().set_input_as_handled()


## WP-252: with the gamepad the view turns slower while he aims, and slower while somebody hostile is under the crosshair (looked for only while the
## stick is in use): a thumb is not as exact as a mouse.
const PAD_AIMING := 0.5
const PAD_ON_TARGET := 0.6
const PAD_TARGET_FAR := 30.0

func joy_look_factor() -> float:
	var k := 1.0
	var rig := get_node_or_null(^"Neck/Head/FPRig") as FPWeaponRig
	if rig and rig.aiming:
		k = PAD_AIMING
	if rig and rig.wielded_node() and pad_on_target(rig):
		k *= PAD_ON_TARGET
	return k


func pad_on_target(rig: FPWeaponRig) -> bool:
	var r := rig.get_aim_ray(PAD_TARGET_FAR)
	var n : Node = r.get("collider") if r.get("hit", false) else null
	if n == null:
		return false
	var hz := HitZone.of(n)
	var d : Damageable = hz.damageable() if hz else Damageable.on(n)
	return d != null and !d.is_dead and (d.get_parent() is Infected or d.get_parent() is PenglaiGuard)


func _on_options_changed() -> void:
	var ib := get_node_or_null(^"/root/InputBindings")
	apply_headbob_comfort(ib.headbob if ib else headbob_comfort)


## Scales the headbob intensities of the movement preset by [param scale] (0 disables headbob), and by nothing
## while reduced motion is on (WP-150; [member headbob_comfort] keeps the player's value).
func apply_headbob_comfort(scale: float) -> void:
	headbob_comfort = clampf(scale, 0.0, 1.0)
	if movement_settings == null:
		return
	var acc := get_node_or_null(^"/root/Accessibility")
	var k : float = headbob_comfort * (float(acc.motion()) if acc else 1.0)
	WIGGLE_ON_WALKING_INTENSITY = movement_settings.headbob_walk_intensity * k
	WIGGLE_ON_SPRINTING_INTENSITY = movement_settings.headbob_sprint_intensity * k
	WIGGLE_ON_CROUCHING_INTENSITY = movement_settings.headbob_crouch_intensity * k
