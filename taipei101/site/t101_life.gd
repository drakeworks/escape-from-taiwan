@icon("res://assets/Graphics/Editor/CogitoNodeIcon.svg")
class_name T101Life
extends Node3D
## Street life around Taipei 101: pedestrians on the pavements, moving traffic with signal-controlled
## intersections (right-hand traffic, as in Taiwan), cars parked along the kerbs of the side roads, and a
## pool of real lights that follows the camera along the street lamps at night.
## E: densities, speeds, signal timings.

@export var pedestrian_radius := 360.0       ## blocks within this distance of the tower get pedestrians
@export var car_spacing := 95.0              ## average gap between moving cars per lane
@export var cruise_speed := 12.5             ## m/s (45 km/h)
@export var signal_cycle := 60.0             ## s: x-roads green 0-25, amber to 28, all-red to 30, z-roads ...
@export var street_light_pool := 14
@export var traffic_draw_distance := 480.0   ## cars further from the camera are not drawn

var walkers : T101Walkers                 ## the plaza group (the nearest to the tower)
var walker_groups : Array[T101Walkers] = []
var _frame := 0
var _lanes : Array = []        # {axis, dir, offset, cars: Array[[s, v]], colour indices, stops: Array[float]}
var _car_mms : Dictionary = {} # colour -> MultiMesh
var _car_slots : Array = []    # [lane index, car index, colour, instance index]
var _signal_mm : MultiMesh
var _signal_heads : Array = []
var _time := 0.0
var _lights : Array[OmniLight3D] = []
var _lamp_positions : Array[Vector3] = []
var _light_timer := 0.0


## Share of street lamps still working in the outbreak state (emergency circuits).
@export_range(0.0, 1.0) var outbreak_lamp_share := 0.15

## Outbreak state (T101World.outbreak): no pedestrians or moving traffic, signals flash amber, most
## street lamps are dark. Parked cars stay. Set from the level root in _ready.
var outbreak := false


func _ready() -> void:
	add_to_group(&"t101_life")
	outbreak = T101World.outbreak_for(self)
	if !outbreak:
		_pedestrians()
		_traffic()
	_parked_cars()
	_find_site_data.call_deferred()


# ------------------------------------------------------------------------------------------- pedestrians

func _pedestrians() -> void:
	# One group per block, so only the blocks near the camera are animated.
	var y := T101SiteLayout.SIDEWALK_HEIGHT
	walkers = T101Walkers.create(self, [T101Walkers.rect_loop(Rect2(-28.0, -40.0, 72.0, 80.0), y, 0.0)], 9.0, 101)
	walker_groups.append(walkers)
	var i := 0
	for b in T101SiteLayout.blocks():
		if b.get_center().length() > pedestrian_radius + b.size.length() * 0.5:
			continue
		walker_groups.append(T101Walkers.create(self, [T101Walkers.rect_loop(b, y, 2.4)], 22.0, 200 + i))
		i += 1


# ------------------------------------------------------------------------------------------- traffic

