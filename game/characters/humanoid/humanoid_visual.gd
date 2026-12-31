class_name HumanoidVisual
extends CatalogVisual
## Humanoid wrapper (WP-004): a catalog character (infected, survivors) with logical animation clips.
## Locomotion blending and state machines come in WP-006 (AnimationTree); this plays single clips.

const SKIN_DEPTH := 0.30
const FACE_DEPTH := 0.14
const HAIR := preload("res://game/characters/humanoid/hair.gdshader")
const HAIR_SOFT := preload("res://game/characters/humanoid/hair_soft.gdshader")

var animation_player : AnimationPlayer
var swing : BodySwing             # what hangs on the body, or null
var held : Node3D                 # what the entry puts in a hand
var own_clips := {}               # logical clip -> this one's own, of the entry's clip_choices: not every runner runs alike (KI-088)


func _after_build() -> void:
	_hold()
	_skin()
	swing = BodySwing.attach(model, skeleton()) if !Engine.is_editor_hint() else null
	var aps := model.find_children("*", "AnimationPlayer", true, false)
	animation_player = aps[0] if aps.size() else null
	own_clips = {}
	if animation_player:
		var choices : Dictionary = entry().get("clip_choices", {})
		for logical : String in choices:
			own_clips[logical] = (choices[logical] as Array).pick_random()
		for logical in AssetCatalog.LOOPING_CLIPS:
			var n := clip_name(logical)
			if n != "" and animation_player.has_animation(n):
				animation_player.get_animation(n).loop_mode = Animation.LOOP_LINEAR


## WP-220, WP-222: light goes a little way into skin (the people's roughness pictures say in red where skin is); grown hair gets its own way with light.
func _skin() -> void:
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or mi.skin == null:
			continue
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i) as StandardMaterial3D
			if m == null:
				continue
			if m.resource_name in ["Person", "Head"] and !m.subsurf_scatter_enabled:
				m.subsurf_scatter_enabled = true
				m.subsurf_scatter_strength = SKIN_DEPTH if m.resource_name == "Person" else FACE_DEPTH
				m.subsurf_scatter_skin_mode = true
				m.subsurf_scatter_texture = m.roughness_texture
				if m.resource_name == "Head":     # the same picture says in blue how much of the sky a place sees
					m.metallic_specular = 0.36
					m.ao_enabled = true
					m.ao_texture = m.roughness_texture
					m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
					m.ao_light_affect = 0.25
			elif m.resource_name == "Strands":
				mi.mesh.surface_set_material(i, hair_like(m))


## The hair's material (hair.gdshader) for what the model says of it: its picture, its relief, its colour.
static func hair_like(m: StandardMaterial3D) -> ShaderMaterial:
	var h : ShaderMaterial = null
	for shader: Shader in [HAIR_SOFT, HAIR]:
		var n := ShaderMaterial.new()
		n.resource_name = "Hair"
		n.shader = shader
		n.set_shader_parameter(&"hairs", m.albedo_texture)
		n.set_shader_parameter(&"relief", m.normal_texture)
		n.set_shader_parameter(&"tint", m.albedo_color)
		n.set_shader_parameter(&"gloss", clampf(2.2 - 2.0 * m.roughness, 0.2, 2.0))
		n.next_pass = h
		h = n
	return h


## What the entry puts in a hand (AssetCatalog's held): a guard's rifle.
func _hold() -> void:
	held = null
	var h : Dictionary = entry().get("held", {})
	var s := socket(StringName(h.get("socket", "hand_r"))) if !h.is_empty() else null
	if s == null or !ResourceLoader.exists(String(h.path)):
		return
	var n := (load(h.path) as PackedScene).instantiate() as Node3D
	n.name = String(h.get("name", "Held"))
	n.position = h.get("pos", Vector3.ZERO)
	n.rotation_degrees = h.get("rot", Vector3.ZERO)
	n.scale = Vector3.ONE * float(h.get("scale", 1.0))
	s.add_child(n)
	held = n


## Where the barrel of what is held ends (world), or null.
func muzzle() -> Variant:
	if held == null or !held.is_inside_tree() or !entry().get("held", {}).has("muzzle"):
		return null
	return held.global_transform * (entry().held.muzzle as Vector3)


## The model's clip for a logical clip (idle, walk, death_1...), or "".
func clip_name(logical: StringName) -> String:
	return String(own_clips.get(String(logical), entry().get("clips", {}).get(String(logical), "")))


func has_clip(logical: StringName) -> bool:
	var n := clip_name(logical)
	return animation_player != null and n != "" and animation_player.has_animation(n)


func play(logical: StringName, blend := 0.15, speed := 1.0) -> bool:
	if !has_clip(logical):
		return false
	animation_player.play(clip_name(logical), blend, speed)
	return true


func current_clip() -> String:
	return animation_player.current_animation if animation_player else ""
