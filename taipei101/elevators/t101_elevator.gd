class_name T101Elevator
extends Node3D
## One lift: a moving cab in its shaft with doors, a floor panel, an indicator and a call queue.
##
## The cab really travels through the shaft at the bank's speed with a smooth acceleration profile
## (no teleporting). Riders (bodies inside the cab) are carried explicitly each physics tick, which stays
## stable even at observatory speed (16.83 m/s) or when a ride is fast-forwarded with "t101_skip".
## Landing doors on each floor are separate nodes ([T101Landing]) that follow this lift's door state.

## The access rule refused a player call (WP-049).
signal refused(floor_number: int, reason: String)
signal arrived(floor_number: int)
signal departed(floor_number: int, target: int)

enum State { IDLE, OPENING, OPEN, CLOSING, MOVING }

const LIFT_LAYER := 6                ## physics layer of cabs and doors (not used as a moving platform)
const DOOR_TIME := 1.6
const DWELL := 5.0
const SKIP_MULTIPLIER := 14.0

var shaft : Dictionary
var stops : Array
var state := State.IDLE
var current_floor : int
var target_floor : int
var direction := 0                   ## +1 up, -1 down, 0 idle
var door_t := 0.0                    ## 0 closed .. 1 open
var cab_y := 0.0
var speed := 0.0                     ## current speed (m/s)
var fast := false                    ## fast-forward this ride
var queue : Array = []

var cab : AnimatableBody3D
var _leaves : Array[Node3D] = []
var _leaf_closed_x : Array[float] = []
var _rider_area : Area3D
var _door_zone : Area3D
var _indicator : Label3D
var _speed_display : Label3D
var _panel_buttons : Dictionary = {}   # floor -> T101Button
var _timer := 0.0
var _basis : Basis
var _rider_offsets : Dictionary = {}


static func create(parent: Node, shaft_def: Dictionary) -> T101Elevator:
	var e := T101Elevator.new()
	e.name = "Lift_" + shaft_def.id
	e.shaft = shaft_def
	parent.add_child(e)
	return e


func _ready() -> void:
	add_to_group(&"t101_lift")
	process_physics_priority = -100   # move before riders run their own physics
	stops = shaft.stops
	current_floor = stops[0]
	target_floor = current_floor
	cab_y = T101LiftPlan.stop_height(current_floor)
	var n : Vector3 = shaft.door_normal
	_basis = Basis.looking_at(-n, Vector3.UP)    # local +Z = door side
	_build_cab()
	_update_cab_transform()


# ------------------------------------------------------------------------------------------- public API

## A call or destination from the player (landing and cab buttons, WP-049): checked against
## [member T101Elevators.access_gate]; a refusal shows its reason as a hint and does nothing else.
func player_request(f: int) -> bool:
	if T101Elevators.access_gate.is_valid():
		var why : String = T101Elevators.access_gate.call(self, f)
		if why != "":
			var p := get_tree().get_first_node_in_group(&"Player")
			var pic = p.get("player_interaction_component") if p else null
			if pic and pic.has_method("send_hint"):
				pic.send_hint(null, why)
			refused.emit(f, why)
			return false
	return request(f)


## Registers a call / destination. Returns false if the lift doesn't serve [param f].
func request(f: int) -> bool:
	if !stops.has(f):
		return false
	if f == current_floor and state != State.MOVING:
		if state == State.CLOSING or state == State.IDLE:
			state = State.OPENING
		elif state == State.OPEN:
			_timer = maxf(_timer, 2.0)
		return true
	if !queue.has(f):
		queue.append(f)
	if _panel_buttons.has(f):
		(_panel_buttons[f] as T101Button).set_lit(true)
	return true


## KI-014 (D-246): parks the cab at floor [param f], doors shut, nothing queued (a save being restored).
func park_at(f: int) -> void:
	if !stops.has(f):
		return
	current_floor = f
	target_floor = f
	direction = 0
	state = State.IDLE
	door_t = 0.0
	speed = 0.0
	fast = false
	queue.clear()
	_timer = 0.0
	cab_y = T101LiftPlan.stop_height(f)
	_update_cab_transform()
	_update_doors()
	_update_displays()


