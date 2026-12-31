class_name ButaneProp
extends StaticBody3D
## A butane canister lying where it was thrown (WP-111): explodes (ThrowEffects.blast) when it takes any
## damage (a shot, a swing) or when a fire or another blast reaches it.

var radius := 4.0
var damage := 70.0
var exploded := false


func _ready() -> void:
	add_to_group(&"butane_prop")
	collision_layer = 1
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = 0.06
	sh.height = 0.2
	cs.shape = sh
	cs.position.y = 0.1
	add_child(cs)
	var mi := MeshInstance3D.new()
	mi.mesh = ItemModels.mesh(&"butane_canister")
	mi.rotation.z = PI * 0.5
	mi.position = Vector3(0.095, 0.036, 0)
	add_child(mi)
	var hp := CogitoHealthAttribute.new()
	hp.attribute_name = "health"
	hp.value_max = 1.0
	hp.value_start = 1.0
	add_child(hp)
	var dmg := Damageable.new()
	dmg.name = "Damageable"
	add_child(dmg)
	dmg.damaged.connect(_on_damaged)


func _on_damaged(_info) -> void:
	call_deferred(&"explode")


func explode() -> void:
	if exploded or !is_inside_tree():
		return
	exploded = true
	ThrowEffects.blast(get_tree(), global_position, radius, damage, self)
	queue_free()
