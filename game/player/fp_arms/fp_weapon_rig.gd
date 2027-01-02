class_name FPWeaponRig
extends Node3D
## First-person weapon handling (WP-007, D-047). Child "FPRig" of the player's Neck/Head.
## - Arms: the catalog's `arms.first_person` (FPArms, WP-220: Zhen's own two arms, a bone in every joint) inside a ViewmodelSpace, shown while a wieldable is
##   wielded: the right hand closed round the handle at the wieldable's grip (meta "fp_grip" on the wieldable node, in its local space), the left round the second one
##   of two-handed items (meta "fp_two_handed"; model node "ArmL").
## - ADS: for wieldables that opt in with meta "fp_ads_fov" (optional "fp_ads_offset"): holding
##   action_secondary narrows the camera FOV, centres the weapon, scales mouse sensitivity and hides
##   the crosshair. COGITO's own pistol/laser rifle keep their built-in ADS.
## - Sway (mouse motion), bob (ground speed), recoil hook ([method add_recoil]): the view climbs with the shot and comes back (WP-252). Reduced motion (WP-150, D-216)
##   stills the sway and the bob; the recoil stays (it tells the player the shot went off).
## - [method get_aim_ray]: the crosshair ray (Aim.from_camera) without the player's own body.
## - Seen from outside (free roam's other cameras; WP-223) his body's arms hold it (ZhenBodyArms), and it is a thing in the world.
## All of this is presentation: it runs per frame only while something is wielded.

signal ads_changed(aiming: bool)

@export var ads_speed := 10.0
@export var ads_sensitivity := 0.6
@export var hide_crosshair_in_ads := true
@export var sway_amount := 0.0025
@export var sway_max_deg := 4.0
@export var sway_return := 8.0
@export var bob_amount := 0.012
@export var bob_frequency := 1.6
@export var recoil_return := 10.0

var player : PlayerController
var pic : Node
var camera : Camera3D
var wieldables : Node3D
var arms_space : Node3D
var arms : CatalogVisual
var aiming := false
var ads_t := 0.0
var base_fov := 75.0
var _narrowed := false      # the view is being narrowed for aiming, or is on its way back
## The player's camera controller owns the FOV (it lerps toward target_fov every frame).
var cam_ctrl : Node
## The hand poses shown now, {R, L} (WP-147, HandPoses), and the item and model they were read from.
var hand_poses := {&"R": &"medium", &"L": &"medium"}
var _poses_for := [null, null]
var _handles := {}                 # side -> {pose, radius, axis (in the item's space)}
var _base_sens := 0.0
var _base_pos := Vector3.ZERO
var _base_rot := Vector3.ZERO
var _sway := Vector2.ZERO
var _bob_phase := 0.0
var _recoil := 0.0
## WP-252: how much of the climb is still to be given back (rad), how long until it begins, and where the view stood last.
var _climb := 0.0
var _climb_wait := 0.0
var _pitch_was := 0.0
const CLIMB_WAIT := 0.07
const CLIMB_BACK := 7.0
var _wielded : Node3D = null
var _acc : Node = null
var _short := Vector3.ZERO         # how far his body's hand is from where he would see it himself (m, world)
## WP-218: 0 the weapon in hand, 1 put down below the view while his hands do something else (a power: meta "hands_busy" on the player) or he drives.
var put_down := 0.0
## WP-240: 0..1, how far the gun is up and tipped over for reloading; and what the left hand brings to it.
var reloading := 0.0
## WP-245: 0..1, how far the weapon is drawn back to his right shoulder while the left hand pushes somebody off (meta "off_hand").
var aside := 0.0
var _load : MeshInstance3D = null
var _load_of : StringName = &""


