class_name DrivableCar
extends VehicleBody3D
## A car the player can drive (WP-057, D-083). Built in code: box colliders, the project's own sedan (VehicleModels) as
## its body and wheels (WP-135; boxes if the model is missing), four wheels (front steering, rear drive). Interacting gets in; while driving the player sits at the driver's seat in first
## person (head look stays free; the body turns with the car) and the movement actions drive it:
## forward = throttle, back = brake then reverse, left / right = steer, jump = handbrake, interact = get
## out at the first free exit point (driver side, passenger side, behind). The running engine makes noise
## (NoiseSystem) that infected investigate. Saved in place (position, rotation).
## WP-079 stage 1 (D-135): [member body_kind] &"delivery" is a box truck (the small delivery lorry: taller,
## longer, its own seat and exits); set it before the car enters the tree. [method lock] keeps a car from being
## driven (a story's broken-down truck): interacting runs the given action with the given prompt instead.
## WP-065 stage 2 (D-159): vehicles cross regions (the Vehicles autoload): [member vehicle_id] names it across
## regions, [member stand_in] marks a region's "car Zhen came in" that an arriving vehicle replaces, and
## [method stow] / [method unstow] take one out of (and back into) the region it has left.
## WP-058 stage 1 (D-160): fuel. Each body has a tank and a fuel (the sedan petrol, the truck diesel); driving
## burns it by distance and a journey between regions by its hours (Travel); an empty tank stops the engine.
## Refuel from a can carried (E: "Refuel", a fuel can or a diesel can) or at a pump (FuelPump). The dash shows
## the gauge; saved with the car.
## WP-058 stage 2 (D-161): damage. [member engine] (0-100 %) and four tyres. Crashes (a hard contact with anything
## but a person) and weapons (VehicleHit) damage the engine; hard crashes and bullets can flatten a tyre. A weak
## engine pulls less (below 50 %), smokes (below 40 %) and is dead at 0; a flat tyre grips less and caps the speed.
## Repairs (E): a tyre repair kit fixes a flat; car parts and a toolbox put the engine right.

signal entered(player: Node)
signal exited(player: Node)
## A damaging contact (WP-092): the speed lost, m/s.
signal crashed(strength: float)
## WP-061 (D-184): an infected run into at speed (m/s towards it), and the horn.
signal rammed(target: Node, speed: float)
signal honked

const ENGINE_FORCE := 2600.0
const REVERSE_FORCE := 1300.0
const BRAKE_FORCE := 60.0
const HANDBRAKE_FORCE := 140.0
const MAX_STEER := 0.55
const STEER_SPEED := 2.2
const NOISE_EVERY := 0.5
const NOISE_IDLE := 12.0
const NOISE_DRIVING := 28.0
## Driver's eye point and exit points (car space; +Z is forward, as Godot's VehicleBody3D drives along
## +Z: the driver sits on the left, +X). The eye sits above the bonnet (0.46) and under the roof (0.95) (WP-202: at 1.0 it
## looked out over the roof).
const SEAT := Vector3(0.36, 0.67, -0.12)
const EXITS := [Vector3(1.75, 0.1, -0.1), Vector3(-1.75, 0.1, -0.1), Vector3(0.0, 0.1, -3.3)]
## The body layouts: the model (VehicleModels, WP-202), its paint, wheel and size; the colliders [size, position]; the wheels' x and z; the
## driver's eye point; the exit points; the dashboard [size, position]; the mass; the suspension (stiffness and
## its force limit: the truck's are stiffer, so it rides at the same height as the sedan).
const BODIES := {
	&"sedan": {"model": "sedan_drive", "paint": Color(0.55, 0.06, 0.055), "wheel": "wheel_alloy", "size": Vector3(1.85, 1.5, 4.4),
		"boxes": [[Vector3(1.8, 0.7, 4.3), Vector3(0, 0.25, 0)], [Vector3(1.6, 0.8, 2.2), Vector3(0, 1.0, -0.3)]],
		"wheel_x": 0.85, "wheel_z": 1.35, "seat": SEAT, "exits": EXITS,
		"dash": [Vector3(1.42, 0.2, 0.5), Vector3(0, 0.33, 0.78)], "wheel_in": 0.075, "mass": 1250.0, "stiffness": 40.0, "max_force": 12000.0,
		"tank": 40.0, "fuel": &"petrol", "per_km": 1.0, "per_hour": 6.0},
	&"delivery": {"model": "delivery", "paint": Color(0.78, 0.79, 0.78), "wheel": "wheel_steel", "size": Vector3(2.0, 2.45, 5.0),
		"boxes": [[Vector3(1.95, 0.8, 4.9), Vector3(0, 0.3, 0)], [Vector3(1.95, 1.6, 3.2), Vector3(0, 1.5, -0.85)], [Vector3(1.9, 0.9, 1.4), Vector3(0, 1.15, 1.55)]],
		"wheel_x": 0.88, "wheel_z": 1.7, "seat": Vector3(0.38, 0.94, 1.22), "exits": [Vector3(1.85, 0.1, 1.1), Vector3(-1.85, 0.1, 1.1), Vector3(0.0, 0.1, -3.4)],
		"dash": [Vector3(1.4, 0.24, 0.34), Vector3(0, 0.5, 1.93)], "wheel_in": 0.19, "mass": 2600.0, "stiffness": 100.0, "max_force": 30000.0,
		"tank": 70.0, "fuel": &"diesel", "per_km": 1.6, "per_hour": 8.0},
	# WP-213: the garbage truck of Lane A (TruckRun). Its model's middle lies behind the wheels' own ("model_z").
	&"garbage": {"model": "garbage_drive", "paint": Color(0.95, 0.74, 0.08), "wheel": "wheel_steel", "wheel_scale": 1.29, "size": Vector3(2.35, 2.9, 7.5), "model_z": -0.775,
		"boxes": [[Vector3(2.2, 0.8, 7.1), Vector3(0, 0.30, -0.78)], [Vector3(2.3, 2.3, 5.2), Vector3(0, 1.42, -1.74)], [Vector3(2.2, 1.7, 1.95), Vector3(0, 1.15, 1.93)]],
		"wheel_x": 0.98, "wheel_z": 2.125, "wheel_r": 0.44, "seat": Vector3(0.52, 1.36, 2.02), "exits": [Vector3(2.0, 0.1, 1.9), Vector3(-2.0, 0.1, 1.9), Vector3(0.0, 0.1, -5.2)],
		"dash": [Vector3(1.9, 0.24, 0.34), Vector3(0, 0.92, 2.68)], "wheel_in": 0.0, "mass": 3600.0, "stiffness": 90.0, "max_force": 40000.0,
		"frail": 0.15, "tank": 60.0, "fuel": &"petrol", "per_km": 2.0, "per_hour": 9.0, "power": 1.5, "brake": 1.6, "steer": 0.5},
	# WP-060 (D-195): a Taiwanese 125 cc scooter. Two wheels to look at; four narrow-set physics wheels and a
	# balance assist keep it upright; the body leans into turns. Light and quick, quiet, a small tank, the storage
	# under the seat; the rider is in the open (an infected that reaches a slow scooter drags him off).
	&"scooter": {"model": "", "size": Vector3(0.7, 1.25, 1.85), "two_wheels": true,
		"boxes": [[Vector3(0.5, 0.55, 1.7), Vector3(0, 0.05, 0)], [Vector3(0.42, 0.3, 0.75), Vector3(0, 0.45, -0.3)]],
		"wheel_x": 0.24, "wheel_z": 0.59, "wheel_r": 0.24, "seat": Vector3(0, 1.13, -0.18),
		"exits": [Vector3(0.95, 0.1, -0.1), Vector3(-0.95, 0.1, -0.1), Vector3(0.0, 0.1, -1.7)],
		"dash": [], "mass": 140.0, "stiffness": 90.0, "max_force": 8000.0,
		"tank": 5.0, "fuel": &"petrol", "per_km": 0.25, "per_hour": 1.0,
		"power": 0.115, "steer": 0.42, "noise": [7.0, 18.0], "ram": 0.4, "ram_slow": 0.55},
}
const LEAN_MAX := 0.38        # the scooter's body leans this far (rad) at full steer and speed
const BALANCE_P := 260.0       # the balance assist: roll held level (a spring and damper on the roll, per inertia)
const BALANCE_D := 30.0
const DRAG_RANGE := 1.5       # an infected this close to a scooter going slower than DRAG_SPEED pulls the rider off
const DRAG_SPEED := 12.0