## The floor to save: where it stands, or where it is going.
func resting_floor() -> int:
	return target_floor if state == State.MOVING else current_floor


func close_doors_now() -> void:
	if state == State.OPEN:
		_timer = minf(_timer, 0.2)
	else:
		StoryKit.hint(get_tree(), "The doors are closed.")


## How far the landing doors of floor [param f] are open (0..1).
func landing_open(f: int) -> float:
	return door_t if f == current_floor and state != State.MOVING else 0.0


func is_moving() -> bool:
	return state == State.MOVING


func cab_height() -> float:
	return cab_y


## Floor the cab is at or passing.
func display_floor() -> int:
	if state != State.MOVING:
		return current_floor
	return T101Spec.floor_at_height(cab_y + 0.5)


func display_text() -> String:
	var arrow := ""
	if state == State.MOVING:
		arrow = "▲ " if direction > 0 else "▼ "
	return arrow + T101Spec.floor_label(display_floor())


## Bodies currently inside the cab.
func riders() -> Array:
	if !_rider_area:
		return []
	return _rider_area.get_overlapping_bodies().filter(_is_passenger)


static func _is_passenger(b: Node) -> bool:
	return b is CharacterBody3D or b is RigidBody3D


func has_rider(body: Node) -> bool:
	return riders().has(body)


## Fast-forwards the current or next ride (the cab still travels the whole shaft).
func skip() -> void:
	fast = true
	if state == State.OPEN:
		_timer = minf(_timer, 0.3)


## Time (s) a full-speed trip of [param distance] metres takes with this lift's speed and acceleration.
func trip_time(distance: float) -> float:
	var v : float = shaft.speed
	var a : float = shaft.accel
	var d_acc := v * v / a
	if distance <= d_acc:
		return 2.0 * sqrt(distance / a)
	return 2.0 * v / a + (distance - d_acc) / v


# ------------------------------------------------------------------------------------------- state machine

func _physics_process(delta: float) -> void:
	match state:
		State.IDLE:
			if !queue.is_empty():
				_start_next()
		State.OPENING:
			door_t = minf(door_t + delta / DOOR_TIME * (4.0 if fast else 1.0), 1.0)
			if door_t >= 1.0:
				state = State.OPEN
				_timer = DWELL if !fast else 1.0
				fast = false
		State.OPEN:
			_timer -= delta
			if _timer <= 0.0:
				state = State.CLOSING
		State.CLOSING:
			if _door_blocked():
				state = State.OPENING
			else:
				door_t = maxf(door_t - delta / DOOR_TIME * (4.0 if fast else 1.0), 0.0)
				if door_t <= 0.0:
					state = State.IDLE
		State.MOVING:
			_move(delta)
	_update_doors()
	_update_displays()


func _start_next() -> void:
	# Collective control: keep going the same way while there are calls ahead, otherwise reverse.
	var ahead := queue.filter(func(f): return (f - current_floor) * direction > 0) if direction != 0 else []
	var pick : int
	if !ahead.is_empty():
		ahead.sort_custom(func(a, b): return absi(a - current_floor) < absi(b - current_floor))
		pick = ahead[0]
	else:
		var sorted := queue.duplicate()
		sorted.sort_custom(func(a, b): return absi(a - current_floor) < absi(b - current_floor))
		pick = sorted[0]
	if pick == current_floor:
		queue.erase(pick)
		state = State.OPENING
		return
	target_floor = pick
	direction = 1 if pick > current_floor else -1
	state = State.MOVING
	speed = 0.0
	_rider_offsets.clear()
	departed.emit(current_floor, target_floor)


func _move(delta: float) -> void:
	var goal := T101LiftPlan.stop_height(target_floor)
	var remaining := goal - cab_y
	var mult := SKIP_MULTIPLIER if fast else 1.0
	var vmax : float = shaft.speed * mult
	var a : float = shaft.accel * mult
	var stop_speed := sqrt(2.0 * a * absf(remaining))
	speed = minf(minf(vmax, speed + a * delta), maxf(stop_speed, 0.05))
	var step := signf(remaining) * minf(speed * delta, absf(remaining))
	_apply_motion(step)
	if absf(goal - cab_y) < 0.0005:
		_apply_motion(goal - cab_y)
		speed = 0.0
		_rider_offsets.clear()
		current_floor = target_floor
		queue.erase(current_floor)
		if _panel_buttons.has(current_floor):
			(_panel_buttons[current_floor] as T101Button).set_lit(false)
		state = State.OPENING
		arrived.emit(current_floor)
		if queue.is_empty():
			direction = 0


