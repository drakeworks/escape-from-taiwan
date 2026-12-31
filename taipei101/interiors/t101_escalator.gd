class_name T101Escalator
extends Node3D
## A working escalator: moving steps (MultiMesh), glass balustrades with handrails, a walkable incline,
## and a carrier zone that moves passengers along at [member speed]. Built from bottom point, horizontal
## direction, rise and width. 30 degree incline (E: standard), 0.5 m/s (E: standard).

@export var speed := 0.5
@export var going_up := true

var bottom : Vector3            ## floor point at the foot of the incline (centre of the width)
var dir : Vector3               ## horizontal unit vector from bottom to top
var rise := 6.3
var width := 1.0

const ANGLE := deg_to_rad(30.0)
const FLAT := 1.2               ## flat step run at each end
const STEP_DEPTH := 0.4
const STEP_RISE := 0.2

var _mm : MultiMesh
var _run := 0.0
var _path_len := 0.0
var _offset := 0.0
var _carrier : Area3D


static func create(parent: Node3D, bottom_point: Vector3, direction: Vector3, rise_m: float, width_m: float, up: bool) -> T101Escalator:
	var e := T101Escalator.new()
	e.bottom = bottom_point
	e.dir = direction.normalized()
	e.rise = rise_m
	e.width = width_m
	e.going_up = up
	e.name = "Escalator_%s_%d_%d" % ["up" if up else "down", int(bottom_point.x), int(bottom_point.y)]
	parent.add_child(e)
	e._build()
	return e


func _build() -> void:
	_run = rise / tan(ANGLE)
	var side := Vector3.UP.cross(dir).normalized()
	# Right-handed (x = up × back): Basis(side, UP, -dir) mirrored the steps, and a mirrored instance draws inside
	# out (Godot does not flip culling per MultiMesh instance; WP-193 scene audit).
	var basis := Basis(-side, Vector3.UP, -dir).orthonormalized()
	var kit := T101Fit.new_kit()
	var top := bottom + dir * _run + Vector3(0, rise, 0)
	var incline_len := sqrt(_run * _run + rise * rise)
	var mid := (bottom + top) * 0.5
	# Walkable surface (collision only) just under the step noses.
	kit.collide = true
	var ramp_basis := Basis(side.normalized(), Vector3.UP, -dir).rotated(side, -ANGLE)   # -Z (towards +dir) tilts up
	# Truss body (visible underside), balustrades and handrails.
	var truss_c := mid - Vector3(0, 0.55, 0)
	kit.box("steel_brushed", truss_c, Vector3(width + 0.3, 0.6, incline_len + 0.6), ramp_basis)
	kit.collide = false
	for sgn : float in [-1.0, 1.0]:
		var off := side * (sgn * (width * 0.5 + 0.08))
		kit.box("glass_clear", mid + off + Vector3(0, 0.54, 0), Vector3(0.03, 0.88, incline_len), ramp_basis)
		kit.box("glass_clear", bottom + off + Vector3(0, 0.54, 0) - dir * FLAT * 0.5, Vector3(0.03, 0.88, FLAT), basis)
		kit.box("glass_clear", top + off + Vector3(0, 0.54, 0) + dir * FLAT * 0.5, Vector3(0.03, 0.88, FLAT), basis)
		kit.box("rubber", mid + off + Vector3(0, 1.02, 0), Vector3(0.09, 0.05, incline_len), ramp_basis)
		kit.box("rubber", bottom + off + Vector3(0, 1.02, 0) - dir * FLAT * 0.5, Vector3(0.09, 0.05, FLAT), basis)
		kit.box("rubber", top + off + Vector3(0, 1.02, 0) + dir * FLAT * 0.5, Vector3(0.09, 0.05, FLAT), basis)
		kit.box("steel_brushed", mid + off + Vector3(0, 0.05, 0), Vector3(0.12, 0.25, incline_len), ramp_basis)
	# Comb plates.
	kit.box("yellow_paint", bottom - dir * FLAT + Vector3(0, 0.01, 0), Vector3(width, 0.02, 0.15), basis)
	kit.box("yellow_paint", top + dir * FLAT + Vector3(0, 0.01, 0), Vector3(width, 0.02, 0.15), basis)
	kit.build_into(self, "Body", false)
	# Collision: incline slab + end plates (separate so the stepped mesh stays visual only).
	var body := StaticBody3D.new()
	body.name = "Walk"
	add_child(body)
	_add_box(body, Transform3D(ramp_basis, mid - ramp_basis.y * 0.06), Vector3(width, 0.1, incline_len))
	_add_box(body, Transform3D(basis, bottom - dir * FLAT * 0.5 - Vector3(0, 0.05, 0)), Vector3(width, 0.1, FLAT))
	_add_box(body, Transform3D(basis, top + dir * FLAT * 0.5 - Vector3(0, 0.05, 0)), Vector3(width, 0.1, FLAT))
	# Side walls so players don't step off mid-way.
	for sgn : float in [-1.0, 1.0]:
		_add_box(body, Transform3D(ramp_basis, mid + side * (sgn * (width * 0.5 + 0.08)) + Vector3(0, 0.6, 0)), Vector3(0.06, 1.1, incline_len))
	# Moving steps.
	_path_len = FLAT * 2.0 + incline_len
	var count := int(_path_len / STEP_DEPTH) + 1
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	var step := BoxMesh.new()
	step.size = Vector3(width - 0.04, 0.05, STEP_DEPTH - 0.03)
	step.material = T101Materials.get_material("black_metal")
	_mm.mesh = step
	_mm.instance_count = count
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "Steps"
	mmi.multimesh = _mm
	mmi.custom_aabb = AABB(bottom - Vector3(20, 2, 20), Vector3(40, rise + 4, 40))
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = 90.0
	add_child(mmi)
	_update_steps()
	# Passenger carrier.
	_carrier = Area3D.new()
	_carrier.name = "Carrier"
	_carrier.collision_layer = 0
	_carrier.collision_mask = PhysicsLayers.mask([PhysicsLayers.ENVIRONMENT, PhysicsLayers.PLAYER, PhysicsLayers.AI])
	_carrier.monitorable = false
	# Three boxes: lower flat, incline, upper flat (the steps carry you on the flats too).
	for part in [[Transform3D(ramp_basis, mid + ramp_basis.y * 0.7), Vector3(width, 1.4, incline_len)],
			[Transform3D(basis, bottom - dir * FLAT * 0.5 + Vector3(0, 0.7, 0)), Vector3(width, 1.4, FLAT)],
			[Transform3D(basis, top + dir * FLAT * 0.5 + Vector3(0, 0.7, 0)), Vector3(width, 1.4, FLAT)]]:
		T101Shapes.box(_carrier, part[1], part[0])
	add_child(_carrier)


