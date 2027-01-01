class_name GunFx
extends Node3D
## WP-206: what a shot looks like at the barrel's end: a flame along the barrel and a star across it for two frames, a light (not at Low quality),
## a wisp of smoke that hangs, the case thrown out to the right. One node a shooter, made with the first shot and used again.
## Pictures: Kenney's particle pack (assets/open/effects).

const KIT := "res://assets/open/effects/"
const FLAMES := ["muzzle_01", "muzzle_02", "muzzle_03", "muzzle_04", "muzzle_05"]
const SHOWN := 0.055
## Kind -> [flame's length, its width (m), light, smoke puffs, case ("" none: "brass", "shell"), colour].
const KINDS := {
	&"pistol": [0.26, 0.17, 1.2, 3, "brass", Color(1.0, 0.78, 0.45)],
	&"rifle": [0.42, 0.22, 1.6, 3, "brass", Color(1.0, 0.80, 0.50)],
	&"shotgun": [0.52, 0.34, 2.0, 6, "shell", Color(1.0, 0.72, 0.38)],
	&"cannon": [0.85, 0.50, 2.4, 9, "", Color(1.0, 0.62, 0.25)],      # hair spray in a PVC tube
	&"flare": [0.34, 0.26, 1.4, 7, "", Color(1.0, 0.45, 0.30)],
	&"air": [0.0, 0.0, 0.0, 2, "", Color.WHITE],                      # a nail gun's puff
}

static var _flame_mats : Array[StandardMaterial3D] = []
static var _star : StandardMaterial3D
static var _flame_mesh : ArrayMesh
static var _case_meshes := {}

var kind : StringName = &"pistol"
var shots := 0
var _flame : MeshInstance3D
var _star_mi : MeshInstance3D
var _light : OmniLight3D
var _smoke : CPUParticles3D
var _smoke_cfg := []
var _case : CPUParticles3D
var _left := 0.0


## The effects of [param who]'s gun of [param kind_], made once (a child of the scene: smoke must not follow the gun).
static func of(who: Node, kind_: StringName) -> GunFx:
	var key := &"gun_fx"
	var fx : GunFx = who.get_meta(key) if who.has_meta(key) and is_instance_valid(who.get_meta(key)) else null
	if fx and fx.kind == kind_:
		return fx
	if fx:
		fx.queue_free()
	fx = GunFx.new()
	fx.kind = kind_
	fx.name = "GunFx"
	who.get_tree().current_scene.add_child(fx, true)
	who.set_meta(key, fx)
	who.tree_exiting.connect(func():   # (asks who holds it now: at a load the scene may have taken it away before him)
		if is_instance_valid(who.get_meta(key)):
			who.get_meta(key).queue_free(), CONNECT_ONE_SHOT)
	return fx


func _ready() -> void:
	var k : Array = KINDS[kind]
	set_process(false)
	if k[0] > 0.0:
		_flame = MeshInstance3D.new()
		_flame.mesh = flame_mesh()
		_flame.scale = Vector3(k[1], k[1], k[0])
		_star_mi = MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2.ONE * k[1] * 1.5
		q.material = star_material()
		_star_mi.mesh = q
		_light = OmniLight3D.new()
		_light.light_color = k[5]
		_light.omni_range = 5.0 + k[2]
		_light.shadow_enabled = false
		for n : Node3D in [_flame, _star_mi, _light]:
			n.visible = false
			add_child(n)
		for n : GeometryInstance3D in [_flame, _star_mi]:
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_smoke_cfg = [ImpactFx.FX + "smoke_a.png", Color(0.80, 0.80, 0.80, 0.24), k[3], 0.25, 1.2 + k[0], 1.1, -0.035, 0.05 + k[1] * 0.25, 0.30 + k[1] * 0.9, 12.0, false]
	_smoke = ImpactFx.layer(_smoke_cfg)
	add_child(_smoke)
	if k[4] != "":
		_case = CPUParticles3D.new()
		_case.one_shot = true
		_case.emitting = false
		_case.explosiveness = 1.0
		_case.amount = 1
		_case.lifetime = 0.9
		_case.local_coords = false
		_case.direction = Vector3(1.0, 0.75, 0.15)
		_case.spread = 12.0
		_case.initial_velocity_min = 1.5
		_case.initial_velocity_max = 2.3
		_case.gravity = Vector3(0, -9.8, 0)
		_case.particle_flag_rotate_y = true
		_case.particle_flag_align_y = true
		_case.mesh = case_mesh(k[4])
		_case.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_case)