var driver : CharacterBody3D
var _cockpit : Node3D = null
var _steering_wheel : Node3D = null
var engine_on := false
var throttle_input := 0.0
var steer_input := 0.0
var handbrake := false
var interaction_text := "Drive"
var interaction_nodes : Array[Node] = []
var _noise_t := 0.0
var _last_yaw := 0.0
var _driver_layer := 0
var _driver_mask := 0
var _eye_up := 0.75           # the driver's camera height above its body origin, measured on entering
## Tests drive by setting the inputs directly instead of the actions.
var use_input_actions := true
## The body (BODIES); set before the car enters the tree.
var body_kind := &"sedan"
var seat := SEAT
var exits : Array = EXITS
## Its id across regions (Vehicles); empty: "<region>/<node name>".
var vehicle_id := &""
## A region's stand-in for the vehicle Zhen arrived in (Keelung, Tamsui): replaced by one that arrives.
var stand_in := false
## Gone to another region (stow()): hidden, no collision, not interactable.
var stowed := false
## Engine condition, 0-100 % (WP-058 stage 2); a region may set it when it builds the car.
var engine := 100.0
## Flat tyres, by wheel (front left, front right, rear left, rear right).
var flats : Array = [false, false, false, false]
## Impact that starts to hurt (m/s of speed lost in one contact), engine % per m/s above it, and the impact
## that can flatten a tyre.
const CRASH_FROM := 6.0
const CRASH_PER := 4.0
const CRASH_TYRE := 12.0
## The speed cap with a flat tyre (km/h) and the grip of a flat.
const FLAT_CAP := 35.0
const FLAT_GRIP := 0.45
## Repairs: engine % from one set of car parts; hours they take.
const PARTS_FIX := 50.0
const ENGINE_HOURS := 0.75
const TYRE_HOURS := 0.25
var wheels : Array[VehicleWheel3D] = []
var smoke : CPUParticles3D
var last_crash := 0.0   # the speed lost in the last damaging contact (m/s), for tests
var rng := RandomNumberGenerator.new()
var audio : VehicleAudio   # WP-092 stage 4
## WP-059 (D-185): the boot, player storage at the back (a LootContainer that opens without a search).
var boot : LootContainer
const BOOT_SLOTS := {&"sedan": 12, &"delivery": 20, &"scooter": 4, &"garbage": 0}
## WP-213: no faster than this (km/h; 0: as fast as it goes).
var top_speed := 0.0
var lean_pivot : Node3D        # WP-060: the scooter's body, leaned into turns
var lean := 0.0
var _drag_t := 0.0
## WP-061 (D-184): ramming infected and the horn.
const RAM_FROM := 2.5        # m/s towards an infected before it is hurt
const RAM_PER := 14.0        # damage per m/s above that (a walker dies at about 40 km/h)
const RAM_FLING := 0.7       # the body is thrown at this share of the car's speed, and up
const RAM_LIFT := 2.5
const RAM_SLOW := 0.9        # the car keeps this share of its speed per body hit
const RAM_GAP := 1.5         # s before the same body can be hit again (it is thrown ahead of the car)
const HORN_RADIUS := 45.0
const HORN_GAP := 0.8
var rams := 0
var _ram_at := {}            # body id -> time last hit
var _horn_at := -10.0
## Litres in the tank (WP-058); a region sets it when it builds the car, a save restores it.
var fuel := 20.0
## The cans that refuel each fuel, and the litres in one.
const CANS := {&"petrol": [&"fuel_can", 5.0], &"diesel": [&"diesel_can", 20.0]}
## The second interaction (E): "Refuel (...)" while Zhen carries a can of this fuel and the tank has room.
var alt_text := ""
var gauge : Label3D
var _empty_said := false
var _alt_t := 0.0
## Locked (lock()): the prompt shown and the action run instead of getting in.
var locked_text := ""
var locked_action := Callable()

