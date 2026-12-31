class_name CatalogVisual
extends Node3D
## Wrapper that shows a catalog model (WP-004, D-041). Gameplay scenes instance a wrapper, never the
## model. Sockets (see AssetCatalog) become child nodes reachable with [method socket]: a
## node following a bone (BoneFollow, WP-175), or the model's own node/Marker3D.

signal model_changed(model: Node3D)

@export var catalog_id : StringName = &"":
	set(v):
		catalog_id = v
		if is_inside_tree():
			rebuild()

## Placeholder kind when the ID is not in the catalog ("character", "arms", "weapon", "prop").
@export var placeholder_kind := "prop"

var model : Node3D
var is_placeholder := false
var _sockets := {}


func _ready() -> void:
	if catalog_id != &"":
		rebuild()


func rebuild() -> void:
	if model:
		model.queue_free()
		remove_child(model)
	for s in _sockets.values():
		if is_instance_valid(s) and s.get_parent() != null and s.get_meta(&"catalog_socket", false):
			s.queue_free()
	_sockets.clear()
	model = AssetCatalog.instantiate(catalog_id, placeholder_kind)
	is_placeholder = bool(model.get_meta(AssetCatalog.PLACEHOLDER_META, false))
	add_child(model)
	_bind_sockets()
	_after_build()
	model_changed.emit(model)


func entry() -> Dictionary:
	return AssetCatalog.entry(catalog_id)


## The node for socket [param socket_name] (hand_r, grip...), or null.
func socket(socket_name: StringName) -> Node3D:
	return _sockets.get(String(socket_name)) as Node3D


func socket_names() -> Array:
	return _sockets.keys()


func skeleton() -> Skeleton3D:
	var s := model.find_children("*", "Skeleton3D", true, false) if model else []
	return s[0] if s.size() else null


## World-space bounds of the visible meshes.
func visual_aabb() -> AABB:
	var out := AABB()
	var first := true
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		if !(mi as MeshInstance3D).is_visible_in_tree():
			continue
		var b : AABB = mi.global_transform * mi.get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out


func _bind_sockets() -> void:
	var map : Dictionary = entry().get("sockets", {})
	var sk := skeleton()
	if is_placeholder:
		for c in model.get_children():
			if c is Marker3D:
				_sockets[String(c.name)] = c
		return
	for s in map:
		var target : String = map[s]
		if sk and sk.find_bone(target) >= 0:
			var ba := BoneFollow.attach(sk, target, "Socket_" + s)   # WP-175 (KI-048): not BoneAttachment3D
			ba.set_meta(&"catalog_socket", true)
			_sockets[s] = ba
		else:
			var n := model.find_child(target, true, false) as Node3D
			if n:
				_sockets[s] = n


## Hook for subclasses.
func _after_build() -> void:
	pass
