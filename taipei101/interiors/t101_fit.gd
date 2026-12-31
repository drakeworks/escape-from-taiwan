class_name T101Fit
## Shared fit-out helpers for interior generators: signs, locked doors, furniture and plants.
## Everything is plain geometry in a [MeshKit] plus a few nodes (labels, buttons, lights).

const KEYS := ["carpet_grey", "carpet_blue", "marble_floor", "concrete", "concrete_dark", "ceiling", "wall_plaster",
	"steel_brushed", "glass_clear", "granite_dark", "wood_dark", "wood_light", "emissive_white", "emissive_warm",
	"emissive_cool", "frame_metal", "stone_beige", "stone_grey", "structure", "wall_panel_wood", "black_metal",
	"fabric_dark", "fabric_red", "leather_tan", "foliage", "foliage_dark", "soil", "white_paint", "yellow_paint",
	"chrome", "ornament_gold", "ornament_bronze", "parking_floor", "rubber", "emissive_sign_red",
	"emissive_sign_green", "emissive_amber", "spandrel", "paving_dark", "water", "screen"]


## Locked doors that a game layer makes usable (WP-049), by sign text: {"prompt": Callable(pos, n) -> String,
## "press": Callable(pos, n)}. Read by floor builders (worker thread): set it before floors stream.
static var door_handlers : Dictionary = {}
## WP-157 (KI-025): whether the building's lights are on. The game's Taipei 101 (T101Access) has no power until
## its generator runs, so its fill lights are off till then; floors streamed in later read this. True elsewhere.
static var lights_on := true
const LIGHT_GROUP := &"t101_fill_light"
## WP-232: the lamps in the ceilings go out with the power (they burnt on in a dead building): their materials, and what they give when they burn. The battery lamps over the
## stairs' doors ([method battery_lamp]) burn when nothing else does.
const LAMPS := {"emissive_white": 2.2, "emissive_warm": 2.0, "emissive_cool": 2.0}
const BATTERY_GROUP := &"t101_battery_light"
static var _lamps := {}


static func lamp(key: String) -> StandardMaterial3D:
	if !_lamps.has(key):
		var m := (T101Materials.get_material(key) as StandardMaterial3D).duplicate() as StandardMaterial3D
		_lamps[key] = m
		_burn(key)
	return _lamps[key]


static func _burn(key: String) -> void:
	var m : StandardMaterial3D = _lamps[key]
	m.emission_enabled = lights_on
	m.emission_energy_multiplier = LAMPS[key]
	m.albedo_color = Color(0.95, 0.94, 0.90) if lights_on else Color(0.47, 0.48, 0.48)
	m.roughness = 0.45


static func clear_cache() -> void:
	_lamps.clear()


static func new_kit() -> MeshKit:
	var kit := MeshKit.new()
	T101Materials.apply(kit, KEYS)
	# WP-204: polished tiles, stone in panels, a ceiling of squares (drawn at the world's scale, as the street kit's rooms are).
	kit.set_material("marble_floor", StreetKit.room_tiles(Color(0.60, 0.585, 0.55), 0.9, Color(0.40, 0.39, 0.37), 0.30, 0.75, 0.003))
	kit.set_material("stone_beige", StreetKit.wall_material("indoor_metro_stone", -1000.0, 7.0, -1000.0))
	for k : String in LAMPS:
		kit.set_material(k, lamp(k))
	kit.set_material("deck_stone", StreetKit.room_tiles(Color(0.345, 0.315, 0.275), 1.2, Color(0.15, 0.14, 0.13), 0.10, 0.55, 0.004))     # the observatory's floor
	kit.set_material("deck_panel", StreetKit.wall_material("indoor_tower_dark", -1000.0, 7.0, -1000.0))
	kit.set_material("deck_ceiling", StreetKit.room_tiles(Color(0.30, 0.30, 0.295), 1.2, Color(0.09, 0.09, 0.09), 0.08, 0.0, 0.03))
	kit.set_material("wood_floor", StreetKit.boards(Color(0.24, 0.14, 0.08), 2.4))
	kit.set_material("ceiling", StreetKit.room_tiles(Color(0.72, 0.72, 0.70), 0.6, Color(0.46, 0.46, 0.45), 0.10, 0.0))
	return kit


## Flat text sign. [param basis] orients the text (+Z of the basis faces the reader).
static func label(parent: Node3D, text: String, pos: Vector3, basis: Basis, font_size := 48, color := Color(0.95, 0.95, 0.95),
		pixel := 0.004, emissive := true) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.transform = Transform3D(basis, pos)
	l.font_size = font_size
	l.pixel_size = pixel
	l.modulate = color
	l.outline_size = 0
	l.double_sided = false
	l.shaded = !emissive
	l.width = 2000.0
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(l)
	return l


## Basis whose +Z points along [param n] (so a label at a wall with outward normal n reads from the room).
static func facing(n: Vector3) -> Basis:
	return Basis.looking_at(-n, Vector3.UP)


## A closed door (frame + leaf) that cannot be opened; interacting shows [param hint].
static func locked_door(kit: MeshKit, parent: Node3D, pos: Vector3, n: Vector3, sign_text: String, hint: String,
		width := 1.0, height := 2.2) -> void:
	var b := facing(n)
	var leaf_c := pos + Vector3(0, height * 0.5, 0) + n * 0.03
	kit.box("steel_brushed" if sign_text.begins_with("Fire") else "wood_dark", leaf_c, Vector3(width, height, 0.06), b)
	kit.box("frame_metal", pos + Vector3(0, height + 0.05, 0) + n * 0.04, Vector3(width + 0.16, 0.1, 0.08), b)
	var handler : Dictionary = door_handlers.get(sign_text, {})
	var prompt := "Open"
	var press := Callable()
	if !handler.is_empty():
		prompt = handler.prompt.call(pos, n)
		press = (handler.press as Callable).bind(pos, n)
	var bt := T101Button.create(parent, Transform3D(b, leaf_c + n * 0.06 + b.x * (width * 0.35)), Vector3(0.12, 0.04, 0.04),
		prompt, press, null, null, "door_lever")
	bt.hint = "" if press.is_valid() else hint
	label(parent, sign_text, pos + Vector3(0, height + 0.3, 0) + n * 0.05, b, 28, Color(0.9, 0.9, 0.9))


