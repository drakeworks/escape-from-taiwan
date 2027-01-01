class_name ZhenBody
extends Node3D
## Zhen's third-person body (WP-153, D-222): his own model (character.zhen) in place of the
## framework's capsule, wearing what he wears (Clothing.look, through zhen_body.gdshader and his mask) and walking or
## running with him. It hangs under the player's Body node, so the camera controller hides it in first person and
## draws it in third person and orbit (free roam), on the body's render layer.

const SHADER := preload("res://game/player/zhen_body.gdshader")
const MASK := preload("res://assets/people/zhen_mask.png")
const FEET_Y := -0.8   # the standing box is 1.6 m tall, centred on the player's origin
const WALK := 0.3      # m/s: idle below
const RUN := 3.4       # m/s: run above
const SPEEDS := {&"walk": 1.29, &"run": 2.93, &"crouch_walk": 0.70}      # what each clip covers (the catalogue's clip_speeds)

var player : CharacterBody3D
var visual : HumanoidVisual
var material : ShaderMaterial
var layer := 2
## His arms while he uses a power (WP-223), or null.
var arms : ZhenBodyArms
## His feet on the ground (WP-231).
var ground : BodyGround
var _clip : StringName = &""
var _air := 0.0
var _look : Array = []


## Puts the body under [param p]'s Body node, its capsule and visor hidden. Returns it.
static func attach(p: CharacterBody3D) -> ZhenBody:
	var host := p.get_node_or_null(^"Body") as MeshInstance3D
	if host == null:
		return null
	host.mesh = null
	var visor := host.get_node_or_null(^"Visor") as Node3D
	if visor:
		visor.visible = false
	var b := ZhenBody.new()
	b.name = "ZhenBody"
	b.player = p
	var cc := p.get_node_or_null(^"CameraController")
	if cc and "body_render_layer" in cc:
		b.layer = cc.body_render_layer
	host.add_child(b)
	return b


func _ready() -> void:
	position = Vector3(0, FEET_Y, 0)   # facing as the player does: the model, like him, looks down -Z
	visual = (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
	visual.name = "Visual"
	visual.catalog_id = &"character.zhen"
	add_child(visual)
	material = ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter(&"mask", MASK)
	for mi in visual.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		m.layers = 1 << (layer - 1)
		if m.skin == null:   # the props carried in the model (weapons) are not his
			m.visible = false
			continue
		if m.name != &"Body":      # his face and his teeth (WP-234) have pictures of their own: with the teeth's, which is none, all of him was white (WP-245)
			continue
		var src := m.mesh.surface_get_material(0) as BaseMaterial3D if m.mesh and m.mesh.get_surface_count() > 0 else null
		if src:
			material.set_shader_parameter(&"picture", src.albedo_texture)
			material.set_shader_parameter(&"relief", src.normal_texture)
			material.set_shader_parameter(&"shine", src.roughness_texture)
		m.set_surface_override_material(0, material)   # the hair, a surface of its own, stays as it is
	var sk := visual.find_children("*", "Skeleton3D", true, false)
	if !sk.is_empty():
		arms = ZhenBodyArms.new(sk[0] as Skeleton3D)
		add_child(arms)
		ground = BodyGround.attach(self, self, sk[0] as Skeleton3D, player)
		if !arms.can():
			arms.queue_free()
			arms = null
	var eq := player.get_node_or_null(^"Equipment") as EFTEquipment if player else null
	if eq:
		eq.equipment_changed.connect(func(_s, _i): apply_clothing())
	apply_clothing()
	_play(&"idle")


## Shows what Zhen wears: a top and gloves painted over his own shirt, forearms and hands.
func apply_clothing() -> void:
	var l := Clothing.look(player)
	_look = [l["sleeve"], l["forearm"], l["hand"]]
	var own := [Clothing.SHIRT, Clothing.SKIN, Clothing.SKIN]
	for i in 3:
		var c : Color = _look[i]
		material.set_shader_parameter([&"top_color", &"forearm_color", &"hand_color"][i], Color(c.r, c.g, c.b, 0.0 if c.is_equal_approx(own[i]) else 1.0))


## What shows on [top, forearms, hands] (for the tests).
func look_colours() -> Array:
	return _look


func _physics_process(_delta: float) -> void:
	if player == null:
		return
	var ap := visual.animation_player if visual else null
	if !is_visible_in_tree():   # first person (all of story mode): no animation to run
		if ap and ap.is_playing():
			ap.pause()
		return
	if ap and !ap.is_playing():
		ap.play()
	var flat := Vector3(player.velocity.x, 0, player.velocity.z)
	var speed := flat.length()
	var low : bool = player.get("is_crouching") == true
	_air = 0.0 if player.is_on_floor() else _air + _delta
	var want := &"idle" if speed < WALK else (&"walk" if speed < RUN else &"run")
	if low:
		want = &"crouch" if speed < WALK else &"crouch_walk"
	if _air > 0.12 and (absf(player.velocity.y) > 1.5 or (_clip == &"air" and _air < 1.0)):
		want = &"air"
	if want != _clip:
		_play(want)
	# As fast as he goes; sideways and backwards the legs go where he goes (WP-231: he ran at half the pace of the ground, and backwards as if forwards).
	var rate := 1.0
	if want in [&"walk", &"run", &"crouch_walk"]:
		var way := (global_transform.basis.orthonormalized().inverse() * flat).normalized()
		var turn_ := atan2(-way.x, -way.z)
		rate = clampf(speed / float(SPEEDS.get(want, 1.0)), 0.5, 2.4)
		if absf(turn_) > 1.9:
			turn_ = wrapf(turn_ + PI, -PI, PI)
			rate = -rate
		if ground:
			ground.way = turn_
	elif ground:
		ground.way = 0.0
	if ap:
		ap.speed_scale = rate
	if ground:
		ground.on = want != &"air"
		ground.runs = want == &"run"


func _play(clip: StringName) -> void:
	_clip = clip
	if visual:
		visual.play(clip, 0.2)


## The clip playing now (logical: idle, walk, run).
func clip() -> StringName:
	return _clip
