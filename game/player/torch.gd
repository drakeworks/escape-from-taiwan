class_name Torch
extends Node3D
## The torch (WP-246, D-313, KI-118): worn in the bag's "Light" place (any item tagged "light" there), clipped to the strap, so both hands stay free.
## The Torch key (`flashlight`: T; Y with nothing to carry in front) switches it. No batteries. It follows his eyes, a breath behind them.
## Who is in the dark with a light is seen: see [method shine], asked by the infected's [Perception].
## A child of the player. Whether it burns is saved with the equipment.

signal switched(on: bool)

const SLOT := &"light"
const ITEM := &"torch"
const RANGE := 34.0
const ANGLE := 31.0                  # half the cone, its dim rim included
## The beam's half angle as the infected feel it: who stands in it is dazzled.
const BEAM := 20.0
const AT := Vector3(0.15, -0.22, -0.06)      # from his eyes: the strap, right of his chest
const LAG := 16.0
## First person's arms and what they hold keep to a layer of their own: a beam from a hand's breadth away would burn them white.
const ARMS_LAYER := 13
const CLICK := [preload("res://assets/audio/Kenney/UiAudio/switch2.ogg"), preload("res://assets/audio/Kenney/UiAudio/switch1.ogg")]

static var _disc : GradientTexture2D

var player : Node3D
## Switched on (it may still not burn: see [method burning]).
var on := false
var beam : SpotLight3D
var near : OmniLight3D
var _click : AudioStreamPlayer
var _way := Basis.IDENTITY
var _seen := false
var _no_torch_at := -100.0


static func of(p: Node) -> Torch:
	return p.get_node_or_null(^"Torch") as Torch if p else null


## The torch [param p] wears, or null.
static func worn(p: Node) -> InventoryItemPD:
	var eq := p.get("equipment") as EFTEquipment if p else null
	return eq.data.get_item(SLOT) if eq else null


## Gives [param p] a torch, clipped on when nothing is there yet. Returns false when he wears or carries one already.
static func give(p: Node) -> bool:
	if has(p):
		return false
	var eq := p.get("equipment") as EFTEquipment if p else null
	var slot := ItemDatabase.make_slot(ITEM, 1)
	if eq == null or slot == null:
		return false
	eq.data.slots[EquipmentPD.slot_index(SLOT)] = slot
	eq._changed(SLOT)
	return true


static func has(p: Node) -> bool:
	return worn(p) != null or _in_bag(p) >= 0


static func _in_bag(p: Node) -> int:
	var inv = p.get("inventory_data") if p else null
	if inv:
		for i in inv.inventory_slots.size():
			var s : InventorySlotPD = inv.inventory_slots[i]
			if s and s.inventory_item and EquipmentPD.slot_for_item(s.inventory_item) == SLOT:
				return i
	return -1


## A beam as it leaves a cheap torch: a bright middle, a ring, a dim rim. Also for the picture tools (--torch).
static func make_beam() -> SpotLight3D:
	if _disc == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.14, 0.28, 0.42, 0.56, 0.62, 0.70, 0.92, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1), Color(0.96, 0.96, 0.96), Color(0.72, 0.72, 0.71), Color(0.48, 0.475, 0.465), Color(0.37, 0.36, 0.35), Color(0.35, 0.34, 0.325), Color(0.20, 0.195, 0.19), Color(0.09, 0.087, 0.083), Color(0, 0, 0)])
		_disc = GradientTexture2D.new()
		_disc.gradient = g
		_disc.width = 256
		_disc.height = 256
		_disc.fill = GradientTexture2D.FILL_RADIAL
		_disc.fill_from = Vector2(0.5, 0.5)
		_disc.fill_to = Vector2(1.0, 0.5)
	var l := SpotLight3D.new()
	l.name = "Beam"
	l.light_color = Color(1.0, 0.95, 0.84)
	l.light_energy = 11.0
	l.light_specular = 0.35
	l.spot_range = RANGE
	l.spot_attenuation = 0.65
	l.spot_angle = ANGLE
	l.spot_angle_attenuation = 0.4
	l.light_projector = _disc
	l.shadow_enabled = true
	l.shadow_bias = 0.06
	l.shadow_blur = 1.4
	l.light_volumetric_fog_energy = 0.35
	l.light_cull_mask = 0xFFFFF & ~(1 << (ARMS_LAYER - 1))
	# A hand's breadth off his eyes it would miss what is right in front: it turns in by that much at five metres.
	l.rotation = Vector3(atan2(-AT.y, 5.0), atan2(AT.x, 5.0), 0.0)
	return l


## What comes back from walls and floor: a little light round him.
static func make_near() -> OmniLight3D:
	var l := OmniLight3D.new()
	l.name = "Near"
	l.light_color = Color(1.0, 0.94, 0.82)
	l.light_energy = 0.3
	l.light_specular = 0.0
	l.omni_range = 4.5
	l.omni_attenuation = 0.8
	l.position = Vector3(0, 0.1, -0.5)
	return l