signal object_state_updated(interaction_text: String)


func _ready() -> void:
	var lay : Dictionary = BODIES.get(body_kind, BODIES[&"sedan"])
	seat = lay["seat"]
	exits = lay["exits"]
	mass = lay["mass"]
	collision_layer = 1
	collision_mask = 1 | 2 | 4 | 8
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0, -0.4 if is_two_wheeler() else -0.15, 0)
	add_to_group("interactable")
	add_to_group("save_object_state")
	add_to_group(&"drivable_cars")   # WorldEdge (WP-196)
	_build()
	contact_monitor = true
	max_contacts_reported = 6
	var vh := VehicleHit.new()
	vh.name = "Damageable"
	add_child(vh)
	var alt := AltInteraction.new()
	alt.name = "Refuel"
	add_child(alt)
	audio = VehicleAudio.new()
	audio.name = "VehicleAudio"
	add_child(audio)
	_add_boot()
	for c in get_children():
		if c is InteractionComponent:
			interaction_nodes.append(c)
	_sync_text()


func _build() -> void:
	var lay : Dictionary = BODIES.get(body_kind, BODIES[&"sedan"])
	var boxes : Array = lay["boxes"]
	for b in boxes:
		var c := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = b[0]
		c.shape = sh
		c.position = b[1]
		add_child(c)
	# The box placeholders (no model) follow the first two colliders.
	var body_size : Vector3 = boxes[0][0]
	var body_pos : Vector3 = boxes[0][1]
	var cabin_size : Vector3 = boxes[1][0]
	var cabin_pos : Vector3 = boxes[1][1]
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.75, 0.12, 0.1)
	paint.metallic = 0.5
	paint.roughness = 0.4
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.55, 0.7, 0.85, 0.3)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var modelled := String(lay["model"]) != "" and VehicleModels.exists()
	if lay.get("two_wheels", false):
		_build_scooter(lay)
	if modelled:
		# The project's own model (WP-202), built without wheels (the physics wheels carry them); the ground is 0.52 m below the body origin (wheel radius + suspension rest length).
		var shell := MeshInstance3D.new()
		shell.name = "Body"
		shell.mesh = VehicleModels.driven_mesh(String(lay["model"]), lay["paint"])
		shell.position = Vector3(0, -(float(lay.get("wheel_r", 0.34)) + 0.18), float(lay.get("model_z", 0.0)))
		add_child(shell)
	for part in ([] if modelled or lay.get("two_wheels", false) else [[body_size, body_pos, paint], [cabin_size, cabin_pos, glass]]):
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = part[0]
		bm.material = part[2]
		mi.mesh = bm
		mi.position = part[1]
		add_child(mi)
	# The dashboard and the steering wheel (WP-204: modelled; the wheel turns with the road wheels). The dashboard is for the seat: over a model's
	# shell it stood out through the windscreen and over the bonnet (WP-193 turntable), so it shows only while someone drives.
	var dash : Array = lay["dash"]
	if !lay.get("two_wheels", false):
		_cockpit = StreetKit.single("dash_car", Color.WHITE, -0.35)
		_cockpit.name = "Dashboard"
		_cockpit.transform = Transform3D(Basis(Vector3.UP, PI), (dash[1] as Vector3) + Vector3(0, (dash[0] as Vector3).y * 0.5 - 0.345, 0))
		_cockpit.visible = false
		(_cockpit as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # so near the eye its own shadow is a pattern of dots
		add_child(_cockpit)
		var column := Node3D.new()
		column.name = "SteeringColumn"
		column.transform = Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.42), Vector3(seat.x, (dash[1] as Vector3).y + 0.04, (dash[1] as Vector3).z - 0.36))
		add_child(column)
		_steering_wheel = StreetKit.single("wheel_car", Color.WHITE, -0.35)
		(_steering_wheel as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		column.add_child(_steering_wheel)
	# Smoke from under the bonnet when the engine is bad (WP-058 stage 2).
	smoke = CPUParticles3D.new()
	smoke.name = "Smoke"
	smoke.emitting = false
	smoke.amount = 24
	smoke.lifetime = 2.2
	smoke.direction = Vector3.UP
	smoke.spread = 25.0
	smoke.initial_velocity_min = 0.6
	smoke.initial_velocity_max = 1.4
	smoke.gravity = Vector3(0, 0.4, 0)
	smoke.scale_amount_min = 0.7      # (WP-240: soft puffs that grow and thin out, as over a fire; they were grey balls)
	smoke.scale_amount_max = 1.5
	smoke.angle_max = 360.0
	var grow := Curve.new()
	grow.add_point(Vector2(0.0, 0.35))
	grow.add_point(Vector2(1.0, 1.0))
	smoke.scale_amount_curve = grow
	var thin := Gradient.new()
	thin.offsets = PackedFloat32Array([0.0, 0.15, 1.0])
	thin.colors = PackedColorArray([Color(0.3, 0.3, 0.3, 0.0), Color(0.34, 0.34, 0.34, 0.5), Color(0.5, 0.5, 0.5, 0.0)])
	smoke.color_ramp = thin
	var puff := QuadMesh.new()
	puff.size = Vector2(1.0, 1.0)
	var soft := FireArea.puff_material()
	soft.billboard_keep_scale = true      # without it a puff that has not risen yet is drawn full size: a black ball on the bonnet
	puff.material = soft
	smoke.mesh = puff
	smoke.position = Vector3(0, 0.9, (lay["size"] as Vector3).z * 0.38)
	add_child(smoke)
	# The fuel gauge on the dash, read from the seat (WP-058).
	gauge = Label3D.new()
	gauge.name = "FuelGauge"
	gauge.font_size = 36
	gauge.pixel_size = 0.0006
	gauge.outline_size = 0
	gauge.shaded = false
	gauge.modulate = Color(1.0, 0.72, 0.25)
	if lay.get("two_wheels", false):   # on the telephone in its holder over the handlebar
		var phone := StreetKit.single("phone_mount", Color.WHITE, -0.3)
		phone.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(-0.02, 1.14, 0.27))
		lean_pivot.add_child(phone)
		gauge.pixel_size = 0.0004
		gauge.transform = phone.transform * Transform3D(Basis(Vector3.RIGHT, -0.436), Vector3(0, 0.1632, 0.001))
		lean_pivot.add_child(gauge)
	else:   # on the dashboard's screen
		gauge.transform = _cockpit.transform * Transform3D(Basis(Vector3.RIGHT, -0.21), Vector3(0, 0.3914, 0.1665))
		add_child(gauge)
	gauge.visible = false
	var tyre := StandardMaterial3D.new()
	tyre.albedo_color = Color(0.08, 0.08, 0.08)
	var wx : float = lay["wheel_x"]
	var wz : float = lay["wheel_z"]
	for w in [[Vector3(-wx, 0.0, wz), true], [Vector3(wx, 0.0, wz), true], [Vector3(-wx, 0.0, -wz), false], [Vector3(wx, 0.0, -wz), false]]:
		var wheel := VehicleWheel3D.new()
		wheels.append(wheel)
		wheel.position = w[0]
		wheel.use_as_steering = w[1]
		wheel.use_as_traction = !w[1]
		wheel.wheel_radius = float(lay.get("wheel_r", 0.34))
		wheel.wheel_rest_length = 0.18
		wheel.suspension_travel = 0.2
		wheel.suspension_stiffness = lay["stiffness"]
		wheel.damping_compression = 1.9
		wheel.damping_relaxation = 2.2
		wheel.wheel_friction_slip = 2.6
		wheel.suspension_max_force = lay["max_force"]
		var mi := MeshInstance3D.new()
		if lay.get("two_wheels", false):
			# Two wheels to see, on the centre line: the left physics wheels carry them; the right ones none.
			if (w[0] as Vector3).x < 0.0:   # the model's own (WP-204)
				mi.mesh = TaipeiOutbreakDressing._scooter(Color.WHITE, "scooter_wheel")
				mi.position.x = wx
		elif modelled:
			mi.mesh = VehicleModels.mesh(String(lay["wheel"]))
			mi.scale = Vector3.ONE * float(lay.get("wheel_scale", 1.0))
			mi.position.x = -signf((w[0] as Vector3).x) * float(lay.get("wheel_in", 0.0))   # under the arch; the physics wheel stands wider
		else:
			var cm := CylinderMesh.new()
			cm.top_radius = 0.34
			cm.bottom_radius = 0.34
			cm.height = 0.22
			cm.material = tyre
			mi.mesh = cm
			mi.rotation.z = PI * 0.5
		wheel.add_child(mi)
		add_child(wheel)
	add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())


