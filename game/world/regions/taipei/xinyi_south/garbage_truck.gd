class_name GarbageTruck
extends Node3D
## A Taipei garbage truck abandoned mid-route on Xinyi Rd (WP-134, D-095). Residents were waiting at the
## kerb with their bags when the outbreak reached the street; the driver ran, the cab door is open, the
## bags lie where they were dropped, and the loudspeaker still plays Für Elise, as Taipei's trucks do.
## The music is a noise source (an alarm, 28 m) that draws the infected; the player can switch it off at
## the rear panel, or back on as a lure. Its state is saved. Built in code: one merged mesh, a box
## collider for the body (outside the district navmesh bounds), an amber beacon that flashes at night.

const POS := Vector3(-52.0, 0.0, 91.6)            # curb lane of Xinyi Rd, heading +x (east)
const LENGTH := 7.4
const WIDTH := 2.45
const MUSIC := preload("res://assets/Audio/Ambience/fur_elise_truck.wav")
const FONT := preload("res://assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf")
const MUSIC_DB := -11.0                           # WP-249: it covered the whole district, through every wall
const NOISE_EVERY := 4.0                          # s between noise events while playing
const NOISE_RADIUS := 28.0
const NOISE_LOUDNESS := 0.8                       # heard (investigated) out to about 24 m in the open
const YELLOW := Color(0.95, 0.74, 0.08)

var playing := true
var player : AudioStreamPlayer3D
var switch_body : TruckSwitch
var beacon : OmniLight3D
var beacon_material : StandardMaterial3D
var noise_events := 0
var _noise_t := 0.0
var _ear_t := 0.0
var _beacon_t := 0.0
var _night := 0.0


func _ready() -> void:
	name = "GarbageTruck"
	position = POS
	_build()
	_collider()
	_music()
	_switch()
	_beacon()
	CogitoSceneManager.register_save_provider(self)
	var lighting := get_tree().get_first_node_in_group(&"t101_lighting")
	if lighting and lighting.has_signal(&"night_factor_changed"):
		lighting.night_factor_changed.connect(func(n: float): _night = n)
		_night = float(lighting.get("night")) if lighting.get("night") != null else 0.0


func _exit_tree() -> void:
	if CogitoSceneManager.has_method("unregister_save_provider"):
		CogitoSceneManager.unregister_save_provider(self)