## Both under one node, for a camera of its own (shot_grid.gd).
static func make_lights() -> Node3D:
	var n := Node3D.new()
	n.add_child(make_beam())
	n.add_child(make_near())
	return n


func _ready() -> void:
	name = "Torch"
	player = get_parent() as Node3D
	top_level = true
	beam = make_beam()
	beam.visible = false
	add_child(beam)
	near = make_near()
	near.visible = false
	add_child(near)
	_click = AudioStreamPlayer.new()
	_click.bus = &"SFX"
	_click.volume_db = -14.0
	add_child(_click)
	get_tree().node_added.connect(_on_node_added)
	var eq := player.get("equipment") as EFTEquipment
	if eq:
		eq.equipment_changed.connect(func(slot: StringName, item): if slot == SLOT and item == null: on = false)


## It gives light: switched on, still worn, and he is on foot and alive.
func burning() -> bool:
	return on and worn(player) != null and !bool(player.get("is_dead")) and !player.has_meta(&"in_vehicle")


## How much it gives him away at [param darkness] (0 day .. 1 night): nothing while it does not burn.
func shine(darkness: float) -> float:
	return clampf(darkness, 0.0, 1.0) if burning() else 0.0


## [param point] is in the beam.
func lights_up(point: Vector3) -> bool:
	var to := point - beam.global_position
	return burning() and to.length() < RANGE and rad_to_deg((-beam.global_transform.basis.z).angle_to(to)) < BEAM


## As it was when the game was saved.
func set_quietly(to: bool) -> void:
	on = to
	if on:
		_spare_arms()


func switch(to := !on) -> void:
	if to == on:
		return
	on = to
	_click.stream = CLICK[0 if on else 1]
	_click.play()
	if on:
		_spare_arms()
	_follow(0.0)
	switched.emit(on)


#region The arms and what they hold, out of the beam
func _spare_arms() -> void:
	var neck := player.get_node_or_null(^"Neck")
	if neck:
		for g in neck.find_children("*", "GeometryInstance3D", true, false):
			_spare(g)


func _on_node_added(n: Node) -> void:
	if on and n is GeometryInstance3D:
		var neck := player.get_node_or_null(^"Neck")
		if neck and neck.is_ancestor_of(n):
			_spare(n)


static func _spare(g: GeometryInstance3D) -> void:
	g.layers = (g.layers & ~1) | (1 << (ARMS_LAYER - 1))
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
#endregion


func _unhandled_input(event: InputEvent) -> void:
	_press(event)


## The key was pressed. A gamepad's Y is also "pick up, carry, second use" and belongs to that while something in front has it.
func _press(event: InputEvent) -> void:
	if !event.is_action_pressed(&"flashlight") or event.is_echo():
		return
	if bool(player.get("is_dead")) or bool(player.get("is_showing_ui")) or bool(player.get("is_movement_paused")) or player.has_meta(&"in_vehicle") or get_tree().paused:
		return
	if event.is_action_pressed(&"interact2") and _second_use():
		return
	if worn(player) == null:
		var i := _in_bag(player)
		if i < 0:
			if PlayClock.msec() / 1000.0 - _no_torch_at > 2.0:
				_no_torch_at = PlayClock.msec() / 1000.0
				StoryKit.hint(get_tree(), "You have no torch.")
			return
		(player.get("equipment") as EFTEquipment).equip_from_inventory(i)
	switch()


## Something in front (or in his arms) wants interact2.
func _second_use() -> bool:
	var pic = player.get("player_interaction_component")
	if pic == null:
		return false
	if pic.is_carrying:
		return true
	var ray = pic.interaction_raycast
	if ray and ray.is_colliding():
		for n in PlayerInteractionComponent.get_interaction_nodes_of(ray.get_collider()):
			if n.input_map_action == "interact2" and !n.is_disabled:
				return true
	return false


func _process(delta: float) -> void:
	_follow(delta)


func _follow(delta: float) -> void:
	var lit := burning()
	if lit and !beam.visible:
		beam.shadow_enabled = GraphicsQuality.level != &"low"
	beam.visible = lit
	near.visible = lit
	if !lit:
		_seen = false
		return
	var eyes := player.get_node_or_null(^"Neck/Head/Eyes/Camera") as Node3D
	var cc = player.get_node_or_null(^"CameraController")
	var from := eyes.global_transform
	var at := AT
	if cc and cc.is_third_person():      # seen from outside it sits on his chest and points where he faces
		var body := player.get_node_or_null(^"Body") as Node3D
		from = Transform3D(body.global_transform.basis.orthonormalized(), body.global_position)
		at = Vector3(0.10, 0.45, -0.24)
	var want := from.basis.orthonormalized()
	_way = want if !_seen or delta <= 0.0 else _way.slerp(want, 1.0 - exp(-LAG * delta)).orthonormalized()
	_seen = true
	global_transform = Transform3D(_way, from.origin + want * at)