func is_driving() -> bool:
	return driver != null


func speed_kmh() -> float:
	return linear_velocity.length() * 3.6


## Locks the car: [param text] is the prompt, [param action] (taking the interaction component) runs instead
## of getting in.
func lock(text: String, action: Callable) -> void:
	locked_text = text
	locked_action = action
	_sync_text()


func unlock() -> void:
	locked_text = ""
	locked_action = Callable()
	_sync_text()


func interact(pic) -> void:
	if locked_text != "":
		if locked_action.is_valid():
			locked_action.call(pic)
		return
	if driver == null:
		enter(pic.get_parent() if pic else get_tree().get_first_node_in_group(&"Player"))


## False until the key that opened the door is let go: the press that gets in is still "just pressed" in the physics
## tick that follows, and got straight out again (WP-197).
var _key_let_go := false


func enter(p: Node) -> bool:
	if driver != null or !(p is CharacterBody3D):
		return false
	_key_let_go = false
	driver = p as CharacterBody3D
	_driver_layer = driver.collision_layer
	_driver_mask = driver.collision_mask
	driver.collision_layer = 0
	driver.collision_mask = 0
	driver.velocity = Vector3.ZERO
	var cam := driver.get_node_or_null("Neck/Head/Eyes/Camera") as Node3D
	if cam:
		_eye_up = cam.global_position.y - driver.global_position.y
	driver.set_physics_process(false)
	driver.set_meta(&"in_vehicle", self)   # weapons and powers are off while driving
	var wieldables := driver.get_node_or_null("Neck/Head/Wieldables") as Node3D
	if wieldables:
		wieldables.visible = false   # nothing held in front of the windscreen
	_last_yaw = global_rotation.y
	driver.global_rotation.y = global_rotation.y + PI   # the player looks along its -Z, the car drives along +Z
	engine_on = fuel > 0.0 and engine > 0.0
	_place_driver()
	_sync_text()
	gauge.visible = true
	_show_gauge()
	if engine <= 0.0:
		_hint("The engine will not turn over. It needs car parts and a toolbox.")
	else:
		_hint(("Fuel: %s." % gauge_text() if fuel > 0.0 else "The tank is empty. Find fuel for it.")
			+ (" Engine %d %%." % roundi(engine) if engine < 99.5 else "") + (" A tyre is flat." if has_flat() else ""))
	if _cockpit:
		_cockpit.visible = true
	entered.emit(driver)
	return true