func _traffic() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2004
	for name in T101SiteLayout.ROADS:
		var r : Dictionary = T101SiteLayout.ROADS[name]
		var lanes : int = r.lanes
		var lane_w : float = r.width / lanes
		var per_dir := lanes / 2
		var side_road : bool = r.width < 35.0
		for d in [1.0, -1.0]:
			for k in per_dir:
				if side_road and k == per_dir - 1:
					continue       # kerb lane: parked cars
				# Right-hand traffic: +X travel keeps to +Z of the centreline; -Z travel (north) keeps to +X.
				var off : float = (k + 0.5) * lane_w
				var offset : float = r.centre + (off if (r.axis == "x") == (d > 0) else -off)
				if r.axis == "z":
					offset = r.centre + (off if d < 0 else -off)
				var lane := {"axis": r.axis, "dir": d, "offset": offset, "cars": [], "stops": _stop_lines(r.axis, d)}
				var s := -T101SiteLayout.EXTENT + rng.randf() * car_spacing
				while s < T101SiteLayout.EXTENT:
					lane.cars.append([s, cruise_speed * rng.randf_range(0.8, 1.1), rng.randi() % T101Parking.CAR_COLOURS.size()])
					s += car_spacing * rng.randf_range(0.6, 1.5)
				_lanes.append(lane)
	# One MultiMesh per colour.
	var counts := {}
	for li in _lanes.size():
		for ci in _lanes[li].cars.size():
			var colour : String = T101Parking.CAR_COLOURS[_lanes[li].cars[ci][2]]
			counts[colour] = counts.get(colour, 0) + 1
			_car_slots.append([li, ci, colour, counts[colour] - 1])
	for colour in counts:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = T101Parking.car_mesh(colour)
		mm.instance_count = counts[colour]
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Traffic_" + colour
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.custom_aabb = AABB(Vector3(-800, -5, -800), Vector3(1600, 20, 1600))
		add_child(mmi)
		_car_mms[colour] = mm
	_update_cars(0.0)


## Stop-line positions (in lane coordinate s, along travel) for every crossing road.
func _stop_lines(axis: String, d: float) -> Array:
	var out := []
	for name in T101SiteLayout.ROADS:
		var o : Dictionary = T101SiteLayout.ROADS[name]
		if o.axis == axis:
			continue
		# Lane coordinate: s along +axis; stop before the crossing road's near edge.
		var near_edge : float = o.centre - o.width * 0.5 - 4.0 if d > 0 else o.centre + o.width * 0.5 + 4.0
		out.append([near_edge * d, o.centre])
	return out


## Signal state for traffic on [param axis]: "green", "amber" or "red".
func signal_state(axis: String) -> String:
	var t := fposmod(_time, signal_cycle)
	var half := signal_cycle * 0.5
	var local := t if axis == "x" else fposmod(t - half, signal_cycle)
	if local < half - 5.0:
		return "green"
	if local < half - 2.0:
		return "amber"
	return "red"


func _process(delta: float) -> void:
	_time += delta
	# Traffic at 30 Hz (half the frames) keeps the cost low; motion is integrated over both frames.
	_frame += 1
	if _frame % 2 == 0:
		_update_cars(delta * 2.0)
	_update_signals()
	_light_timer -= delta
	if _light_timer <= 0.0:
		_light_timer = 0.4
		_update_light_pool()


func _update_cars(delta: float) -> void:
	var player := get_tree().get_first_node_in_group(&"Player") as Node3D if is_inside_tree() else null
	var pp := player.global_position if player else Vector3(1e9, 0, 1e9)
	var E := T101SiteLayout.EXTENT
	for lane in _lanes:
		var d : float = lane.dir
		var state := signal_state(lane.axis)
		var cars : Array = lane.cars
		# Sort by travel coordinate so each car knows the one ahead.
		cars.sort_custom(func(a, b): return a[0] * d < b[0] * d)
		for i in cars.size():
			var c : Array = cars[i]
			var u : float = c[0] * d           # distance along travel
			var target := cruise_speed * (0.85 + 0.15 * float(c[2] % 3) / 2.0)
			# Car ahead (wraps at the end of the road).
			if i + 1 < cars.size():
				var gap : float = cars[i + 1][0] * d - u - 6.0
				target = minf(target, maxf(gap - 4.0, 0.0) * 0.8)
			# Red/amber: stop at the next stop line if we can.
			if state != "green":
				for sl in lane.stops:
					var to_line : float = sl[0] - u
					if to_line > 0.0 and to_line < 45.0 and (state == "red" or to_line > 12.0):
						target = minf(target, maxf(to_line - 1.0, 0.0) * 0.6)
			# Player on the road just ahead: stop.
			var pos := _lane_point(lane, c[0])
			var ahead := (pp - pos) * Vector3(1, 0, 1)
			var fwd := Vector3(d, 0, 0) if lane.axis == "x" else Vector3(0, 0, d)
			if ahead.dot(fwd) > 0.0 and ahead.dot(fwd) < 22.0 and (ahead - fwd * ahead.dot(fwd)).length() < 2.2 and absf(pp.y - pos.y) < 3.0:
				target = 0.0
			var v : float = c[1]
			v = move_toward(v, target, (3.0 if target > v else 7.0) * delta)
			c[1] = v
			c[0] += v * d * delta
			if c[0] * d > E:
				c[0] -= 2.0 * E * d
	# Draw only cars near the camera: pack them at the front of each MultiMesh and cut the visible count.
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	var cp := cam.global_position if cam else Vector3.ZERO
	var r2 := traffic_draw_distance * traffic_draw_distance
	var used := {}
	for colour in _car_mms:
		used[colour] = 0
	for slot in _car_slots:
		var lane : Dictionary = _lanes[slot[0]]
		var c : Array = lane.cars[slot[1]]
		var pos := _lane_point(lane, c[0])
		if pos.distance_squared_to(cp) > r2:
			continue
		var fwd := Vector3(lane.dir, 0, 0) if lane.axis == "x" else Vector3(0, 0, lane.dir)
		var mm : MultiMesh = _car_mms[slot[2]]
		mm.set_instance_transform(used[slot[2]], Transform3D(Basis.looking_at(-fwd, Vector3.UP), pos))
		used[slot[2]] += 1
	for colour in _car_mms:
		(_car_mms[colour] as MultiMesh).visible_instance_count = used[colour]


