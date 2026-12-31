@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name T101Damper
extends Node3D
## The tuned mass damper between 87F and 92F (V: 660 t steel sphere, 5.5 m diameter, 41 plates, 92 cables,
## suspended from 92F to 87F, up to 1.5 m of travel; E: cable grouping, frame, viscous dampers, lighting).
##
## The sphere is built from its 41 plates; 8 cable groups hang it from the top frame at 92F; 8 hydraulic
## viscous dampers tie its underside to 87F; a bumper ring limits travel. It sways as a pendulum whose
## amplitude follows the wind level (cycled by the 88F wind simulator). Always present (not streamed),
## but hidden and idle unless the player is near the top of the tower.

signal wind_changed(level: String)

const WIND_LEVELS := {"calm": 0.02, "breezy": 0.08, "strong wind": 0.35, "typhoon": 1.2}   # E amplitudes (m)
const PERIOD := 7.0                # E: tuned to the tower's sway period
@export var wind_level := "breezy"

var mass : Node3D
var _cables : Array = []          # [MeshInstance3D, top: Vector3, local_bottom: Vector3]
var _pistons : Array = []         # [MeshInstance3D, anchor: Vector3, local_attach: Vector3]
var _t := 0.0
var _amp := 0.08
var _centre : Vector3
var _display : Label3D
var _active := true


func _ready() -> void:
	add_to_group(&"t101_damper")
	add_to_group("save_object_state")   # KI-014 (D-246): the wind setting is saved
	_centre = Vector3(0, T101Spec.tmd_centre_height(), 0)
	_amp = WIND_LEVELS.get(wind_level, 0.08)
	_build()


func save() -> Dictionary:
	return {"node_path": get_path(), "pos_x": position.x, "pos_y": position.y, "pos_z": position.z,
		"rot_x": rotation.x, "rot_y": rotation.y, "rot_z": rotation.z, "wind_level": wind_level}


func set_state() -> void:
	if !WIND_LEVELS.has(wind_level):
		wind_level = "breezy"
	wind_changed.emit(wind_level)


func next_wind_level() -> void:
	var keys := WIND_LEVELS.keys()
	wind_level = keys[(keys.find(wind_level) + 1) % keys.size()]
	wind_changed.emit(wind_level)


## Current horizontal displacement of the sphere from rest (m).
func displacement() -> Vector3:
	return mass.position if mass else Vector3.ZERO