func _ready() -> void:
	player = owner as PlayerController
	if player == null:
		var n := get_parent()
		while n and !(n is PlayerController):
			n = n.get_parent()
		player = n as PlayerController
	camera = player.get_node("Neck/Head/Eyes/Camera") as Camera3D
	wieldables = player.get_node_or_null("Neck/Head/Wieldables") as Node3D
	cam_ctrl = player.get_node_or_null("CameraController")
	_acc = get_node_or_null(^"/root/Accessibility")
	base_fov = float(cam_ctrl.get("target_fov")) if cam_ctrl and cam_ctrl.get("target_fov") else camera.fov
	if cam_ctrl and cam_ctrl.has_signal(&"fov_changed"):      # WP-254: chosen anew in the options; aimed, a weapon shows what it always did
		cam_ctrl.fov_changed.connect(func(fov: float) -> void: base_fov = fov)
	if wieldables:
		_base_pos = wieldables.position
		_base_rot = wieldables.rotation
	arms_space = (load("res://modules/wieldables/viewmodel/ViewmodelSpace.gd") as Script).new() as Node3D
	arms_space.name = "ArmsSpace"
	arms = (load("res://game/assets/fp_arms_visual.tscn") as PackedScene).instantiate() as CatalogVisual
	arms_space.visible = false
	arms_space.tree_entered.connect(func(): arms_space.add_child.call_deferred(arms), CONNECT_ONE_SHOT)   # after the space has looked for materials to turn into its own: these are
	(wieldables if wieldables else self).add_child.call_deferred(arms_space)
	_watch_clothing.call_deferred()


## WP-091: the arms wear what Zhen wears (Clothing.look); redone whenever his equipment changes.
func _watch_clothing() -> void:
	var eq := player.get_node_or_null(^"Equipment") as EFTEquipment
	if eq and !eq.equipment_changed.is_connected(_on_equipment_changed):
		eq.equipment_changed.connect(_on_equipment_changed)
	apply_clothing.call_deferred()


func _on_equipment_changed(_slot: StringName, _item) -> void:
	apply_clothing()


## The arms wear what Zhen wears (Clothing.look): a jacket covers the forearms, the watch and the bandage, gloves the hands.
func apply_clothing() -> void:
	var m := arms_model()
	if m:
		m.player = player
		m.dress()


func arms_model() -> FPArms:
	return arms.model as FPArms if arms else null


## What shows on the arms now (for the tests): [sleeve, forearm, hand].
func arm_colours() -> Array:
	var m := arms_model()
	return [m.look.sleeve, m.look.forearm, m.look.hand] if m else [null, null, null]


func wielded_node() -> Node3D:
	# The player's @onready references are set after this child's _ready: resolve lazily.
	if pic == null:
		pic = player.get("player_interaction_component")
	if pic == null or !pic.get("is_wielding"):
		return null
	return pic.get("equipped_wieldable_node") as Node3D


func can_ads() -> bool:
	var w := wielded_node()
	return w != null and w.has_meta(&"fp_ads_fov")


## The crosshair ray, excluding the player's body.
func get_aim_ray(max_distance: float) -> Dictionary:
	var ex : Array[RID] = [player.get_rid()]
	return Aim.from_camera(camera, max_distance, ex)


## 0 while reduced motion is on (WP-150), else 1.
func motion() -> float:
	return float(_acc.motion()) if _acc else 1.0


## Recoil hook (WP-019): kicks the view up by [param pitch_deg] and the weapon back.
func add_recoil(pitch_deg: float, kick := 0.04) -> void:
	var head := player.get_node("Neck/Head") as Node3D
	_give_back(0.0)      # (what he moved himself since the last look counts first)
	var was := head.rotation.x
	head.rotation.x = clampf(was + deg_to_rad(pitch_deg), deg_to_rad(-player.PITCH_LIMIT_DEG), deg_to_rad(player.PITCH_LIMIT_DEG))
	_climb += head.rotation.x - was
	_climb_wait = CLIMB_WAIT
	_pitch_was = head.rotation.x
	_recoil += kick


## The view sinks back to where he aimed before the shot (WP-252: it stayed up, 17 degrees after five shots). What he pulls down himself is not
## taken a second time.
func _give_back(delta: float) -> void:
	if _climb <= 0.0:
		return
	var head := player.get_node("Neck/Head") as Node3D
	_climb = maxf(_climb + minf(head.rotation.x - _pitch_was, 0.0), 0.0)
	_climb_wait -= delta
	if _climb_wait <= 0.0:
		var back := minf(_climb, (_climb * CLIMB_BACK + 0.03) * delta)
		head.rotation.x -= back
		_climb -= back
	_pitch_was = head.rotation.x


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and _wielded and !player.is_movement_paused:
		_sway += (event as InputEventMouseMotion).relative * sway_amount * (1.0 - ads_t * 0.7) * motion()