func _lane_point(lane: Dictionary, s: float) -> Vector3:
	return Vector3(s, 0.0, lane.offset) if lane.axis == "x" else Vector3(lane.offset, 0.0, s)


## Where the story drives something large (WP-213: the garbage truck in at the lab's gate): no car stands there, parked or left behind.
const KEEP_CLEAR := [Rect2(303.0, -38.0, 30.0, 28.0)]
## The kerb's parked cars: the outbreak and route dressings, built after the tower, keep their cars out of them.
var parked_transforms : Array[Transform3D] = []


## Cars parked along the kerb lanes of the narrower roads (E: 70% occupancy, gaps at intersections).
func _parked_cars() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var per_colour := {}
	for name in T101SiteLayout.ROADS:
		var r : Dictionary = T101SiteLayout.ROADS[name]
		if r.width >= 35.0:
			continue
		var lane_w : float = r.width / r.lanes
		for side in [1.0, -1.0]:
			var offset : float = r.centre + side * (r.width * 0.5 - lane_w * 0.5)
			var s := -T101SiteLayout.EXTENT + 10.0
			while s < T101SiteLayout.EXTENT - 10.0:
				var near_junction := false
				for o in T101SiteLayout.ROADS.values():
					if o.axis != r.axis and absf(s - o.centre) < o.width * 0.5 + 14.0:
						near_junction = true
				if !near_junction and rng.randf() < 0.7 and !(name == "Songshou Rd" and absf(s - T101SiteLayout.RAMP.get_center().x) < 12.0):
					var colour : String = T101Parking.CAR_COLOURS[rng.randi() % T101Parking.CAR_COLOURS.size()]
					var dir := Vector3(1, 0, 0) if r.axis == "x" else Vector3(0, 0, 1)
					dir *= (1.0 if side > 0 else -1.0) * (1.0 if r.axis == "x" else -1.0)
					var pos := Vector3(s, 0, offset) if r.axis == "x" else Vector3(offset, 0, s)
					var xf := Transform3D(Basis.looking_at(-dir, Vector3.UP), pos)
					if !KEEP_CLEAR.any(func(q: Rect2): return q.has_point(Vector2(pos.x, pos.z))):
						if !per_colour.has(colour):
							per_colour[colour] = []
						per_colour[colour].append(xf)
						parked_transforms.append(xf)
				s += 6.0
	var body := StaticBody3D.new()
	body.name = "ParkedCarColliders"
	add_child(body)
	for colour in per_colour:
		var list : Array = per_colour[colour]
		for i in list.size():
			if (list[i] as Transform3D).origin.length() < 420.0:
				T101Escalator._add_box(body, (list[i] as Transform3D).translated_local(Vector3(0, 0.75, 0)), Vector3(1.8, 1.5, 4.5))
	# WP-096 (D-165): in 60 m cells, the full car up to 90 m and a boxy one (all colours in one draw) to 400 m.
	ChunkedMultiMesh.build_fields(self, "Parked", per_colour, T101Parking.car_mesh, T101Parking.tinted_box_car_mesh(), T101Parking.paint_colour)


