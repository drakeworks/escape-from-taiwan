class_name InHand
extends RefCounted
## WP-220: what Zhen holds is drawn as his hands are: with their own angle of view (the shader global viewmodel_fov) and before the world, so that no wall cuts into it
## and the fingers close round it, not over it.

const ITEM := "res://assets/items/item.tres"
const HELD := "res://assets/items/item_held.tres"


## Turns [param model]'s materials into those of a thing in the hand.
static func dress(model: Node3D) -> void:
	if model == null:
		return
	for mi : MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		var held := false
		for s in mi.mesh.get_surface_count():
			var m := mi.get_active_material(s)
			if m and m.resource_path == ITEM:
				mi.set_surface_override_material(s, load(HELD))
				held = true
		if held:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))      # it is drawn where the hands' angle of view puts it, not where it is


## Where in the world a point of something held is seen to be: a flame at the muzzle goes there.
static func seen_at(cam: Camera3D, p: Vector3) -> Vector3:
	if cam == null:
		return p
	var own := float(ProjectSettings.get_setting("shader_globals/viewmodel_fov", {"value": 75.0}).value)
	var k := tan(deg_to_rad(cam.fov) * 0.5) / tan(deg_to_rad(own) * 0.5)
	var l := cam.global_transform.affine_inverse() * p
	return cam.global_transform * Vector3(l.x * k, l.y * k, l.z)