## A shot: the barrel ends at [param at] and looks along [param dir]; the case leaves at [param port] (where the breech is; null: 0.25 m behind).
func shot(at: Vector3, dir: Vector3, port: Variant = null) -> void:
	shots += 1
	var d := dir.normalized() if dir.length() > 0.001 else Vector3.FORWARD
	global_transform = Transform3D(Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.97 else Vector3.RIGHT), at)
	if _flame:
		_flame.material_override = flame_materials()[randi() % FLAMES.size()]
		_flame.rotation.z = randf() * TAU
		var k : Array = KINDS[kind]
		_flame.scale = Vector3(k[1], k[1], k[0]) * randf_range(0.75, 1.15)
		_star_mi.rotation.z = randf() * TAU
		_flame.visible = true
		_star_mi.visible = true
		_light.light_energy = k[2] * randf_range(0.5, 0.75)
		_light.visible = _lights()
		_left = SHOWN
		set_process(true)
	ImpactFx.lit(_smoke, _smoke_cfg, get_tree())
	_smoke.restart()
	_smoke.emitting = true
	if _case:
		_case.global_position = port if port is Vector3 else at - d * 0.25
		_case.restart()
		_case.emitting = true


func _process(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		for n : Node3D in [_flame, _star_mi, _light]:
			n.visible = false
		set_process(false)


func _lights() -> bool:
	var q := get_node_or_null(^"/root/GraphicsQuality")
	return q == null or q.level != &"low"


## Two crossed sheets a metre long from the origin along -z, a metre wide: the pictures burn upwards, so their foot is at the barrel.
static func flame_mesh() -> ArrayMesh:
	if _flame_mesh:
		return _flame_mesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for a : float in [0.0, PI * 0.5]:
		var side := Vector3(cos(a), sin(a), 0) * 0.5
		var v := [[-side + Vector3(0, 0, 0.12), Vector2(0, 0.95)], [side + Vector3(0, 0, 0.12), Vector2(1, 0.95)], [side + Vector3(0, 0, -1), Vector2(1, 0.02)], [-side + Vector3(0, 0, -1), Vector2(0, 0.02)]]
		for i : int in [0, 1, 2, 0, 2, 3]:
			st.set_normal(Vector3.UP)
			st.set_uv(v[i][1])
			st.add_vertex(v[i][0])
	_flame_mesh = st.commit()
	return _flame_mesh


static func _burning(picture: String, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_texture = load(KIT + picture + ".png")
	m.albedo_color = Color(1.0, 0.70, 0.36) * energy
	m.disable_fog = true
	m.disable_receive_shadows = true
	return m


static func flame_materials() -> Array[StandardMaterial3D]:
	if _flame_mats.is_empty():
		for f : String in FLAMES:
			_flame_mats.append(_burning(f, 3.2))
	return _flame_mats


static func star_material() -> StandardMaterial3D:
	if _star == null:
		_star = _burning("scorch_02", 2.4)
	return _star


static func materials() -> Array[Material]:
	var out : Array[Material] = [star_material()]
	out.append_array(flame_materials())
	return out


static func case_mesh(what: String) -> CylinderMesh:
	if !_case_meshes.has(what):
		var c := CylinderMesh.new()
		c.top_radius = 0.0095 if what == "shell" else 0.0048
		c.bottom_radius = c.top_radius
		c.height = 0.066 if what == "shell" else 0.026
		c.radial_segments = 8
		c.rings = 0
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.55, 0.05, 0.04) if what == "shell" else Color(0.72, 0.50, 0.18)
		m.metallic = 0.0 if what == "shell" else 0.9
		m.roughness = 0.45 if what == "shell" else 0.28
		c.material = m
		_case_meshes[what] = c
	return _case_meshes[what]