# ------------------------------------------------------------------------------------------- signals, lights

func _find_site_data() -> void:
	var site := get_tree().root.find_children("*", "T101SiteBuilder", true, false)
	if site.is_empty():
		return
	var s : T101SiteBuilder = site[0]
	_signal_heads = s.signal_heads
	_lamp_positions = s.lamp_positions
	if outbreak:
		# Deterministic subset of lamps on emergency circuits.
		var kept : Array[Vector3] = []
		for i in _lamp_positions.size():
			if fposmod(float(i) * 0.6180339, 1.0) < outbreak_lamp_share:
				kept.append(_lamp_positions[i])
		_lamp_positions = kept
	# Signal lamps: a small lit lens on each head, coloured by the phase of the road it faces.
	_signal_mm = MultiMesh.new()
	_signal_mm.transform_format = MultiMesh.TRANSFORM_3D
	_signal_mm.use_colors = true
	var lens := BoxMesh.new()
	lens.size = Vector3(0.42, 0.3, 0.42)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.emission_enabled = true
	mat.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	mat.emission = Color.WHITE
	mat.emission_energy_multiplier = 3.0
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lens.material = mat
	_signal_mm.mesh = lens
	_signal_mm.instance_count = _signal_heads.size()
	for i in _signal_heads.size():
		_signal_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, (_signal_heads[i].pos as Vector3) + Vector3(0, 0.25, 0)))
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "SignalLamps"
	mmi.multimesh = _signal_mm
	add_child(mmi)
	for i in street_light_pool:
		var l := OmniLight3D.new()
		l.omni_range = 18.0
		l.light_color = Color(1.0, 0.82, 0.55)
		l.light_energy = 0.0
		l.shadow_enabled = false
		add_child(l)
		_lights.append(l)
	_update_signals()


func _update_signals() -> void:
	if _signal_mm == null:
		return
	var colours := {"green": Color(0.2, 1.0, 0.45), "amber": Color(1.0, 0.7, 0.1), "red": Color(1.0, 0.12, 0.1)}
	if outbreak:
		# Failed controllers: every head flashes amber at 1 Hz.
		var on := fposmod(_time, 1.0) < 0.5
		var c : Color = colours["amber"] if on else Color(0.05, 0.04, 0.02)
		for i in _signal_heads.size():
			_signal_mm.set_instance_color(i, c)
		return
	var sx : Color = colours[signal_state("x")]
	var sz : Color = colours[signal_state("z")]
	for i in _signal_heads.size():
		_signal_mm.set_instance_color(i, sx if _signal_heads[i].axis == "x" else sz)


## Real lights at the street lamps nearest the camera (night only).
func _update_light_pool() -> void:
	if _lights.is_empty() or _lamp_positions.is_empty():
		return
	var lighting := get_tree().get_first_node_in_group(&"t101_lighting")
	var night : float = lighting.night if lighting else 0.0
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var cp := cam.global_position
	if night < 0.05 or cp.y > 120.0:
		for l in _lights:
			l.visible = false
		return
	var sorted := _lamp_positions.duplicate()
	sorted.sort_custom(func(a, b): return a.distance_squared_to(cp) < b.distance_squared_to(cp))
	for i in _lights.size():
		var l := _lights[i]
		l.visible = i < sorted.size()
		if l.visible:
			l.position = sorted[i] - Vector3(0, 0.3, 0)
			l.light_energy = 1.4 * night