func _build() -> void:
	var R := T101Spec.TMD_DIAMETER * 0.5
	mass = Node3D.new()
	mass.name = "Mass"
	add_child(mass)
	mass.position = Vector3.ZERO
	var kit := T101Fit.new_kit()
	kit.collide = false
	# The ball: smooth, its 41 plates (V) drawn by its paint, so that their lines hold from any distance (KI-089).
	var gold := ShaderMaterial.new()
	gold.shader = load("res://taipei101/materials/t101_damper_plates.gdshader")
	gold.set_shader_parameter("plate", T101Spec.TMD_DIAMETER / T101Spec.TMD_PLATES)
	var ball := SphereMesh.new()
	ball.radius = R
	ball.height = R * 2.0
	ball.radial_segments = 96
	ball.rings = 48
	ball.material = gold
	var ball_mi := MeshInstance3D.new()
	ball_mi.name = "Ball"
	ball_mi.mesh = ball
	ball_mi.position = _centre
	mass.add_child(ball_mi)
	# Cradle ring round the equator and the bottom bowl.
	for k in 24:
		var a0 := TAU * k / 24.0
		var a1 := TAU * (k + 1) / 24.0
		kit.tube("steel_brushed", _centre + Vector3(cos(a0), 0, sin(a0)) * (R + 0.25), _centre + Vector3(cos(a1), 0, sin(a1)) * (R + 0.25), 0.18, 6)
	for k in 8:
		var a := TAU * k / 8.0 + PI / 8.0
		kit.tube("steel_brushed", _centre + Vector3(cos(a), 0, sin(a)) * (R + 0.25), _centre + Vector3(cos(a) * 1.2, -R - 0.1, sin(a) * 1.2), 0.14, 6)
	kit.build_into(mass, "Sphere", false)
	# Mass collider so nobody walks through it (it's behind the balustrade anyway).
	var body := AnimatableBody3D.new()
	body.sync_to_physics = false
	var sh := SphereShape3D.new()
	sh.radius = R + 0.3
	body.position = _centre
	T101Shapes.attach(body, sh)
	mass.add_child(body)
	# Static parts: top frame at 92F, well lining, bumper ring, anchors.
	var fixed := T101Fit.new_kit()
	var y92 := T101Spec.elevation(T101Spec.TMD_TOP_FLOOR)
	var y87 := T101Spec.elevation(T101Spec.TMD_BOTTOM_FLOOR)
	var w := T101TowerFloor.DAMPER_WELL
	fixed.box("structure", Vector3(0, y92 + 0.2, 0), Vector3(w.size.x + 0.6, 0.4, w.size.y + 0.6))      # steel deck closing the well
	for k in 5:
		var x := -6.0 + k * 3.0
		fixed.box("frame_metal", Vector3(x, y92 - 0.45, 0), Vector3(0.5, 0.9, w.size.y))
		fixed.box("frame_metal", Vector3(0, y92 - 0.45, x), Vector3(w.size.x, 0.9, 0.5))
	# Well lining on the storeys that are not viewing levels (87F, 90F, 92F solid; 91F glazed).
	for f in [87, 90, 91]:
		var y0 := T101Spec.elevation(f)
		var y1 := y0 + T101Spec.storey_height(f) - T101Spec.STOREY_TOP_GAP   # ends inside the slab above (WP-140)
		var key := "glass_clear" if f == 91 else "concrete"
		var c := [Vector2(w.position.x, w.position.y), Vector2(w.end.x, w.position.y), Vector2(w.end.x, w.end.y), Vector2(w.position.x, w.end.y)]
		for i in 4:
			fixed.wall(key, c[i], c[(i + 1) % 4], y0 + (0.0 if f != 87 else 0.0), y1, 0.2 if key == "concrete" else 0.05)
	# Floor of the well at 87F (always present; 87F itself is only streamed in from 88F).
	fixed.box("concrete_dark", Vector3(0, y87 - 0.15, 0), Vector3(w.size.x, 0.3, w.size.y))
	# Bumper ring (limits travel) and the eight damper anchors on 87F.
	var bump_y := _centre.y - R - 0.6
	for k in 32:
		var a0 := TAU * k / 32.0
		var a1 := TAU * (k + 1) / 32.0
		fixed.tube("rubber", Vector3(cos(a0) * 2.4, bump_y, sin(a0) * 2.4), Vector3(cos(a1) * 2.4, bump_y, sin(a1) * 2.4), 0.2, 6)
	for k in 8:
		var a := TAU * k / 8.0
		var anchor := Vector3(cos(a) * 5.6, y87, sin(a) * 5.6)
		fixed.box("structure", anchor + Vector3(0, 0.3, 0), Vector3(0.9, 0.6, 0.9))
		fixed.cylinder("structure", Vector3(cos(a) * 2.4, y87, sin(a) * 2.4), 0.15, 0.15, bump_y - y87, 8)
	fixed.build_into(self, "Frame", true, PhysicsLayers.ENVIRONMENT)
	# Cables: 8 groups (E) of 3 visible strands standing for 92 cables (V), top fixed, bottom on the cradle.
	var cable_mat := T101Materials.get_material("steel_brushed")
	for k in 8:
		var a := TAU * k / 8.0 + PI / 8.0
		for s in 3:
			var da := (s - 1) * 0.05
			var top := Vector3(cos(a + da) * 4.2, y92 - 0.9, sin(a + da) * 4.2)
			var bottom := Vector3(cos(a + da) * (R + 0.25), 0, sin(a + da) * (R + 0.25))
			_cables.append([_strand(cable_mat, 0.05), top, bottom])
	# Viscous dampers: piston from the anchor to the sphere's underside.
	var piston_mat := T101Materials.get_material("chrome")
	for k in 8:
		var a := TAU * k / 8.0
		var anchor := Vector3(cos(a) * 5.6, y87 + 0.6, sin(a) * 5.6)
		var attach := Vector3(cos(a) * 1.9, -R + 0.4, sin(a) * 1.9)
		_pistons.append([_strand(piston_mat, 0.16), anchor, attach])
	# Lighting (KI-089): wide, soft lamps that overlap, from the well's corners above and from under the edge of 89F, level with the eyes of those who look
	# at it. They do not shine back from the paint: narrow and bright they each drew a white stripe down the ball.
	for k in 4:
		var a := TAU * k / 4.0 + PI / 4.0
		_soft_spot(Vector3(cos(a) * 7.0, y92 - 1.5, sin(a) * 7.0), _centre, 22.0, 34.0, 1.5)
		_soft_spot(Vector3(cos(a) * 9.6, T101Spec.elevation(88) + 3.5, sin(a) * 9.6), _centre - Vector3(0, 0.6, 0), 16.0, 38.0, 1.15)
	# Displacement read-out at 88F.
	_display = T101Fit.label(self, "", Vector3(7.56, T101Spec.elevation(88) + 1.4, 6.0), T101Fit.facing(Vector3.RIGHT), 36, Color(0.5, 1.0, 0.6))
	_update(0.0)