func _process(delta: float) -> void:
	_give_back(delta)
	var w := wielded_node()
	if w != _wielded:
		_on_wielded_changed(w)
	if w == null:
		var ibr := get_node_or_null(^"/root/InputBindings")
		if ibr:
			ibr.release(&"action_secondary")   # WP-121: a toggled aim ends with the weapon put away
		if ads_t > 0.0 or aiming:
			_set_aiming(false)
			ads_t = 0.0
			_apply(0.0)
		return
	var ib := get_node_or_null(^"/root/InputBindings")   # WP-121: hold or toggle
	var pressed : bool = ib.is_held(&"action_secondary") if ib else Input.is_action_pressed("action_secondary")
	var driving := player.has_meta(&"in_vehicle")      # KI-137: he drove with the weapon in front of the windscreen, and could aim it
	var want : bool = can_ads() and pressed and !driving and put_down <= 0.0 and reload_progress(w) < 0.0 and !player.is_movement_paused and !player.get("is_showing_ui")
	if want != aiming:
		_set_aiming(want)
	ads_t = move_toward(ads_t, 1.0 if aiming else 0.0, ads_speed * delta)
	# Sway decays towards rest; bob follows ground speed.
	var max_r := deg_to_rad(sway_max_deg)
	_sway = _sway.clamp(Vector2(-max_r, -max_r), Vector2(max_r, max_r))
	_sway = _sway.lerp(Vector2.ZERO, clampf(sway_return * delta, 0.0, 1.0))
	var speed := Vector2(player.velocity.x, player.velocity.z).length()
	if speed > 0.3 and player.is_on_floor():
		_bob_phase += delta * TAU * bob_frequency * clampf(speed / 3.0, 0.5, 2.0)
	else:
		_bob_phase = lerpf(_bob_phase, roundf(_bob_phase / PI) * PI, clampf(delta * 6.0, 0.0, 1.0))
	put_down = 1.0 if driving else move_toward(put_down, 1.0 if player.has_meta(&"hands_busy") else 0.0, delta * (7.0 if player.has_meta(&"hands_busy") else 3.5))
	aside = move_toward(aside, 1.0 if player.has_meta(&"off_hand") and (ads_t <= 0.0) else 0.0, delta * (11.0 if player.has_meta(&"off_hand") else 5.0))
	reloading = move_toward(reloading, 1.0 if reload_progress(w) >= 0.0 else 0.0, delta * 5.0)
	_recoil = lerpf(_recoil, 0.0, clampf(recoil_return * delta, 0.0, 1.0))
	_apply(speed)
	_align_hand(w)
	_from_outside(ZhenBodyArms.of(player), w)


## Seen from outside: his body's hands where these are, and the weapon where his body's hand got to (it does not reach as far as he sees himself reach).
func _from_outside(body: ZhenBodyArms, w: Node3D) -> void:
	if wieldables:
		wieldables.visible = !player.has_meta(&"in_vehicle") and (body == null or put_down < 0.25)
	var m := arms_model()
	if m == null or !m.is_inside_tree():
		return
	var two := bool(w.get_meta(&"fp_two_handed", false))
	(m.arms[1].root as Node3D).visible = body == null
	var off := player.has_meta(&"off_hand")
	(m.arms[-1].root as Node3D).visible = body == null and (two or reload_progress(w) >= 0.0) and !off
	if body == null or put_down >= 0.25:
		return
	for side in ([1, -1] if two and !off else [1]):
		if !m.arms[side].has("hand") or !m.holds.has(side):
			continue
		var want := m.global_transform.orthonormalized() * (m.arms[side].hand as Transform3D)
		if side < 0:
			want.origin = want.origin + _short
		var got := body.reach(side, want, m.holds[side].fingers, camera.global_basis.orthonormalized() * Vector3(0.45 * side, -0.85, 0.30))
		if side > 0:
			_short = got.origin - want.origin
	wieldables.global_position += _short