## Moves the cab and pins every rider at its height above the cab floor. Pinning (instead of relying on
## collision) matters because the physics server sees the cab's new transform one step late, which at
## observatory speed would let a rider sink through the floor.
func _apply_motion(dy: float) -> void:
	if dy == 0.0:
		return
	cab_y += dy
	_update_cab_transform()
	for body in riders():
		if body is Node3D:
			if !_rider_offsets.has(body):
				_rider_offsets[body] = clampf(body.global_position.y - (cab_y - dy), 0.0, T101LiftPlan.CAB_HEIGHT - 0.5)
			body.global_position.y = cab_y + _rider_offsets[body]
			if body is CharacterBody3D:
				(body as CharacterBody3D).velocity.y = 0.0
			if body is PlayerController:
				(body as PlayerController).carried_frame = Engine.get_physics_frames()


func _update_cab_transform() -> void:
	var c : Vector2 = shaft.centre
	cab.global_transform = Transform3D(_basis, Vector3(c.x, cab_y, c.y))


func _door_blocked() -> bool:
	return _door_zone and !_door_zone.get_overlapping_bodies().filter(_is_passenger).is_empty()


func _update_doors() -> void:
	var ease_t := door_t * door_t * (3.0 - 2.0 * door_t)
	for i in _leaves.size():
		var leaf := _leaves[i]
		var sgn := -1.0 if i == 0 else 1.0
		leaf.position.x = _leaf_closed_x[i] + sgn * ease_t * T101LiftPlan.DOOR_WIDTH * 0.48


func _update_displays() -> void:
	if _indicator:
		_indicator.text = display_text()
	if _speed_display:
		_speed_display.text = "%d m/min\n%s" % [roundi(speed * 60.0), T101Spec.floor_label(display_floor())]


# ------------------------------------------------------------------------------------------- cab build