## Gets out at the first free exit point. Returns false (and stays in) if none is free.
func exit() -> bool:
	if driver == null:
		return false
	var spot := free_exit()
	if spot == Vector3.INF:
		var pic = driver.get("player_interaction_component")
		if pic and pic.has_method("send_hint"):
			pic.send_hint(null, "No room to get out here.")
		return false
	let_out(spot)
	return true


## The driver is out, and at [param spot], whatever stands round the car (WP-241: who died at the wheel and woke at home was still sitting in it).
func let_out(spot: Vector3) -> void:
	var p := driver
	if p == null:
		return
	if _cockpit:
		_cockpit.visible = false
	driver = null
	engine_on = false
	throttle_input = 0.0
	steer_input = 0.0
	engine_force = 0.0
	brake = HANDBRAKE_FORCE
	p.global_position = spot
	# The player's body is kinematic: the server moves it from the seat to the spot at the next physics step. With
	# its collision back first, that move sweeps through the car and throws it into the air (found at 0147,
	# WP-058). Its collision comes back after the step.
	_restore_driver(p, _driver_layer, _driver_mask)
	p.remove_meta(&"in_vehicle")
	gauge.visible = false
	var wieldables := p.get_node_or_null("Neck/Head/Wieldables") as Node3D
	if wieldables:
		wieldables.visible = true
	_sync_text()
	exited.emit(p)


func _restore_driver(p: CharacterBody3D, layer: int, mask: int) -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	if !is_instance_valid(p) or p.has_meta(&"in_vehicle"):
		return   # gone, or in a car again
	p.collision_layer = layer
	p.collision_mask = mask
	p.set_physics_process(true)


## The first exit point with room for a standing person and ground under it (INF if none).
func free_exit() -> Vector3:
	var space := get_world_3d().direct_space_state
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.7
	for e in exits:
		var at := global_transform * (e as Vector3)
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = capsule
		q.transform = Transform3D(Basis(), at + Vector3(0, 1.0, 0))
		q.collision_mask = 1 | 8
		q.exclude = [get_rid()]
		if !space.intersect_shape(q, 1).is_empty():
			continue
		var down := PhysicsRayQueryParameters3D.create(at + Vector3(0, 1.0, 0), at + Vector3(0, -2.0, 0), 1, [get_rid()])
		var hit := space.intersect_ray(down)
		if hit.is_empty():
			continue
		return (hit.position as Vector3) + Vector3(0, 0.95, 0)
	return Vector3.INF


func _place_driver() -> void:
	driver.global_position = global_transform * seat - global_transform.basis.y * _eye_up   # the camera at the seat's eye point
	# The body turns with the car; mouse look keeps working on top of it.
	var yaw := global_rotation.y
	driver.rotation.y += wrapf(yaw - _last_yaw, -PI, PI)
	_last_yaw = yaw


## The steering wheel follows the road wheels (about four turns of it to one of theirs).
func _turn_wheel() -> void:
	if _steering_wheel and !is_equal_approx(_steering_wheel.rotation.z, steering * 4.0):
		_steering_wheel.rotation.z = steering * 4.0


func _physics_process(delta: float) -> void:
	_ram_scan()
	if driver == null:
		engine_force = 0.0
		steering = move_toward(steering, 0.0, STEER_SPEED * delta)
		_turn_wheel()
		if is_two_wheeler():
			_two_wheels(delta)   # parked: held upright on its stand
		return
	if use_input_actions:
		throttle_input = Input.get_action_strength(&"forward") - Input.get_action_strength(&"back")
		steer_input = Input.get_action_strength(&"left") - Input.get_action_strength(&"right")
		handbrake = Input.is_action_pressed(&"jump")
		if Input.is_action_just_pressed(&"sprint"):
			honk()   # WP-061
		if !Input.is_action_pressed(&"interact"):
			_key_let_go = true
		elif _key_let_go and Input.is_action_just_pressed(&"interact"):
			exit.call_deferred()
	var forward_speed := global_transform.basis.z.dot(linear_velocity)
	if fuel <= 0.0 or engine <= 0.0:
		throttle_input = 0.0   # an empty tank or a dead engine (WP-058)
		if engine_on:
			engine_on = false
			_hint("The engine coughs and dies. The tank is empty." if fuel <= 0.0 else "The engine dies with a bang. It needs parts and tools.")
	elif absf(throttle_input) > 0.01:
		burn(linear_velocity.length() * delta)
	var lay : Dictionary = BODIES.get(body_kind, BODIES[&"sedan"])
	var scale := float(lay.get("power", 1.0))
	if throttle_input > 0.0:
		engine_force = ENGINE_FORCE * scale * throttle_input * power()
		if has_flat() and speed_kmh() > FLAT_CAP:
			engine_force = 0.0   # a flat tyre: no faster than this
		if top_speed > 0.0 and speed_kmh() > top_speed:
			engine_force = 0.0
		brake = 0.0
	elif throttle_input < 0.0:
		if forward_speed > 0.5:
			engine_force = 0.0
			brake = BRAKE_FORCE * (0.2 if is_two_wheeler() else float(lay.get("brake", 1.0))) * -throttle_input
		else:
			engine_force = -REVERSE_FORCE * scale * -throttle_input * power()
			brake = 0.0
	else:
		engine_force = 0.0
		brake = 2.0
	if handbrake:
		engine_force = 0.0
		brake = HANDBRAKE_FORCE * (0.2 if is_two_wheeler() else float(lay.get("brake", 1.0)))
	var steer_max := float(lay.get("steer", MAX_STEER))
	if is_two_wheeler():   # less lock the faster it goes: a scooter is steered by leaning, not by the bars
		steer_max /= 1.0 + absf(forward_speed) / 5.0
	steering = move_toward(steering, steer_input * steer_max, STEER_SPEED * delta)
	_turn_wheel()
	if is_two_wheeler():
		_two_wheels(delta)
	_place_driver()
	_show_gauge()
	_noise_t -= delta
	if engine_on and _noise_t <= 0.0:
		_noise_t = NOISE_EVERY
		var loud := absf(throttle_input) > 0.05 or speed_kmh() > 5.0
		var radii : Array = lay.get("noise", [NOISE_IDLE, NOISE_DRIVING])
		NoiseSystem.emit_noise(global_position, float(radii[1]) if loud else float(radii[0]), 0.8 if loud else 0.4, NoiseEvent.Type.VEHICLE, self)