func _apply(speed: float) -> void:
	if wieldables == null:
		return
	var w := _wielded
	var ads_offset := Vector3.ZERO
	if w:
		ads_offset = w.get_meta(&"fp_ads_offset", Vector3(-w.position.x, -w.position.y - 0.12, 0.12))
	var bob_s := clampf(speed / 3.0, 0.0, 1.5) * (1.0 - ads_t * 0.8) * motion()
	var bob := Vector3(cos(_bob_phase) * bob_amount * bob_s, absf(sin(_bob_phase)) * bob_amount * bob_s, 0.0)
	wieldables.position = _base_pos + ads_offset * ads_t + bob + Vector3(0, -0.75 * put_down * put_down, _recoil + 0.12 * put_down)
	wieldables.rotation = _base_rot + Vector3(-_sway.y, -_sway.x, -_sway.x * 0.5)
	if reloading > 0.0 and w:      # turned about the gun's own grip, not about his eyes
		var k := smoothstep(0.0, 1.0, reloading)
		var knock := 0.0
		if reload_progress(w) >= 0.0:
			knock = maxf(0.0, 1.0 - absf(reload_stroke(w).x - 1.0) * 6.0) * motion()
		var turn := Basis.from_euler(RELOAD_TURN * k)
		wieldables.position += w.position - turn * w.position + (RELOAD_SHIFT + Vector3(0, float(RELOAD_LIFT.get(w.def.ammo_item_id, 0.0)) if w.get("def") else 0.0, 0) + Vector3(0, 0.008, 0.012) * knock) * k
		wieldables.rotation += RELOAD_TURN * k
	if aside > 0.0 and w:
		var k := smoothstep(0.0, 1.0, aside) * motion()
		var turn := Basis.from_euler(ASIDE_TURN * k)
		wieldables.position += w.position - turn * w.position + ASIDE_SHIFT * k
		wieldables.rotation += ASIDE_TURN * k
	# While he aims the view is this rig's; otherwise it is the camera controller's, with his own zoom (KI-136: it was written back at every frame).
	if ads_t > 0.0 or _narrowed:
		_narrowed = ads_t > 0.0
		var fov := lerpf(base_fov, float(w.get_meta(&"fp_ads_fov", base_fov)) if w else base_fov, ads_t)
		if cam_ctrl and cam_ctrl.get("target_fov") != null:
			cam_ctrl.set("target_fov", fov)
		else:
			camera.fov = fov


func _set_aiming(on: bool) -> void:
	if on == aiming:
		return
	aiming = on
	if on:
		if cam_ctrl and cam_ctrl.get("target_fov") != null and !_narrowed:
			base_fov = float(cam_ctrl.get("target_fov"))   # keep the player's zoom level; but not the half-aimed view of a moment ago (KI-135)
		_base_sens = player.MOUSE_SENS
		player.MOUSE_SENS = _base_sens * ads_sensitivity
	elif _base_sens > 0.0:
		player.MOUSE_SENS = _base_sens
	if hide_crosshair_in_ads:
		var hud := player.get_node_or_null(player.player_hud)
		var ch : Control = hud.get("crosshair") if hud else null
		if ch:
			ch.visible = !on
	ads_changed.emit(on)


func _on_wielded_changed(w: Node3D) -> void:
	_wielded = w
	arms_space.visible = w != null
	if w == null:
		return
	_align_hand(w)


## Puts the hands on the wieldable's grips (every frame, so animated wieldables carry the arms).
func _align_hand(w: Node3D) -> void:
	var m := arms_model()
	if m == null or !m.is_inside_tree():
		return
	var two := bool(w.get_meta(&"fp_two_handed", false))
	var going := reload_progress(w)
	(m.arms[-1].root as Node3D).visible = (two or going >= 0.0) and !player.has_meta(&"off_hand")
	var grip := w.to_global(w.get_meta(&"fp_grip", Vector3.ZERO) as Vector3)
	arms.position = (arms.get_parent() as Node3D).to_local(grip) - HAND_R
	var left : Variant = left_grip_point(w) if two else null
	_read_handles(w, grip, left)
	var turn := m.global_transform.basis.orthonormalized().inverse()
	var wb := w.global_transform.basis
	m.hold(1, HAND_R, turn * (wb * (_handles[&"R"].axis as Vector3)), _handles[&"R"].pose, _handles[&"R"].radius, arms.position)
	if left != null:
		m.hold(-1, m.to_local((left as Vector3) + wb * (_handles[&"L"].off as Vector3)), turn * (wb * (_handles[&"L"].axis as Vector3)), _handles[&"L"].pose, _handles[&"L"].radius, arms.position)
	_hold_load(w, m, left, going, turn)