func _build_cab() -> void:
	cab = AnimatableBody3D.new()
	cab.name = "Cab"
	cab.sync_to_physics = false
	cab.collision_layer = PhysicsLayers.bit(LIFT_LAYER)
	cab.collision_mask = 0
	add_child(cab)
	var style : String = shaft.style
	# A shaft may carry a narrower cab (U1: its hoistway is 2.3 m clear across the door wall; the standard 2.5 m cab
	# ran through both hoistway walls on 89F to 91F and its buttons were inside the wall: WP-195 interaction sweep).
	var W : float = shaft.get("cab_width", T101LiftPlan.CAB_WIDTH)
	var D := T101LiftPlan.CAB_DEPTH
	var H := T101LiftPlan.CAB_HEIGHT
	var dw := T101LiftPlan.DOOR_WIDTH
	var dh := T101LiftPlan.DOOR_HEIGHT
	var t := 0.06
	var kit := MeshKit.new()
	var wall_key : String = {"observatory": "black_metal", "shuttle": "wall_panel_wood", "restaurant": "wall_panel_wood"}.get(style, "steel_brushed")
	var back_key : String = {"observatory": "black_metal", "office": "wall_panel_wood"}.get(style, wall_key)
	T101Materials.apply(kit, ["steel_brushed", "wall_panel_wood", "black_metal", "marble_floor", "granite_dark",
		"ornament_gold", "emissive_warm", "emissive_cool", "ceiling", "frame_metal"])
	var floor_key := "granite_dark" if style == "observatory" else "marble_floor"
	# Floor (with sill plate reaching to the landing) and ceiling.
	kit.box(floor_key, Vector3(0, -0.06, 0.15), Vector3(W + 2 * t, 0.12, D + 2 * t + 0.3))
	kit.box("ceiling" if style != "observatory" else "black_metal", Vector3(0, H + 0.04, 0), Vector3(W + 2 * t, 0.08, D + 2 * t))
	# Side and back walls.
	kit.box(back_key, Vector3(0, H * 0.5, -D * 0.5 - t * 0.5), Vector3(W + 2 * t, H, t))
	kit.box(wall_key, Vector3(-W * 0.5 - t * 0.5, H * 0.5, 0), Vector3(t, H, D))
	kit.box(wall_key, Vector3(W * 0.5 + t * 0.5, H * 0.5, 0), Vector3(t, H, D))
	# Front wall with door opening.
	var side := (W - dw) * 0.5
	kit.box("steel_brushed", Vector3(-(dw * 0.5 + side * 0.5), H * 0.5, D * 0.5 + t * 0.5), Vector3(side, H, t))
	kit.box("steel_brushed", Vector3(dw * 0.5 + side * 0.5, H * 0.5, D * 0.5 + t * 0.5), Vector3(side, H, t))
	kit.box("steel_brushed", Vector3(0, (H + dh) * 0.5, D * 0.5 + t * 0.5), Vector3(dw, H - dh, t))
	# Handrail and trim.
	kit.collide = false
	kit.box("frame_metal", Vector3(0, 0.95, -D * 0.5 + 0.04), Vector3(W - 0.2, 0.05, 0.05))
	kit.box("frame_metal", Vector3(-W * 0.5 + 0.04, 0.95, -0.1), Vector3(0.05, 0.05, D - 0.6))
	if style == "observatory":
		kit.box("ornament_gold", Vector3(0, H - 0.05, -D * 0.5 + 0.01), Vector3(W, 0.04, 0.02))
		kit.box("ornament_gold", Vector3(0, 0.05, -D * 0.5 + 0.01), Vector3(W, 0.04, 0.02))
		# Star-field ceiling (V: observatory cabs have a light show ceiling; E: pattern).
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(shaft.id)
		for i in 60:
			var p := Vector3(rng.randf_range(-W * 0.45, W * 0.45), H - 0.005, rng.randf_range(-D * 0.45, D * 0.45))
			kit.box("emissive_cool", p, Vector3(0.03, 0.01, 0.03))
	else:
		kit.box("emissive_warm", Vector3(0, H - 0.01, 0), Vector3(W * 0.7, 0.02, D * 0.6))
	kit.collide = true
	var mi := kit.build_into(cab, "CabMesh", false)
	var cs := CollisionShape3D.new()
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(kit.collision_faces)
	cs.shape = shape
	cab.add_child(cs)
	kit.mark_surfaces(cab)   # WP-092: footsteps by material
	# Door leaves (two, centre opening).
	for i in 2:
		var leaf := AnimatableBody3D.new()
		leaf.name = "DoorLeaf%d" % i
		leaf.sync_to_physics = false
		leaf.collision_layer = PhysicsLayers.bit(LIFT_LAYER)
		leaf.collision_mask = 0
		var x := (-0.25 if i == 0 else 0.25) * dw
		leaf.position = Vector3(x, dh * 0.5, D * 0.5 + t + 0.03)
		var lm := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(dw * 0.5 + 0.03, dh + 0.03, 0.04)      # over the frame at the side and above: one saw daylight past it (WP-240)
		lm.mesh = bm
		lm.position = Vector3(-0.015 if i == 0 else 0.015, 0.015, 0)
		lm.material_override = T101Materials.get_material("steel_brushed")
		leaf.add_child(lm)
		var lcs := CollisionShape3D.new()
		var lbs := BoxShape3D.new()
		lbs.size = Vector3(dw * 0.5, dh, 0.04)
		lcs.shape = lbs
		leaf.add_child(lcs)
		cab.add_child(leaf)
		_leaves.append(leaf)
		_leaf_closed_x.append(x)
	# Light.
	var light := OmniLight3D.new()
	light.position = Vector3(0, H - 0.3, 0)
	light.omni_range = 3.5
	light.light_energy = 0.9 if style != "observatory" else 0.35
	light.light_color = Color(1.0, 0.92, 0.8) if style != "observatory" else Color(0.7, 0.8, 1.0)
	light.distance_fade_enabled = true
	light.distance_fade_begin = 30.0
	light.distance_fade_length = 10.0
	cab.add_child(light)
	# Rider detection (whole cab volume) and door threshold.
	_rider_area = _area(cab, "Riders", Vector3(0, H * 0.5, 0), Vector3(W, H, D))
	_door_zone = _area(cab, "DoorZone", Vector3(0, 1.0, D * 0.5 + 0.25), Vector3(dw, 1.8, 0.35))
	# Indicator above the door (inside) and floor panel on the right side wall.
	_indicator = _label(cab, Vector3(0, dh + 0.18, D * 0.5 - 0.01), Basis(Vector3.UP, PI), 64, Color(1.0, 0.55, 0.2))
	if style == "observatory":
		_speed_display = _label(cab, Vector3(-W * 0.5 + 0.01, 1.9, -0.2), Basis(Vector3.UP, PI * 0.5), 48, Color(0.75, 0.9, 1.0))
	_build_panel(Vector3(W * 0.5 - 0.005, 0, D * 0.5 - 0.45))