#region Two wheels (WP-060, D-195)
func is_two_wheeler() -> bool:
	return bool(BODIES.get(body_kind, {}).get("two_wheels", false))


## The balance assist (roll held level), the body's lean into the turn, and the rider dragged off.
func _two_wheels(delta: float) -> void:
	var b := global_transform.basis
	var fwd := b.z.normalized()
	var roll := asin(clampf(b.x.y, -1.0, 1.0))
	var roll_rate := angular_velocity.dot(fwd)
	var roll_inertia := mass * 0.046   # a box the scooter's size about its long axis (m (w^2 + h^2) / 12)
	apply_torque(-fwd * (roll * BALANCE_P + roll_rate * BALANCE_D) * roll_inertia)
	var forward_speed := fwd.dot(linear_velocity)
	var lock := float(BODIES[&"scooter"].steer) / (1.0 + absf(forward_speed) / 5.0)
	var want := -clampf(steering / maxf(lock, 0.01), -1.0, 1.0) * clampf(absf(forward_speed) / 8.0, 0.0, 1.0) * LEAN_MAX
	lean = move_toward(lean, want, 1.6 * delta)
	if lean_pivot:
		lean_pivot.rotation.z = lean
	if driver:
		_drag_t -= delta
		if _drag_t <= 0.0:
			_drag_t = 0.25
			if speed_kmh() < DRAG_SPEED and infected_near():
				_hint("An infected grabs you and drags you off the scooter!")
				exit.call_deferred()


## True if a living infected is within DRAG_RANGE of the scooter.
func infected_near() -> bool:
	for inf in EntityRegistry.get_entities(&"infected"):
		if inf is Node3D and !inf.get("is_dead") and (inf as Node3D).global_position.distance_to(global_position) < DRAG_RANGE:
			return true
	return false


## The scooter's body (looks only): the same model as those standing in the streets, without its wheels (WP-204), under a pivot that leans.
## Painted in one of the city's colours.
func _build_scooter(lay: Dictionary) -> void:
	lean_pivot = Node3D.new()
	lean_pivot.name = "Lean"
	lean_pivot.position = Vector3(0, -(float(lay.get("wheel_r", 0.24)) + 0.18), 0)   # leans about the tyres' contact line: the ground below the body origin
	add_child(lean_pivot)
	var colours := [Color(0.92, 0.92, 0.9), Color(0.55, 0.72, 0.85), Color(0.85, 0.3, 0.25), Color(0.25, 0.28, 0.32), Color(0.95, 0.85, 0.55)]
	var body := MeshInstance3D.new()
	body.name = "Body"
	body.mesh = TaipeiOutbreakDressing._scooter(colours[absi(hash(name)) % colours.size()], "scooter_body")
	body.position.y = 0.33
	lean_pivot.add_child(body)
#endregion


#region Damage (WP-058 stage 2, D-161)
## The share of the engine's pull left: full above 50 %, down to 35 % near 0.
func power() -> float:
	return 1.0 if engine >= 50.0 else lerpf(0.35, 1.0, engine / 50.0)


func has_flat() -> bool:
	return flats.has(true)


func flat_count() -> int:
	return flats.count(true)


## Takes [param amount] % off the engine (to 0).
func damage_engine(amount: float) -> void:
	amount *= float(BODIES.get(body_kind, {}).get("frail", 1.0))
	if amount <= 0.0:
		return
	engine = maxf(0.0, engine - amount)
	_apply_damage_look()


## Flattens tyre [param i] (or a random good one if -1). Returns true if one went flat.
func flatten(i := -1) -> bool:
	if BODIES.get(body_kind, {}).has("frail"):
		return false   # (a lorry's tyres)
	if i < 0:
		var good := []
		for k in 4:
			if !flats[k]:
				good.append(k)
		if good.is_empty():
			return false
		i = good[rng.randi() % good.size()]
	if flats[i]:
		return false
	flats[i] = true
	_apply_damage_look()
	return true


## A weapon's hit (VehicleHit): bullets and blasts hurt the engine more and may flatten a tyre; blows dent it.
func take_hit(info: DamageInfo) -> float:
	if stowed:
		return 0.0
	var ballistic : bool = info.type == DamageInfo.Type.BULLET or info.type == DamageInfo.Type.EXPLOSION
	var a := info.amount * (0.4 if ballistic else 0.1)
	damage_engine(a)
	if ballistic and rng.randf() < 0.15:
		flatten()
	return a


func _apply_damage_look() -> void:
	for k in mini(wheels.size(), 4):
		var w := wheels[k]
		w.wheel_friction_slip = 2.6 * (FLAT_GRIP if flats[k] else 1.0)
		var r := float(BODIES.get(body_kind, BODIES[&"sedan"]).get("wheel_r", 0.34))
		w.wheel_radius = r * (0.765 if flats[k] else 1.0)
	if smoke:
		smoke.emitting = engine < 40.0 and !stowed
	_show_gauge()


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	# A hard contact with anything but a person (infected and people are kinematic: hitting one is no crash).
	var worst := 0.0
	for i in state.get_contact_count():
		var other := state.get_contact_collider_object(i)
		if other is CharacterBody3D:
			continue
		worst = maxf(worst, state.get_contact_impulse(i).length() / mass)
	if worst > CRASH_FROM and !stowed:
		last_crash = worst
		crashed.emit(worst)
		damage_engine((worst - CRASH_FROM) * CRASH_PER)
		var flat := worst > CRASH_TYRE and flatten()
		if driver:
			_hint("The crash dents the car%s. Engine %d %%." % [": a tyre goes flat" if flat else "", roundi(engine)])