const ASIDE_TURN := Vector3(0.06, -0.16, -0.22)
const ASIDE_SHIFT := Vector3(0.05, 0.045, 0.05)


#region Reloading (WP-240)
const RELOAD_TURN := Vector3(0.30, 0.22, -0.38)
const RELOAD_SHIFT := Vector3(-0.07, 0.05, 0.03)
## The left hand comes from here (in the camera's space): below the view, where his pockets are.
const POCKET := Vector3(-0.20, -0.62, -0.30)
## Where each thing is put in: along the line from grip to muzzle, and down from it (m); and how the fingers hold it.
const LOAD_AT := {&"ammo_9mm": [0.0, 0.11], &"nails": [0.12, 0.10], &"ammo_12gauge": [0.28, 0.035], &"flare_cartridge": [0.35, 0.02],
	&"rebar": [0.45, 0.0], &"speargun_spear": [0.42, 0.0], &"steel_balls": [0.75, -0.02]}
## Guns loaded from below come up higher, or the left hand would do it out of sight.
const RELOAD_LIFT := {&"ammo_9mm": 0.13, &"nails": 0.12, &"flare_cartridge": 0.04, &"steel_balls": 0.04}


func reload_progress(w: Node3D) -> float:
	return w.reload_progress() if w and w.has_method(&"reload_progress") else -1.0


## The left hand now: x 0 in the pocket .. 1 at the gun; y 1 on the way there (with something in it), 0 on the way back.
func reload_stroke(w: Node3D) -> Vector2:
	var t := clampf((reload_progress(w) - 0.12) / 0.76, 0.0, 1.0) * float(w.reload_motions())
	var c := 1.0 if t >= w.reload_motions() else fposmod(t, 1.0)
	return Vector2(smoothstep(0.05, 0.55, c), 1.0) if c < 0.68 else Vector2(1.0 - smoothstep(0.68, 1.0, c), 0.0)


func load_point(w: Node3D) -> Vector3:
	var v := w.get("visual") as CatalogVisual
	var g := v.socket(&"grip") if v else null
	var e := v.socket(&"muzzle") if v else null
	var a := g.global_position if g else w.global_position
	var b := e.global_position if e else a - w.global_basis.z * 0.3
	var at : Array = LOAD_AT.get(w.def.ammo_item_id, [0.0, 0.1])
	return a.lerp(b, at[0]) - w.global_basis.y.normalized() * float(at[1])


func _hold_load(w: Node3D, m: FPArms, left: Variant, going: float, turn: Basis) -> void:
	if going < 0.0:
		if _load:
			_load.visible = false
		return
	var s := reload_stroke(w)
	var pocket := camera.global_transform * POCKET
	var from := pocket
	if left != null and (going < 0.12 or going > 0.88):      # it leaves the fore-end first and goes back to it last
		from = pocket.lerp(left as Vector3, 1.0 - smoothstep(0.0, 0.12, going) if going < 0.5 else smoothstep(0.88, 1.0, going))
	var at := from.lerp(load_point(w), s.x)
	var fwd := -w.global_basis.z.normalized()
	m.hold(-1, m.to_local(at), turn * fwd, &"medium", 0.014, arms.position)
	if _load_of != w.def.ammo_item_id:
		_load_of = w.def.ammo_item_id
		if _load == null:
			_load = MeshInstance3D.new()
			_load.name = "Load"
			arms_space.add_child(_load)
		_load.mesh = _made(_load_of == &"ammo_12gauge") if _load_of in [&"ammo_9mm", &"nails", &"ammo_12gauge"] else ItemModels.shot(_load_of)
		for i in _load.mesh.get_surface_count():
			_load.set_surface_override_material(i, load(InHand.HELD))
		_load.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_load.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))
	_load.visible = s.y > 0.5
	_load.global_transform = Transform3D(w.global_basis.orthonormalized(), at + (w.global_basis.y.normalized() * 0.04 if _load_of in [&"ammo_9mm", &"nails"] else Vector3.ZERO))


