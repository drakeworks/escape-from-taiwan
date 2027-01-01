class_name ThrowEffects
## Effects where something lands (WP-111, D-072), reusable by other weapons (WP-122): a blast, a fire
## area, a firecracker string, a butane canister lying on the ground. All are plain nodes in the world;
## damage goes through Damageable.deal, sound through NoiseSystem.

const LOS_MASK := 1


## Explosion at [param pos]: EXPLOSION damage to every Damageable within [param radius] with line of sight,
## [param damage] at the centre falling to 30 % at the edge; heavy hits stagger; a loud noise. Returns the
## damaged nodes.
static func blast(tree: SceneTree, pos: Vector3, radius: float, damage: float, source: Node = null) -> Array:
	var hit := []
	var world := (tree.current_scene as Node3D).get_world_3d() if tree.current_scene is Node3D else null
	for d in tree.get_nodes_in_group(&"damageable"):
		var owner := (d as Node).get_parent() as Node3D
		if owner == null or !is_instance_valid(owner):
			continue
		var centre := owner.global_position + Vector3(0, 0.8, 0)
		var dist := centre.distance_to(pos)
		if dist > radius:
			continue
		if world:
			var q := PhysicsRayQueryParameters3D.create(pos + Vector3(0, 0.3, 0), centre, LOS_MASK)
			if owner is CollisionObject3D:
				var ex : Array[RID] = [owner.get_rid()]
				q.exclude = ex
			var r := world.direct_space_state.intersect_ray(q)
			if !r.is_empty() and r.collider != owner and !(owner as Node).is_ancestor_of(r.collider):
				continue
		var amount := damage * lerpf(1.0, 0.3, dist / radius)
		var info := DamageInfo.new(amount, DamageInfo.Type.EXPLOSION, source)
		info.stagger = amount >= damage * 0.5
		info.direction = (centre - pos).normalized()
		(d as Damageable).apply_damage(info)
		hit.append(owner)
	NoiseSystem.emit_noise(pos, 35.0, 1.0, NoiseEvent.Type.IMPACT, source)
	var flash := OmniLight3D.new()
	flash.light_color = Color(1.0, 0.7, 0.35)
	flash.light_energy = 6.0
	ImpactFx.burst(tree, pos + Vector3(0, 0.35, 0), Vector3.UP, &"blast")      # WP-240: before, a blast was only a light
	_scorch(tree, pos, radius * 0.75)
	flash.omni_range = radius * 2.0
	tree.current_scene.add_child(flash)
	flash.global_position = pos + Vector3(0, 0.5, 0)
	var tw := flash.create_tween()
	tw.tween_property(flash, "light_energy", 0.0, 0.4)
	tw.tween_callback(flash.queue_free)
	# A blast sets off butane canisters near it.
	for c in tree.get_nodes_in_group(&"butane_prop"):
		if c != source and (c as Node3D).global_position.distance_to(pos) < radius:
			(c as ButaneProp).explode.call_deferred()
	return hit


## The ground a blast has blackened; it fades after a while (WP-240).
static func _scorch(tree: SceneTree, pos: Vector3, size: float) -> void:
	var d := Decal.new()
	d.name = "Scorched"
	d.size = Vector3(size, 1.0, size)
	d.texture_albedo = FireArea.round_patch(FireArea.SCORCH)
	d.modulate.a = 0.85
	d.cull_mask = 1
	tree.current_scene.add_child(d)
	d.global_position = pos
	var tw := d.create_tween()
	tw.tween_interval(FireArea.MARK_STAYS)
	tw.tween_property(d, "modulate:a", 0.0, 6.0)
	tw.tween_callback(d.queue_free)


static func fire(tree: SceneTree, pos: Vector3, radius: float, seconds: float, dps: float, source: Node = null) -> FireArea:
	var f := FireArea.new()
	f.radius = radius
	f.seconds = seconds
	f.dps = dps
	f.source = source
	tree.current_scene.add_child(f)
	f.global_position = pos
	return f


static func firecracker(tree: SceneTree, pos: Vector3, seconds: float, noise_radius: float, source: Node = null) -> FirecrackerString:
	var f := FirecrackerString.new()
	f.seconds = seconds
	f.noise_radius = noise_radius
	f.source = source
	tree.current_scene.add_child(f)
	f.global_position = pos
	return f


static func butane(tree: SceneTree, pos: Vector3, radius: float, damage: float) -> ButaneProp:
	var b := ButaneProp.new()
	b.radius = radius
	b.damage = damage
	tree.current_scene.add_child(b)
	b.global_position = pos
	return b