## WP-059: the boot, a box at the car's back that opens its storage (E). Interactable only, never in the car's own
## way (an exception), and off while the car is stowed. A car that travels takes its boot's contents with it
## (Vehicles keeps them with the car's record).
func _add_boot() -> void:
	if int(BOOT_SLOTS.get(body_kind, 12)) <= 0:
		return   # (a garbage truck: nobody opens that)
	var lay : Dictionary = BODIES.get(body_kind, BODIES[&"sedan"])
	var size : Vector3 = lay["size"]
	var b := StaticBody3D.new()
	b.set_script(load("res://game/systems/loot/loot_container.gd"))
	b.name = "Boot"
	b.collision_layer = 2   # interactables
	b.collision_mask = 0
	b.set("persistent_storage", true)
	b.set("slots", int(BOOT_SLOTS.get(body_kind, 12)))
	b.set("inventory_name", "Boot")
	b.set("text_when_closed", "Open boot")
	b.set("text_when_open", "Close boot")
	b.set("container_id", "boot/" + String(name))
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(size.x * 0.6, 0.5, 0.3)
	cs.shape = bs
	b.add_child(cs)
	b.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	b.add_child(ap)
	b.position = Vector3(0.0, 0.75, -size.z * 0.5 + 0.12)
	if lay.get("two_wheels", false):   # a scooter's storage is under its seat
		b.set("inventory_name", "Under the seat")
		b.set("text_when_closed", "Lift the seat")
		b.set("text_when_open", "Close the seat")
		bs.size = Vector3(0.36, 0.2, 0.6)
		b.position = Vector3(0.0, 0.45, -0.3)
	add_child(b)
	add_collision_exception_with(b)
	boot = b as LootContainer


## WP-061: infected in the car's way while it moves faster than RAM_FROM: a box around the body, a little taller and
## longer (kinematic bodies report no reliable contacts with the car), each one moved towards faster than RAM_FROM.
func _ram_scan() -> void:
	var v := linear_velocity
	if Vector2(v.x, v.z).length() < RAM_FROM or stowed or !is_inside_tree():
		return
	var lay : Dictionary = BODIES.get(body_kind, BODIES[&"sedan"])
	var b : Array = lay["boxes"][0]
	var sh := BoxShape3D.new()
	sh.size = (b[0] as Vector3) + Vector3(0.3, 1.2, 0.8)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = sh
	q.transform = global_transform * Transform3D(Basis(), (b[1] as Vector3) + Vector3(0, 0.6, 0))
	q.collision_mask = 8   # the AI layer
	q.exclude = [get_rid()]
	for r in get_world_3d().direct_space_state.intersect_shape(q, 8):
		var o = r.get("collider")
		if !(o is Infected) or (o as Infected).is_dead:
			continue
		var to : Vector3 = (o as Node3D).global_position - global_position
		to.y = 0.0
		var speed := Vector3(v.x, 0.0, v.z).dot(to.normalized()) if to.length() > 0.01 else 0.0
		if speed > RAM_FROM:
			_ram(o, speed, (o as Node3D).global_position + Vector3(0, 1.0, 0), v)


## WP-061: hurts and throws an infected run into at [param speed] m/s (once per RAM_GAP per body); the car loses
## a little speed. Blood (ImpactFx), a thud, an impact noise.
func _ram(body: Infected, speed: float, at: Vector3, vel: Vector3) -> void:
	if !is_instance_valid(body) or stowed:
		return
	var now := Time.get_ticks_msec() / 1000.0
	var id := body.get_instance_id()
	if now - float(_ram_at.get(id, -10.0)) < RAM_GAP:
		return
	_ram_at[id] = now
	var dir := Vector3(vel.x, 0.0, vel.z).normalized()
	var info := DamageInfo.new((speed - RAM_FROM) * RAM_PER * float(BODIES.get(body_kind, {}).get("ram", 1.0)), DamageInfo.Type.BLUNT, driver if driver else self).at(at, dir)
	info.stagger = true
	Damageable.deal(body, info)
	body.fling(Vector3(vel.x, 0.0, vel.z) * RAM_FLING + Vector3.UP * RAM_LIFT)
	linear_velocity *= float(BODIES.get(body_kind, {}).get("ram_slow", RAM_SLOW))
	rams += 1
	ImpactFx.impact(get_tree(), body, at, dir, false)
	NoiseSystem.emit_noise(at, 15.0, 0.6, NoiseEvent.Type.IMPACT, driver if driver else self)
	if audio:
		audio.play(&"crash", clampf(-16.0 + speed, -16.0, -4.0))
	rammed.emit(body, speed)


## WP-061: the horn (sprint while driving): a loud noise that carries far, every HORN_GAP s at most.
func honk() -> bool:
	var now := Time.get_ticks_msec() / 1000.0
	if now - _horn_at < HORN_GAP or stowed:
		return false
	_horn_at = now
	NoiseSystem.emit_noise(global_position, HORN_RADIUS, 1.0, NoiseEvent.Type.VEHICLE, driver if driver else self)
	if audio:
		audio.play(&"horn", 0.0)
	honked.emit()
	return true


## E: the first repair Zhen can make now, else refuelling.
func _repair_text() -> String:
	if has_flat() and StoryKit.count(get_tree(), &"tyre_repair_kit") > 0:
		return "Fix a flat tyre (tyre repair kit)"
	if engine < 99.5 and StoryKit.count(get_tree(), &"car_parts") > 0 and StoryKit.count(get_tree(), &"toolbox") > 0:
		return "Repair the engine (car parts, toolbox)"
	return ""