func _soft_spot(from: Vector3, to: Vector3, reach: float, wide: float, energy: float) -> void:
	var spot := SpotLight3D.new()
	spot.look_at_from_position(from, to, Vector3.UP)
	spot.spot_range = reach
	spot.spot_angle = wide
	spot.spot_angle_attenuation = 0.6
	spot.spot_attenuation = 0.6
	spot.light_energy = energy
	spot.light_specular = 0.12
	spot.light_color = Color(1.0, 0.86, 0.64)
	spot.add_to_group(T101Fit.LIGHT_GROUP)       # dark with the building's power (WP-232)
	spot.visible = T101Fit.lights_on
	add_child(spot)


func _strand(mat: Material, radius: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = 1.0
	cm.radial_segments = 6
	cm.rings = 1
	cm.material = mat
	mi.mesh = cm
	add_child(mi)
	return mi


static func _orient(mi: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var d := b - a
	var l := d.length()
	if l < 0.001:
		return
	var up := d / l
	var side := up.cross(Vector3.FORWARD if absf(up.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT).normalized()
	var fwd := side.cross(up)
	mi.global_transform = Transform3D(Basis(side, up * l, fwd), (a + b) * 0.5)


func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group(&"Player") as Node3D
	var near := player != null and player.global_position.y > 340.0 and player.global_position.y < 470.0
	if near != _active:
		_active = near
		visible = near
	if !_active:
		return
	_t += delta
	_amp = lerpf(_amp, WIND_LEVELS.get(wind_level, 0.08), clampf(delta * 0.3, 0.0, 1.0))
	_update(_t)


func _update(t: float) -> void:
	var w := TAU / PERIOD
	var d := Vector3(sin(w * t), 0, 0.6 * sin(w * 0.93 * t + 1.1)) * _amp
	# Pendulum: rises slightly as it swings.
	var L := T101Spec.TMD_CABLE_LENGTH
	d.y = L - sqrt(maxf(L * L - d.x * d.x - d.z * d.z, 0.0))
	mass.position = d
	var mc := _centre + d
	for c in _cables:
		_orient(c[0], c[1], mc + c[2])
	for p in _pistons:
		_orient(p[0], p[1], mc + p[2])
	if _display:
		_display.text = "Damper movement: %d cm   Wind: %s" % [roundi(Vector2(d.x, d.z).length() * 100.0), wind_level]