func _area(parent: Node3D, n: String, pos: Vector3, size: Vector3) -> Area3D:
	var a := Area3D.new()
	a.name = n
	a.position = pos
	a.collision_layer = 0
	# The framework player sits on layer 1; passengers are filtered by type in riders().
	a.collision_mask = PhysicsLayers.mask([PhysicsLayers.ENVIRONMENT, PhysicsLayers.PLAYER, PhysicsLayers.AI])
	a.monitorable = false
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	a.add_child(cs)
	parent.add_child(a)
	return a


static func _label(parent: Node3D, pos: Vector3, basis: Basis, font_size: int, color: Color) -> Label3D:
	var l := Label3D.new()
	l.transform = Transform3D(basis, pos)
	l.font_size = font_size
	l.pixel_size = 0.0025
	l.modulate = color
	l.outline_size = 0
	l.double_sided = false
	l.shaded = false
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(l)
	return l


## Floor buttons on the side wall: columns of round-ish buttons with floor labels, plus open/close.
func _build_panel(origin: Vector3) -> void:
	var cols := 1 if stops.size() <= 4 else (3 if stops.size() <= 30 else 4)
	var rows := ceili(float(stops.size()) / cols)
	var pitch := 0.12
	var top_y := clampf(0.95 + rows * pitch, 1.35, 2.2)
	var face_basis := Basis(Vector3.UP, -PI * 0.5)   # button faces -X (into the cab)
	var off := T101Materials.get_material("black_metal")
	var on := T101Materials.get_material("emissive_warm")
	var plate := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(0.02, rows * pitch + 0.4, cols * pitch + 0.12)
	plate.mesh = pm
	plate.material_override = T101Materials.get_material("steel_brushed")
	plate.position = origin + Vector3(0.0, top_y - (rows * pitch + 0.4) * 0.5 + 0.1, -(cols - 1) * pitch * 0.5)
	cab.add_child(plate)
	for i in stops.size():
		var f : int = stops[i]
		var r := i / cols
		var c := i % cols
		# Lowest floor at the bottom, like a real panel.
		var y := top_y - (rows - 1 - r) * pitch
		var pos := origin + Vector3(-0.015, y, -c * pitch)
		var b := T101Button.create(cab, Transform3D(face_basis, pos), Vector3(0.075, 0.075, 0.02), "Go to " + T101Spec.floor_label(f),
			player_request.bind(f), off, on)
		_panel_buttons[f] = b
		var l := _label(b, Vector3(0, 0, 0.012), Basis.IDENTITY, 22, Color(0.95, 0.95, 0.95))
		l.text = T101Spec.floor_label(f)
	var y0 := top_y - rows * pitch - 0.05
	var open_b := T101Button.create(cab, Transform3D(face_basis, origin + Vector3(-0.015, y0, 0)), Vector3(0.075, 0.075, 0.02), "Open doors",
		func(): player_request(current_floor), off, on)
	_label(open_b, Vector3(0, 0, 0.012), Basis.IDENTITY, 22, Color.WHITE).text = "<|>"
	var close_b := T101Button.create(cab, Transform3D(face_basis, origin + Vector3(-0.015, y0, -pitch)), Vector3(0.075, 0.075, 0.02), "Close doors",
		close_doors_now, off, on)
	_label(close_b, Vector3(0, 0, 0.012), Basis.IDENTITY, 22, Color.WHITE).text = ">|<"