func _mat(c: Color, rough := 0.6, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


func _build() -> void:
	if VehicleModels.exists():
		_build_model()
	else:
		_build_boxes()
	_labels()


## The project's own compactor truck (WP-202), Taipei yellow, loading at the back; nose towards +x.
func _build_model() -> void:
	var mi := MeshInstance3D.new()
	mi.name = "TruckMesh"
	mi.mesh = VehicleModels.mesh("garbage", YELLOW)
	mi.rotation.y = PI * 0.5
	add_child(mi)


func _build_boxes() -> void:
	var k := MeshKit.new()
	k.set_material("yellow", _mat(YELLOW, 0.45, 0.2))
	k.set_material("white", _mat(Color(0.9, 0.9, 0.88), 0.5))
	k.set_material("dark", _mat(Color(0.08, 0.08, 0.09), 0.7))
	k.set_material("glass", _mat(Color(0.12, 0.16, 0.2), 0.08, 0.5))
	k.set_material("steel", T101Materials.get_material("steel_brushed"))
	k.set_material("tyre", _mat(Color(0.05, 0.05, 0.05), 0.9))
	k.set_material("hopper", _mat(Color(0.03, 0.03, 0.03), 0.9))
	var hl := LENGTH * 0.5
	var y0 := 0.55                                                       # chassis top
	k.box("dark", Vector3(0, 0.45, 0), Vector3(LENGTH - 0.4, 0.3, WIDTH - 0.5))   # chassis
	# Cab (front, +x): white lower, yellow upper, dark windscreen; the driver's door (south, +z) open.
	var cab_x := hl - 1.0
	k.box("white", Vector3(cab_x, y0 + 0.55, 0), Vector3(1.9, 1.1, WIDTH))
	k.box("yellow", Vector3(cab_x - 0.05, y0 + 1.6, 0), Vector3(1.8, 1.0, WIDTH))
	k.box("glass", Vector3(hl + 0.02 - 0.08, y0 + 1.55, 0), Vector3(0.04, 0.75, WIDTH - 0.3))
	k.box("glass", Vector3(cab_x + 0.25, y0 + 1.55, -WIDTH * 0.5 - 0.01), Vector3(0.9, 0.6, 0.03))
	var hinge := Vector3(hl - 0.15, y0 + 0.9, WIDTH * 0.5)
	var door := Basis(Vector3.UP, deg_to_rad(62.0))                      # swung out towards the kerb
	k.box("white", hinge + door * Vector3(-0.5, -0.2, 0.02), Vector3(1.0, 1.0, 0.05), door)
	k.box("glass", hinge + door * Vector3(-0.5, 0.5, 0.02), Vector3(0.85, 0.55, 0.04), door)
	k.box("dark", Vector3(hl - 0.02, y0 + 0.35, 0), Vector3(0.12, 0.3, WIDTH - 0.2))   # bumper
	# Compactor body: yellow box, a white band with the city's name, the rear hopper (open, dark).
	var body_len := LENGTH - 2.3
	var bx := -hl + body_len * 0.5 + 0.2
	k.box("yellow", Vector3(bx, y0 + 1.45, 0), Vector3(body_len, 2.9, WIDTH))
	k.box("white", Vector3(bx, y0 + 1.6, WIDTH * 0.5 + 0.005), Vector3(body_len - 0.6, 0.55, 0.01))
	k.box("white", Vector3(bx, y0 + 1.6, -WIDTH * 0.5 - 0.005), Vector3(body_len - 0.6, 0.55, 0.01))
	k.box("yellow", Vector3(-hl + 0.1, y0 + 1.2, 0), Vector3(0.6, 2.4, WIDTH), Basis(Vector3.FORWARD, -0.18))   # tailgate
	k.box("hopper", Vector3(-hl - 0.15, y0 + 0.75, 0), Vector3(0.12, 0.9, WIDTH - 0.5))                         # hopper mouth
	k.box("steel", Vector3(-hl - 0.25, y0 + 0.2, 0), Vector3(0.3, 0.08, WIDTH - 0.3))                           # step
	# Loudspeaker horn on the cab roof and the amber beacon.
	k.cylinder("white", Vector3(cab_x, y0 + 2.1, 0.5), 0.08, 0.2, 0.3, 10)
	k.box("dark", Vector3(cab_x, y0 + 2.12, -0.4), Vector3(0.25, 0.12, 0.25))
	# Wheels.
	for x in [hl - 1.2, -hl + 1.6, -hl + 2.7]:
		for z in [-1.0, 1.0]:
			var zo : float = z * (WIDTH * 0.5 + 0.05)
			k.tube("tyre", Vector3(x, 0.5, z * (WIDTH * 0.5 - 0.25)), Vector3(x, 0.5, zo), 0.5, 14, true)
			_disc(k, "tyre", Vector3(x, 0.5, zo), Vector3(0, 0, z), 0.5, 14)                       # tyre wall
			_disc(k, "steel", Vector3(x, 0.5, zo + z * 0.01), Vector3(0, 0, z), 0.27, 12)          # hub
	var mi := MeshInstance3D.new()
	mi.name = "TruckMesh"
	mi.mesh = k.commit()
	add_child(mi)


func _labels() -> void:
	var hl := LENGTH * 0.5
	var y0 := 0.55
	var body_len := LENGTH - 2.3
	var bx := -hl + body_len * 0.5 + 0.2
	for side in [1.0, -1.0]:
		for spec in [["臺北市環保局", 0.08, 64], ["清潔隊  TAIPEI", -0.17, 40]]:
			var l := Label3D.new()
			l.text = spec[0]
			l.font = FONT
			l.font_size = spec[2]
			l.pixel_size = 0.004
			l.modulate = Color(0.1, 0.35, 0.2)
			l.outline_size = 0
			l.shaded = true
			l.position = Vector3(bx, y0 + 1.6 + float(spec[1]), side * (WIDTH * 0.5 + 0.02))
			l.rotation.y = 0.0 if side > 0 else PI
			l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(l)


## A flat disc facing [param n] (wheel walls and hubs).
func _disc(k: MeshKit, key: String, c: Vector3, n: Vector3, r: float, segs: int) -> void:
	var u := Vector3.UP
	var v := n.cross(u).normalized()
	var pts := []
	for i in segs:
		var a := TAU * i / segs
		pts.append(c + (u * cos(a) + v * sin(a)) * r)
	k.face(key, pts, n)


func _collider() -> void:
	var body := StaticBody3D.new()
	body.name = "Body"
	body.collision_layer = 1
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(LENGTH, 3.2, WIDTH)
	cs.shape = bs
	cs.position = Vector3(0, 1.6, 0)
	body.add_child(cs)
	add_child(body)


func _music() -> void:
	var s := MUSIC
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_begin = 0
	s.loop_end = s.data.size() / 2
	player = AudioStreamPlayer3D.new()
	player.name = "Music"
	player.bus = &"World"   # WP-092
	player.stream = s
	player.position = Vector3(LENGTH * 0.5 - 1.0, 2.7, 0)
	player.unit_size = 14.0
	player.max_distance = 140.0
	player.autoplay = playing
	Ear.level(player, MUSIC_DB, 4.0)
	add_child(player)


func _switch() -> void:
	switch_body = TruckSwitch.new()
	switch_body.name = "MusicSwitch"
	switch_body.truck = self
	switch_body.collision_layer = StoreBuilder.CONTAINER_LAYER
	switch_body.position = Vector3(-LENGTH * 0.5 + 0.2, 1.3, WIDTH * 0.5 + 0.05)   # rear panel, kerb side
	switch_body.add_child(StreetKit.single("truck_panel", Color.WHITE, 0.4))
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.45, 0.4, 0.2)
	cs.shape = bs
	switch_body.add_child(cs)
	switch_body.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	add_child(switch_body)