## What has no model of its own: a dark magazine (11 cm), a red shotgun shell.
static func _made(shell: bool) -> Mesh:
	var prim : PrimitiveMesh
	if shell:
		prim = CylinderMesh.new()
		prim.top_radius = 0.0095
		prim.bottom_radius = 0.0095
		prim.height = 0.062
		prim.radial_segments = 14
	else:
		prim = BoxMesh.new()
		prim.size = Vector3(0.020, 0.085, 0.030)
	var a := prim.get_mesh_arrays()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lie := Basis(Vector3.RIGHT, -PI * 0.5) if shell else Basis.IDENTITY
	for i in a[Mesh.ARRAY_INDEX]:
		var v : Vector3 = a[Mesh.ARRAY_VERTEX][i]
		var brass : bool = shell and v.y < 0.0 and a[Mesh.ARRAY_NORMAL][i].y < -0.5
		st.set_color(Color(0.80, 0.68, 0.40) if brass else (Color(0.80, 0.16, 0.13) if shell else Color(0.24, 0.24, 0.25)))      # (the square root of the colour)
		st.set_uv2(Vector2(0.35, 0.9) if brass else Vector2(0.5, 0.0 if shell else 0.6))
		st.set_uv(Vector2.ZERO)
		st.set_normal(lie * a[Mesh.ARRAY_NORMAL][i])
		st.add_vertex(lie * v)
	return st.commit()
#endregion


## Reads the handles of [param w] (WP-147): once per item and model; their axes are kept in the item's own space.
func _read_handles(w: Node3D, grip: Vector3, left: Variant) -> void:
	var v := w.get("visual") as CatalogVisual
	var key := [w, v.model if v else null]
	if key == _poses_for:
		return
	_poses_for = key
	var tip : Node3D = null
	if v:
		tip = v.socket(&"muzzle")
		if tip == null:
			tip = v.socket(&"tip")
	var inv := w.global_transform.basis.inverse()
	_handles = HandPoses.handles(w, grip, left, tip.global_position if tip else null)
	for side in _handles:
		_handles[side].axis = inv * (_handles[side].axis as Vector3)
		var p : Variant = grip if side == &"R" else left
		_handles[side].off = inv * ((_handles[side].at as Vector3) - (p as Vector3)) if p != null else Vector3.ZERO      # from the grip's point to the handle's middle
		hand_poses[side] = _handles[side].pose


## Where the right handle lies in the arms model (the marker HandR of fp_arms.tscn).
const HAND_R := Vector3(0.2, -0.22, -0.56)
## The left hand's place on the item when it gives none (meta "fp_grip_l"): this far along the grip-to-tip line
## for a melee weapon (above the right hand), this fraction of the way to the muzzle for a gun (the fore-end).
const LEFT_ALONG_MELEE := 0.13
const LEFT_ALONG_GUN := 0.45

## Where the left hand holds [param w] (global); or null when the item has no line to hold.
func left_grip_point(w: Node3D) -> Variant:
	if w.has_meta(&"fp_grip_l"):
		return w.to_global(w.get_meta(&"fp_grip_l") as Vector3)
	var v := w.get("visual") as CatalogVisual
	if v == null:
		return null
	var g := v.socket(&"grip")
	var end := v.socket(&"muzzle")
	var gun := end != null
	if end == null:
		end = v.socket(&"tip")
	if g == null or end == null:
		return null
	var a := g.global_position
	var b := end.global_position
	if a.distance_to(b) < 0.05:
		return null
	return a.lerp(b, LEFT_ALONG_GUN) if gun else a + (b - a).normalized() * LEFT_ALONG_MELEE


## Where the left hand is now (global): the middle of the handle it is closed round; null without arms.
func left_hand_global() -> Variant:
	var hl := arms.socket(&"hand_l") if arms else null
	return hl.global_position if hl else null
