class_name TorchHook
extends StaticBody3D
## The emergency torch in its holder on a wall, as by every front door in Taiwan (WP-246): taken once (flag torch_<id>), and worn at once. Who has
## none yet and comes by is told that it is there. Places: the flat's hall, and the station below Songshou for who left without it.

signal object_state_updated(interaction_text: String)

const FONT := preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
const SIZE := Vector3(0.16, 0.34, 0.12)

var id := ""
## Says that it hangs here only once this story flag is set ("": always).
var tell_after := ""
## How near he is when he is told.
var near := 2.6
var interaction_text := ""
var interaction_nodes : Array[Node] = []
var look : Node3D                    # the torch itself, while it hangs there
var _told := false
var _tick := 0.0


## At [param at] under [param parent] (its own space), its back to the wall and its front turned by [param yaw].
static func put(parent: Node, hook_id: String, at: Vector3, yaw: float, after := "") -> TorchHook:
	var h := TorchHook.new()
	h.name = "TorchHook_" + hook_id
	h.id = hook_id
	h.tell_after = after
	h.position = at
	h.rotation.y = yaw
	parent.add_child(h)
	return h


func _ready() -> void:
	collision_layer = 2      # looked at and taken; nobody bumps into it
	collision_mask = 0
	add_to_group("interactable")
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = SIZE
	cs.shape = bs
	cs.position.z = SIZE.z * 0.5
	add_child(cs)
	_holder()
	look = ItemModels.show(&"torch")
	if look:
		look.rotation = Vector3(0, 0, -PI * 0.5)      # its lens down
		look.position = Vector3(-0.026, -0.005, 0.045)
		add_child(look)
	var act := (load("res://framework/interaction/components/BasicInteraction.tscn") as PackedScene).instantiate()
	add_child(act)
	interaction_nodes.append(act)
	interaction_text = "Take the torch"
	var mm := _mm()
	if mm:
		mm.flag_changed.connect(func(f, _v): if String(f) == flag(): _show())
	_show()


func flag() -> String:
	return "torch_" + id


func _mm() -> Node:
	return get_node_or_null(^"/root/MissionManager")


func taken() -> bool:
	return _mm() != null and bool(_mm().get_flag(flag(), false))


func _show() -> void:
	var here := !taken()
	if look:
		look.visible = here
	collision_layer = 2 if here else 0
	set_process(here)
	object_state_updated.emit(interaction_text)


func _holder() -> void:
	var kit := MeshKit.new()
	var white := StandardMaterial3D.new()
	white.albedo_color = Color(0.86, 0.85, 0.81)
	white.roughness = 0.55
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.70, 0.07, 0.06)
	red.roughness = 0.5
	var lamp := StandardMaterial3D.new()      # the little light that says it is there, in the dark too
	lamp.albedo_color = Color(0.9, 0.1, 0.05)
	lamp.emission_enabled = true
	lamp.emission = Color(1.0, 0.12, 0.05)
	lamp.emission_energy_multiplier = 2.5
	kit.set_material("w", white)
	kit.set_material("r", red)
	kit.set_material("l", lamp)
	kit.box("w", Vector3(0, 0.0, 0.006), Vector3(0.11, 0.33, 0.012))
	kit.box("r", Vector3(0, 0.1375, 0.0128), Vector3(0.11, 0.055, 0.003))
	kit.box("l", Vector3(0.042, 0.095, 0.014), Vector3(0.008, 0.008, 0.006))
	for y in [0.045, -0.035]:      # the two clips
		for x in [-0.021, 0.021]:
			kit.box("w", Vector3(x, y, 0.028), Vector3(0.004, 0.016, 0.040))
	var mi := MeshInstance3D.new()
	mi.name = "Holder"
	mi.mesh = kit.commit()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	for t : Array in [["緊急", 0.146, 30], ["EMERGENCY TORCH", 0.121, 11]]:
		var l := Label3D.new()
		l.text = t[0]
		l.font = FONT
		l.font_size = t[2] * 2
		l.pixel_size = 0.00034
		l.outline_size = 0
		l.modulate = Color(0.97, 0.95, 0.90)
		l.position = Vector3(0, t[1], 0.0150)
		l.shaded = true
		l.double_sided = false
		add_child(l)


func interact(pic) -> void:
	if taken():
		return
	var p := StoryKit.player(get_tree())
	if Torch.has(p):
		StoryKit.hint(get_tree(), "You have a torch already.")
		return
	if !Torch.give(p):
		return
	if _mm():
		_mm().set_flag(flag(), true)
	_show()
	if pic and pic.has_method("send_hint"):
		pic.send_hint(ItemDatabase.get_item(&"torch").icon, "A torch. %s switches it on and off. In the dark, they see it from far away." % InputLabels.label(&"flashlight"))


func _process(delta: float) -> void:
	_tick -= delta
	if _told or _tick > 0.0:
		return
	_tick = 0.4
	var p := StoryKit.player(get_tree())
	if p == null or p.global_position.distance_to(global_position) > near or bool(p.get("is_movement_paused")) or Torch.has(p):
		return
	if tell_after != "" and !(_mm() and bool(_mm().get_flag(tell_after, false))) and !GameMode.is_free_roam():
		return
	_told = true
	StoryKit.hint(get_tree(), "There is a torch on the wall.")