static func _add_box(body: StaticBody3D, xf: Transform3D, size: Vector3) -> void:
	T101Shapes.box(body, size, xf)


## Point on the step path at distance [param s] from the start of the lower flat.
func _path_point(s: float) -> Vector3:
	var incline_len := sqrt(_run * _run + rise * rise)
	if s < FLAT:
		return bottom - dir * (FLAT - s)
	s -= FLAT
	if s < incline_len:
		var t := s / incline_len
		return bottom + dir * (_run * t) + Vector3(0, rise * t, 0)
	s -= incline_len
	return bottom + dir * (_run + s) + Vector3(0, rise, 0)


func _update_steps() -> void:
	var side := Vector3.UP.cross(dir).normalized()
	# Right-handed (x = up × back): Basis(side, UP, -dir) mirrored the steps, and a mirrored instance draws inside
	# out (Godot does not flip culling per MultiMesh instance; WP-193 scene audit).
	var basis := Basis(-side, Vector3.UP, -dir).orthonormalized()
	for i in _mm.instance_count:
		var s := fposmod(i * STEP_DEPTH + _offset, _path_len)
		var p := _path_point(s)
		_mm.set_instance_transform(i, Transform3D(basis, p - Vector3(0, 0.03, 0)))


func _process(delta: float) -> void:
	_offset = fposmod(_offset + (speed if going_up else -speed) * delta, STEP_DEPTH * _mm.instance_count)
	_update_steps()


func _physics_process(delta: float) -> void:
	var sgn := 1.0 if going_up else -1.0
	for b in _carrier.get_overlapping_bodies():
		if b is CharacterBody3D:
			var body := b as CharacterBody3D
			var along := (body.global_position - bottom).dot(dir)
			var on_incline := along > 0.05 and along < _run - 0.05
			var v := (dir * cos(ANGLE) + Vector3.UP * sin(ANGLE)) if on_incline else dir
			body.global_position += v * speed * sgn * delta