func _repair() -> bool:
	var tree := get_tree()
	if has_flat() and StoryKit.count(tree, &"tyre_repair_kit") > 0:
		StoryKit.take(tree, &"tyre_repair_kit", 1)
		flats[flats.find(true)] = false
		_apply_damage_look()
		TimeSkip.skip(tree, TYRE_HOURS)
		_hint("You plug the tyre and pump it up: a quarter of an hour.%s" % (" Another is still flat." if has_flat() else ""))
		return true
	if engine < 99.5 and StoryKit.count(tree, &"car_parts") > 0 and StoryKit.count(tree, &"toolbox") > 0:
		StoryKit.take(tree, &"car_parts", 1)
		engine = minf(100.0, engine + PARTS_FIX)
		_apply_damage_look()
		TimeSkip.skip(tree, ENGINE_HOURS)
		_hint("Forty-five minutes under the bonnet with the toolbox and the parts. Engine %d %%." % roundi(engine))
		return true
	return false
#endregion


#region Fuel (WP-058, D-160)
func tank() -> float:
	return float(BODIES.get(body_kind, BODIES[&"sedan"])["tank"])


func fuel_kind() -> StringName:
	return BODIES.get(body_kind, BODIES[&"sedan"])["fuel"]


## Burns the fuel for [param metres] driven.
func burn(metres: float) -> void:
	fuel = maxf(0.0, fuel - metres / 1000.0 * float(BODIES.get(body_kind, BODIES[&"sedan"])["per_km"]))


## Litres a journey of [param hours] between regions takes.
func journey_fuel(hours: float) -> float:
	return hours * float(BODIES.get(body_kind, BODIES[&"sedan"])["per_hour"])


## Adds up to [param litres]; returns the litres that went in.
func add_fuel(litres: float) -> float:
	var put := clampf(litres, 0.0, tank() - fuel)
	fuel += put
	if put > 0.0:
		_empty_said = false
		if driver:
			engine_on = true
	_show_gauge()
	return put


func gauge_text() -> String:
	return "%d / %d L %s" % [roundi(fuel), roundi(tank()), "petrol" if fuel_kind() == &"petrol" else "diesel"]


func _show_gauge() -> void:
	if gauge:
		gauge.text = "FUEL  %d / %d L" % [roundi(fuel), roundi(tank())]
		if engine < 99.5 or has_flat():
			gauge.text += "\nENGINE %d %%%s" % [roundi(engine), ("   FLAT x%d" % flat_count()) if has_flat() else ""]
		gauge.modulate = Color(1.0, 0.3, 0.2) if fuel < tank() * 0.15 else Color(1.0, 0.72, 0.25)


func _hint(text: String) -> void:
	var p := driver if driver else get_tree().get_first_node_in_group(&"Player")
	var pic = p.get("player_interaction_component") if p else null
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, text)


## E: pour one can of this car's fuel in.
func interact_alt(_pic) -> void:
	if _repair():
		_sync_alt()
		return
	var can : Array = CANS[fuel_kind()]
	if tank() - fuel < 0.5:
		_hint("The tank is full.")
		return
	if StoryKit.take(get_tree(), can[0], 1) < 1:
		return
	var put := add_fuel(float(can[1]))
	_hint("You empty the can into the tank: %d L. Fuel: %s." % [roundi(put), gauge_text()])
	_sync_alt()


## The refuel prompt, while Zhen is near, outside the car, with a can of its fuel.
func _process(delta: float) -> void:
	_alt_t -= delta
	if _alt_t > 0.0:
		return
	_alt_t = 0.4
	_sync_alt()


func _sync_alt() -> void:
	var t := ""
	var p := get_tree().get_first_node_in_group(&"Player") as Node3D
	if driver == null and !stowed and locked_text == "" and p and p.global_position.distance_to(global_position) < 6.0:
		t = _repair_text()
		if t == "" and tank() - fuel >= 0.5:
			var can : Array = CANS[fuel_kind()]
			if StoryKit.count(get_tree(), can[0]) > 0:
				t = "Refuel (%s, %d L)" % ["fuel can" if fuel_kind() == &"petrol" else "diesel can", roundi(float(can[1]))]
	if t != alt_text:
		alt_text = t
		object_state_updated.emit(interaction_text)
#endregion


func _sync_text() -> void:
	interaction_text = "" if driver else (locked_text if locked_text != "" else ("Ride" if is_two_wheeler() else "Drive"))
	object_state_updated.emit(interaction_text)


## Takes the vehicle out of this region (it is in another one): hidden, without collision or interaction.
func stow() -> void:
	if stowed:
		return
	stowed = true
	visible = false
	freeze = true
	collision_layer = 0
	collision_mask = 0
	remove_from_group("interactable")
	if boot:
		boot.collision_layer = 0   # WP-059: no boot to open on a car that is not here
	if smoke:
		smoke.emitting = false
	process_mode = Node.PROCESS_MODE_DISABLED


## Puts a stowed vehicle back.
func unstow() -> void:
	if !stowed:
		return
	stowed = false
	visible = true
	freeze = false
	collision_layer = 1
	collision_mask = 1 | 2 | 4 | 8
	add_to_group("interactable")
	if boot:
		boot.collision_layer = 2
	process_mode = Node.PROCESS_MODE_INHERIT
	_apply_damage_look()


func save() -> Dictionary:
	return {
		"node_path": get_path(),
		"pos_x": position.x, "pos_y": position.y, "pos_z": position.z,
		"rot_x": rotation.x, "rot_y": rotation.y, "rot_z": rotation.z,
		"fuel": fuel, "engine": engine, "flats": flats.duplicate(),
	}


func set_state() -> void:
	_apply_damage_look()
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