## Potted plant (pot + leaves).
static func plant(kit: MeshKit, p: Vector3, size := 1.0) -> void:
	kit.cylinder("black_metal", p, 0.28 * size, 0.22 * size, 0.55 * size, 10)
	leaves(kit, "foliage", p + Vector3(0, 0.5 * size, 0), 0.55 * size, 1.0 * size)


## A tuft of long leaves that rise from [param at] and bend over, [param reach] metres out and [param high] up: a palm or a dracaena in its pot (WP-208:
## these were balls).
static func leaves(kit: MeshKit, key: String, at: Vector3, reach: float, high: float, n := 15) -> void:
	var was := kit.collide
	kit.collide = false
	for i in n:
		var a := i * 2.39996 + at.x * 1.7
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-out.z, 0, out.x)
		var t := float(i % 5) / 4.0
		var up := high * lerpf(0.55, 1.0, t)
		var far := reach * lerpf(1.0, 0.45, t)
		var w := reach * 0.13
		var p0 := at + out * 0.02
		var p1 := at + out * far * 0.45 + Vector3(0, up * 0.80, 0)
		var p2 := at + out * far + Vector3(0, up * lerpf(0.62, 0.98, t), 0)
		for q : Array in [[p0 - side * w * 0.3, p0 + side * w * 0.3, p1 + side * w, p1 - side * w], [p1 - side * w, p1 + side * w, p2 + side * w * 0.12, p2 - side * w * 0.12]]:
			var nn := ((q[1] - q[0]) as Vector3).cross(q[2] - q[1]).normalized()
			kit.quad(key, q[0], q[1], q[2], q[3], nn)
			kit.quad(key, q[1], q[0], q[3], q[2], -nn)
	kit.collide = was


## Simple bench / sofa block.
static func bench(kit: MeshKit, c: Vector3, length: float, along_x: bool, key := "leather_tan") -> void:
	var s := Vector3(length, 0.45, 0.6) if along_x else Vector3(0.6, 0.45, length)
	kit.box(key, c + Vector3(0, 0.225, 0), s)


## Ceiling light panels in a grid over rect [param r] at height [param y].
static func ceiling_lights(kit: MeshKit, r: Rect2, y: float, spacing := 3.6, key := "emissive_white") -> void:
	kit.collide = false
	var nx := maxi(1, int(r.size.x / spacing))
	var nz := maxi(1, int(r.size.y / spacing))
	for i in nx:
		for j in nz:
			var x := r.position.x + (i + 0.5) * r.size.x / nx
			var z := r.position.y + (j + 0.5) * r.size.y / nz
			kit.box(key, Vector3(x, y - 0.01, z), Vector3(1.2, 0.02, 0.6))
	kit.collide = true


## Shadowless omni light that fades out with distance (cheap fill for interiors).
static func fill_light(parent: Node3D, p: Vector3, energy := 1.0, light_range := 12.0, color := Color(1.0, 0.95, 0.88)) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = p
	l.light_energy = energy
	l.omni_range = light_range
	l.light_color = color
	l.distance_fade_enabled = true
	l.distance_fade_begin = 45.0
	l.distance_fade_length = 15.0
	l.add_to_group(LIGHT_GROUP)
	l.visible = lights_on
	parent.add_child(l)
	return l


## The same by a window: it does not shine back from the glass (by night each one stood outside like a moon: WP-232).
static func window_light(parent: Node3D, p: Vector3, energy := 1.0, light_range := 12.0, color := Color(1.0, 0.95, 0.88)) -> OmniLight3D:
	var l := fill_light(parent, p, energy, light_range, color)
	l.light_specular = 0.0
	return l


## Turns every fill light in [param tree] on or off, and those built from now on (WP-157).
static func set_lights(tree: SceneTree, on: bool) -> void:
	lights_on = on
	for k : String in LAMPS:   # (not over _lamps: a floor built on the thread may be adding to it, KI-097)
		if _lamps.has(k):
			_burn(k)
	for l in tree.get_nodes_in_group(LIGHT_GROUP):
		(l as Light3D).visible = on
	for l in tree.get_nodes_in_group(BATTERY_GROUP):
		(l as Light3D).visible = !on


## The battery lamp on a wall at [param p] (its middle), looking along [param n]: it burns when the power is gone.
static func battery_lamp(root: Node3D, p: Vector3, n: Vector3) -> void:
	T101Props.put(root, "tw_lamp", Transform3D(facing(n), p))
	var l := OmniLight3D.new()
	l.name = "BatteryLight"
	l.position = p + n * 0.45 - Vector3(0, 0.15, 0)
	l.light_energy = 0.55
	l.omni_range = 7.5
	l.omni_attenuation = 1.3
	l.light_color = Color(1.0, 0.90, 0.70)
	l.distance_fade_enabled = true
	l.distance_fade_begin = 32.0
	l.distance_fade_length = 10.0
	l.visible = !lights_on
	l.add_to_group(BATTERY_GROUP)
	root.add_child(l)
