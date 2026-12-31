extends Node
## Autoload "NoiseSystem" (WP-017, D-040): gameplay emits noises, NoiseListeners within range hear them.
## - emit_noise(position, radius, loudness, type, source) → delivered to every enabled listener whose
##   distance <= radius × hearing; a wall between them (one ray, world layer) halves the radius.
## - At most MAX_OCCLUSION_RAYS rays per event (nearest listeners first); farther ones count as open.
## - No per-frame work: everything happens inside emit_noise.
## - Debug overlay (dev_noise_overlay, F11, debug builds): a fading sphere per noise.

signal noise_emitted(event: NoiseEvent)

const MAX_OCCLUSION_RAYS := 8
const OCCLUSION_FACTOR := 0.5
const OCCLUSION_MASK := 1
const OVERLAY_SECONDS := 1.5

var overlay_enabled := false
var events_emitted := 0
var rays_cast := 0


## Emits a noise; returns how many listeners heard it.
func emit_noise(position: Vector3, radius: float, loudness := 0.5, type := NoiseEvent.Type.OTHER, source : Node = null) -> int:
	if radius <= 0.0:
		return 0
	radius *= Weather.noise_factor(get_tree(), type)   # rain masks quiet sounds (WP-131)
	var event := NoiseEvent.new(position, radius, loudness, type, source)
	events_emitted += 1
	noise_emitted.emit(event)
	if overlay_enabled:
		_draw(event)
	var max_hearing := 1.0
	var candidates := []
	for l in EntityRegistry.get_entities(NoiseListener.CATEGORY):
		var nl := l as NoiseListener
		if nl == null or !nl.enabled or !nl.is_inside_tree():
			continue
		var d := nl.global_position.distance_to(position)
		if d <= radius * nl.hearing:
			candidates.append([d, nl])
		max_hearing = maxf(max_hearing, nl.hearing)
	if candidates.is_empty():
		return 0
	candidates.sort_custom(func(a, b): return a[0] < b[0])
	var space : PhysicsDirectSpaceState3D = null
	var tree := get_tree()
	if tree and tree.current_scene is Node3D:
		space = (tree.current_scene as Node3D).get_world_3d().direct_space_state
	var heard := 0
	var rays := 0
	for c in candidates:
		var nl : NoiseListener = c[1]
		var d : float = c[0]
		var occ := false
		if space and rays < MAX_OCCLUSION_RAYS:
			rays += 1
			occ = _blocked(space, position, nl, source)
		var eff := radius * nl.hearing * (OCCLUSION_FACTOR if occ else 1.0)
		if d <= eff:
			heard += 1
			nl.receive(event.for_listener(d, occ, eff))
	rays_cast += rays
	return heard


func _blocked(space: PhysicsDirectSpaceState3D, from: Vector3, nl: NoiseListener, source: Node) -> bool:
	var q := PhysicsRayQueryParameters3D.create(from + Vector3.UP * 0.1, nl.global_position, OCCLUSION_MASK)
	var ex := nl.occlusion_exclude()
	if source is CollisionObject3D:
		ex.append((source as CollisionObject3D).get_rid())
	q.exclude = ex
	return !space.intersect_ray(q).is_empty()


func set_overlay(on: bool) -> void:
	overlay_enabled = on


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("dev_noise_overlay") and OS.is_debug_build():
		overlay_enabled = !overlay_enabled
		var p := get_tree().get_first_node_in_group("Player")
		if p and p.get("player_interaction_component"):
			p.player_interaction_component.send_hint(null, "Noise overlay %s" % ("on" if overlay_enabled else "off"))


func _draw(event: NoiseEvent) -> void:
	var scene := get_tree().current_scene
	if scene == null or !(scene is Node3D):
		return
	var mi := MeshInstance3D.new()
	mi.name = "NoiseOverlay"
	mi.add_to_group(&"noise_overlay")
	var sm := SphereMesh.new()
	sm.radius = event.radius
	sm.height = event.radius * 2.0
	sm.radial_segments = 24
	sm.rings = 12
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(1.0, 0.3 + 0.5 * (1.0 - event.loudness), 0.1, 0.18)
	sm.material = m
	mi.mesh = sm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scene.add_child(mi)
	mi.global_position = event.position
	var tw := mi.create_tween()
	tw.tween_property(m, "albedo_color:a", 0.0, OVERLAY_SECONDS)
	tw.tween_callback(mi.queue_free)