## The top of the truck's mesh near local x [param x] (the cab roof), so the beacon sits on it: the height that
## suited the box-built truck left it 2.6 m up in the air over the model's lower cab (WP-193 scene audit).
func _roof_y(x: float, fallback: float) -> float:
	var tm := get_node_or_null(^"TruckMesh") as MeshInstance3D
	if tm == null or tm.mesh == null:
		return fallback
	var top := -INF
	for v in tm.mesh.get_faces():
		var p := tm.transform * v
		if absf(p.x - x) < 0.7 and absf(p.z) < 0.6:
			top = maxf(top, p.y)
	return top if top > -INF else fallback


func _beacon() -> void:
	beacon_material = _mat(Color(1.0, 0.55, 0.05), 0.4)
	beacon_material.emission_enabled = true
	beacon_material.emission = Color(1.0, 0.5, 0.05)
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.12
	sm.height = 0.2
	sm.material = beacon_material
	mi.mesh = sm
	mi.position = Vector3(LENGTH * 0.5 - 1.0, _roof_y(LENGTH * 0.5 - 1.0, 0.55 + 2.2) + 0.08, 0)
	add_child(mi)
	beacon = OmniLight3D.new()
	beacon.light_color = Color(1.0, 0.55, 0.1)
	beacon.omni_range = 9.0
	beacon.shadow_enabled = false
	beacon.position = mi.position + Vector3(0, 0.2, 0)
	add_child(beacon)


func _process(delta: float) -> void:
	# Beacon: a 1.2 s flash cycle; bright only when it is dark enough to see.
	_beacon_t = fmod(_beacon_t + delta, 1.2)
	var on := _beacon_t < 0.45
	beacon_material.emission_energy_multiplier = (1.5 + 3.0 * _night) if on else 0.0
	beacon.light_energy = 2.5 * _night if on else 0.0
	beacon.visible = on and _night > 0.05
	if !playing:
		return
	_ear_t += delta
	if _ear_t >= 0.1:
		_ear_t = 0.0
		Ear.follow(player, MUSIC_DB, 4.0, global_position + Vector3(0, 3.6, 0))      # (from above its roof: its own body is no wall)
	_noise_t += delta
	if _noise_t >= NOISE_EVERY:
		_noise_t = 0.0
		emit_music_noise()


func emit_music_noise() -> void:
	if is_inside_tree():
		# From above the roof: a point inside the body would make the truck's own collider occlude it.
		NoiseSystem.emit_noise(global_position + Vector3(0, 3.6, 0), NOISE_RADIUS, NOISE_LOUDNESS, NoiseEvent.Type.ALARM, self)
		noise_events += 1


func set_playing(on: bool) -> void:
	playing = on
	_noise_t = 0.0
	if player:
		if on and !player.playing:
			player.play()
		elif !on:
			player.stop()
	if switch_body:
		switch_body.sync()


## WP-213: driven off (TruckRun): nothing of it stands here any more.
func gone() -> void:
	set_playing(false)
	visible = false
	set_process(false)
	(get_node(^"Body") as StaticBody3D).collision_layer = 0
	switch_body.collision_layer = 0
	switch_body.remove_from_group("interactable")


func toggle(pic = null) -> void:
	set_playing(!playing)
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, "The music stops. The street is very quiet." if !playing else "Für Elise again, loud enough to carry down the lanes.")


# ---------------------------------------------------------------------------------------------- save
func get_save_key() -> String:
	return "garbage_truck"


func get_save_data() -> Dictionary:
	return {"playing": playing}


func apply_save_data(data: Dictionary) -> void:
	set_playing(bool(data.get("playing", true)))
